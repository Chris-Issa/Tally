//
//  NewQuoteView.swift
//  IntrocourseApp
//
//  Created by CBI on 06.10.26.
//

import SwiftUI

struct NewQuoteView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("Build a quote", systemImage: "square.and.pencil")
            } description: {
                Text("Pick the services for a song\nand see the total right away.")
            }
            .navigationTitle("New Quote")
            .toolbar {
                Button("Add service", systemImage: "plus") {}
            }
        }
    }
}

#Preview {
    NewQuoteView()
}
