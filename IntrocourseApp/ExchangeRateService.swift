//
//  ExchangeRateService.swift
//  IntrocourseApp
//

import Foundation
import OSLog

// MARK: - Response types
// These mirror the JSON that Frankfurter sends back.
// They are not the app's domain model.

/// One entry from GET /v2/currencies
struct CurrencyResponse: Codable, Identifiable {
    let isoCode: String
    let name: String
    let symbol: String?

    var id: String { isoCode }

    enum CodingKeys: String, CodingKey {
        case isoCode = "iso_code"
        case name
        case symbol
    }
}

/// One entry from GET /v2/rates (one base and quote pair on one date)
struct RateResponse: Codable {
    let date: String
    let base: String
    let quote: String
    // Decimal, like the prices it converts.
    let rate: Decimal
}

// MARK: - Service

/// Talks to the Frankfurter exchange rate API. No API key needed.
/// Answers are never saved, so every request asks the server.
/// Docs: https://frankfurter.dev
struct ExchangeRateService {
    private let session: URLSession
    private let baseURL = URL(string: "https://api.frankfurter.dev/v2")!
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "Tally",
        category: "networking"
    )

    init(session: URLSession = .noCache) {
        self.session = session
    }

    /// All currencies the user can pick from.
    func fetchCurrencies() async throws -> [CurrencyResponse] {
        let url = baseURL.appending(path: "currencies")
        return try await fetch([CurrencyResponse].self, from: url)
    }

    /// Latest rates for one base currency, for example "USD".
    /// Pass quotes to only get certain target currencies, for example ["EUR", "ILS"].
    /// Leave quotes empty to get every available target currency.
    func fetchRates(base: String, quotes: [String] = []) async throws -> [RateResponse] {
        var queryItems = [URLQueryItem(name: "base", value: base.lowercased())]
        if !quotes.isEmpty {
            let joined = quotes.map { $0.lowercased() }.joined(separator: ",")
            queryItems.append(URLQueryItem(name: "quotes", value: joined))
        }
        let url = baseURL
            .appending(path: "rates")
            .appending(queryItems: queryItems)
        return try await fetch([RateResponse].self, from: url)
    }

    // MARK: - Shared request logic

    private func fetch<T: Decodable>(_ type: T.Type, from url: URL) async throws -> T {
        logger.debug("GET \(url.absoluteString)")

        let (data, response) = try await session.data(from: url)

        // URLSession does not fail on a 404 or 500, so we check the status ourselves.
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            logger.error("Bad response from \(url.absoluteString)")
            throw URLError(.badServerResponse)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            logger.error("Decoding failed: \(error.localizedDescription)")
            throw error
        }
    }
}

// MARK: - Session without a cache

extension URLSession {
    /// A session that never saves or reuses answers.
    /// The default session keeps answers for as long as the server allows,
    /// which for Frankfurter is 24 hours.
    static let noCache: URLSession = {
        let config = URLSessionConfiguration.default
        config.urlCache = nil
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: config)
    }()
}

// MARK: - Currency list state

/// Loads the currencies the API supports and keeps the request state, shared by the app.
@Observable
final class CurrencyList {
    enum State {
        case loading
        case loaded([CurrencyResponse])
        case failed
    }

    private(set) var state = State.loading
    private let service = ExchangeRateService()

    func load() async {
        state = .loading
        do {
            state = .loaded(try await service.fetchCurrencies())
        } catch {
            // A cancelled request counts as failed too, so the picker tries again next time it opens.
            state = .failed
        }
    }
}

// MARK: - Client rate state

/// Loads today's rate from the producer's currency to the client's, for the converted total on a quote.
@Observable
final class ClientRate {
    enum State {
        /// The client pays in the producer's currency, so there is nothing to convert.
        case idle
        case loading
        case loaded(ClientConversion)
        case failed
    }

    private(set) var state = State.idle
    private let service = ExchangeRateService()

    func load(from base: String, to clientCurrency: String) async {
        guard base != clientCurrency else {
            state = .idle
            return
        }
        state = .loading
        do {
            let rates = try await service.fetchRates(base: base, quotes: [clientCurrency])
            guard let match = rates.first(where: { $0.quote.caseInsensitiveCompare(clientCurrency) == .orderedSame }) else {
                throw URLError(.cannotParseResponse)
            }
            // The API sends a plain day like "2026-10-09". Read it in the local time zone so it shows as that day.
            let date = try Date.ISO8601FormatStyle(timeZone: .current).year().month().day().parse(match.date)
            state = .loaded(ClientConversion(currency: clientCurrency, rate: match.rate, rateDate: date))
        } catch {
            // A newer request replaced this one, so it must not show an error.
            if Task.isCancelled { return }
            state = .failed
        }
    }
}
