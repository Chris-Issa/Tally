//
//  ServicesView.swift
//  IntrocourseApp
//
//  Created by CBI on 06.10.26.
//

import SwiftUI

struct ServicesView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("Add your services", systemImage: "slider.horizontal.3")
            } description: {
                Text("Set your services and prices once,\n then reuse them in every quote.")
            }
            .navigationTitle("Services")
            
            .toolbar {
                Button("Add service", systemImage: "plus") {}
            }
        }
    }
}

#Preview {
    ContentView()
}
