//
//  SettingsView.swift
//  IntrocourseApp
//
//  Created by CBI on 06.10.26.
//

import SwiftUI
import PhotosUI

struct SettingsView: View {
    @AppStorage("photo") private var photo = Data()
    @AppStorage("name") private var name = ""
    @AppStorage("businessName") private var businessName = ""
    @AppStorage("email") private var email = ""
    @AppStorage("phone") private var phone = ""
    @AppStorage("address") private var address = ""
    @AppStorage("taxNumber") private var taxNumber = ""
    // Shared with the New Quote sheet, so every new quote starts with these.
    @AppStorage(PreferenceKey.chargesVAT) private var chargesVAT = true
    @AppStorage(PreferenceKey.vatPercent) private var vatPercent = 19.0
    @AppStorage(PreferenceKey.terms) private var terms = ""
    @AppStorage(PreferenceKey.depositPercent) private var depositPercent = 50.0
    @AppStorage(PreferenceKey.preferredCurrency) private var preferredCurrency = "EUR"
    @State private var selectedPhoto: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            Form {
                detailsSection
                currencySection
                vatSection
                Section("Deposit") {
                    WheelPickerRow(title: "Deposit", value: $depositPercent, range: 0...100)
                }
                Section("Terms") {
                    TextField("Deposit, revisions, payment…", text: $terms, axis: .vertical)
                        .lineLimit(3...)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Settings")
            .task(id: selectedPhoto) {
                await savePhoto()
            }
        }
    }

    private var detailsSection: some View {
        Section("Your details") {
            HStack {
                photoView
                PhotosPicker(photo.isEmpty ? "Add Photo or Logo" : "Change Photo or Logo", selection: $selectedPhoto, matching: .images)
            }
            TextField("Name", text: $name)
                .textContentType(.name)
            TextField("Business name", text: $businessName)
                .textContentType(.organizationName)
            TextField("Email", text: $email)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
            TextField("Phone", text: $phone)
                .textContentType(.telephoneNumber)
                .keyboardType(.phonePad)
            TextField("Address", text: $address, axis: .vertical)
                .textContentType(.fullStreetAddress)
            TextField("Tax number", text: $taxNumber)
        }
    }

    private var photoView: some View {
        Group {
            if let image = UIImage(data: photo) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 60, height: 60)
        .clipShape(.circle)
        .accessibilityHidden(true)
    }

    private var currencySection: some View {
        Section("Currency") {
            NavigationLink {
                CurrencyPickerView(selection: $preferredCurrency)
            } label: {
                LabeledContent("Preferred currency", value: preferredCurrency)
            }
        }
    }

    private var vatSection: some View {
        Section("VAT") {
            Toggle("Charge VAT", isOn: $chargesVAT)
            if chargesVAT {
                WheelPickerRow(title: "VAT rate", value: $vatPercent, range: 1...30)
            }
        }
    }

    // Saves a small copy of the picked image, so the stored preference stays light.
    private func savePhoto() async {
        guard let data = try? await selectedPhoto?.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }
        let scale = 300 / max(image.size.width, image.size.height)
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        photo = image.preparingThumbnail(of: size)?.jpegData(compressionQuality: 0.8) ?? data
    }
}

/// A percentage row that opens a wheel picker below it when tapped, like the date rows in Calendar.
struct WheelPickerRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Int>
    @State private var isEditing = false

    var body: some View {
        Button {
            withAnimation { isEditing.toggle() }
        } label: {
            LabeledContent(title, value: "\(value.formatted())%")
        }
        .foregroundStyle(.primary)
        if isEditing {
            Picker(title, selection: $value) {
                ForEach(range, id: \.self) { percent in
                    Text("\(percent)%").tag(Double(percent))
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
        }
    }
}

#Preview {
    SettingsView()
        .environment(CurrencyList())
}
