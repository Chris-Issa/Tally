//
//  SettingsView.swift
//  IntrocourseApp
//
//  Created by CBI on 06.10.26.
//

import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("Your settings", systemImage: "gearshape")
            } description: {
                Text("Set your currency, deposit,\nand terms once.")
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
