//
//  SearchBar.swift
//  ClippyFM
//
//  Created by Aakash Rohilla on 07/11/25.
//

import SwiftUI

struct SearchBar: View {
    @Binding var text: String
    @FocusState private var isFocused: Bool
    var resultCount: Int = 0
    var showResultCount: Bool = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search your clipboard…", text: $text)
                .textFieldStyle(.plain)
                .focused($isFocused)

            // Show result count if searching
            if showResultCount && !text.isEmpty {
                Text("\(resultCount)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .transition(.opacity)
            }

            // Clear button
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.cancelAction)
                .help("Clear search (Esc)")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
        .onAppear {
            isFocused = true
        }
    }
}
