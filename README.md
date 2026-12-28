# Tally

An iOS app that helps music producers and sound engineers put together a client quote in minutes.

Every song needs a different mix of services, but the services and the rules behind them mostly stay the same. I got tired of rebuilding each quote by hand, so I made an app for it.

Built in the Intro Course of the iPraktikum at the Technical University of Munich, where it won first place in the app contest.

<p>
  <img src="screenshots/quotes.png" width="30%" alt="List of saved quotes with project, client, date and total">
  <img src="screenshots/quote.png" width="30%" alt="A saved quote with discount, VAT, deposit and the total in dollars">
  <img src="screenshots/services.png" width="30%" alt="List of services with prices and included revisions">
</p>

## What it does

- Keep a list of your services, each with a price and the number of revisions included.
- Pick services for a project, adjust prices, add VAT or a discount, and see the total right away.
- Show the total in the client's currency at the day's exchange rate.
- Add your deposit and terms to every quote.
- Save quotes and look them up later. A saved quote never changes, even if you change your prices.

## How it's built

- **SwiftUI** for the interface, following Apple's Human Interface Guidelines, with VoiceOver, Dynamic Type and dark mode in mind.
- **SwiftData** for services and quotes, `@AppStorage` for settings.
- **URLSession** with async/await for exchange rates from the [Frankfurter API](https://frankfurter.dev), with loading, error and retry states.
- Swift 6 with warnings treated as errors, and SwiftLint on every build.

![How the parts of the app fit together](diagrams/Tally%20Subsystem%20Decomposition.png)

![Domain model](diagrams/TallyUML_v_13.10-2.png)

## Run it

You need Xcode with the iOS 27 SDK, [XcodeGen](https://github.com/yonaskolb/XcodeGen) and [SwiftLint](https://github.com/realm/SwiftLint).

```sh
xcodegen generate
open IntrocourseApp.xcodeproj
```

Choose a simulated iPhone and click Run. There are no accounts or keys to set up. To run it on your own iPhone, change the team and bundle identifier in `project.yml`.
