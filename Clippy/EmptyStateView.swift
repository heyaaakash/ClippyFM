//
//  EmptyStateView.swift
//  ClippyFM
//
//  Created by Aakash Rohilla on 07/11/25.
//

import SwiftUI

struct EmptyStateView: View {
    var searchText: String = ""
    var hasItems: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            if searchText.isEmpty && !hasItems {
                // Completely empty clipboard - onboarding state
                VStack(spacing: 16) {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 56))
                        .foregroundStyle(.secondary)
                    
                    VStack(spacing: 8) {
                        Text("Your clipboard is empty")
                            .font(.headline)
                        
                        Text("Copy something to get started!")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Divider()
                    .padding(.vertical, 8)
                
                // Quick start guide
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Start")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "1.circle.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Copy from any app")
                                .font(.callout.weight(.semibold))
                            Text("ClippyFM automatically captures everything")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "2.circle.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.green)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Open ClippyFM with your hotkey")
                                .font(.callout.weight(.semibold))
                            Text("Use keyboard or menu bar icon")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "3.circle.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.orange)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Use shortcuts to copy faster")
                                .font(.callout.weight(.semibold))
                            Text("Press 1–9 or ↵ to paste instantly")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(12)
                .background(Color(.controlBackgroundColor).opacity(0.5))
                .cornerRadius(8)
                
            } else if !searchText.isEmpty {
                // Search with no results
                VStack(spacing: 16) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 50))
                        .foregroundStyle(.secondary)
                    
                    VStack(spacing: 4) {
                        Text("No results for '\(searchText)'")
                            .font(.headline)
                        Text("We couldn't find a match in your clipboard")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Divider()
                    .padding(.vertical, 8)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Try:")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.blue)
                            Text("Checking your spelling")
                                .font(.caption)
                        }
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.blue)
                            Text("Using fewer or different keywords")
                                .font(.caption)
                        }
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.blue)
                            Text("Clearing your search to see all items")
                                .font(.caption)
                        }
                    }
                    .foregroundStyle(.secondary)
                }
                .padding(12)
                .background(Color(.controlBackgroundColor).opacity(0.5))
                .cornerRadius(8)
                
            } else {
                // Has items but filtered list is empty
                VStack(spacing: 16) {
                    Image(systemName: "archivebox")
                        .font(.system(size: 50))
                        .foregroundStyle(.secondary)
                    
                    VStack(spacing: 4) {
                        Text("No items match your filter")
                            .font(.headline)
                        Text("Try adjusting your search criteria")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.horizontal, 24)
        .transition(.opacity)
    }
}
