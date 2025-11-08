//
//  EmptyStateView.swift
//  Clippy
//
//  Created by Aakash Rohilla on 07/11/25.
//

import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.on.clipboard")
                .font(.system(size: 50))
                .foregroundStyle(.secondary)
            
            Text("Your clipboard is empty")
                .font(.headline)
            
            Text("Copy something to get started!")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .transition(.opacity)
    }
}
