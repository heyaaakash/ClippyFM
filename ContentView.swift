import AppKit
import SwiftUI

struct ContentView: View {
    @ObservedObject private var monitor = ClipboardMonitor.shared
    @State private var items: [ClipboardItem] = ClipboardStorage.shared.items

    private let storage = ClipboardStorage.shared

    var body: some View {
        List {
            ForEach(items) { item in
                row(for: item)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) { delete(item) } label: {
                            Label("Delete", systemImage: "trash")
                        }

                        Button { togglePin(for: item) } label: {
                            Label(item.pinned ? "Unpin" : "Pin", systemImage: item.pinned ? "pin.slash" : "pin.fill")
                        }
                    }
            }
        }
        .listStyle(.inset)
        .onAppear {
            monitor.startPolling()
            refreshItems()
        }
        .onDisappear {
            monitor.stopPolling()
        }
        .onReceive(NotificationCenter.default.publisher(for: ClipboardStorage.didUpdateNotification)) { _ in
            refreshItems()
        }
        .onReceive(monitor.$lastSeen) { _ in
            refreshItems()
        }
    }

    private func row(for item: ClipboardItem) -> some View {
        HStack(alignment: .center, spacing: 12) {
            thumbnail(for: item)
                .frame(width: 48, height: 48)
                .background(Color(nsColor: .windowBackgroundColor))
                .cornerRadius(6)

            VStack(alignment: .leading, spacing: 6) {
                Text(title(for: item))
                    .font(.headline)
                    .lineLimit(2)

                Text(item.date, style: .time)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 8) {
                Button { copy(item) } label: {
                    Label("Copy", systemImage: "doc.on.doc")
                }
                .buttonStyle(.borderless)

                Button { togglePin(for: item) } label: {
                    Image(systemName: item.pinned ? "pin.fill" : "pin")
                        .symbolRenderingMode(.hierarchical)
                }
                .buttonStyle(.borderless)

                Button(role: .destructive) { delete(item) } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func thumbnail(for item: ClipboardItem) -> some View {
        switch item.type {
        case .image:
            if let url = storage.imageURL(for: item), let nsImage = NSImage(contentsOf: url) {
                Image(nsImage: nsImage)
                    .resizable()
                    .scaledToFill()
                    .clipped()
            } else {
                Image(systemName: "photo")
                    .resizable()
                    .scaledToFit()
                    .padding(10)
            }

        case .text:
            let snippet = item.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if snippet.isEmpty {
                Image(systemName: "text.alignleft")
                    .resizable()
                    .scaledToFit()
                    .padding(10)
            } else {
                Text(snippet)
                    .font(.body)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
            }
        }
    }

    private func title(for item: ClipboardItem) -> String {
        switch item.type {
        case .image:
            return "Image Clip"
        case .text:
            let trimmed = item.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !trimmed.isEmpty else { return "Text Clip" }
            return String(trimmed.prefix(80))
        }
    }

    private func refreshItems() {
        items = storage.items
    }

    private func copy(_ item: ClipboardItem) {
        ClipboardMonitor.shared.copyToPasteboard(item)
    }

    private func togglePin(for item: ClipboardItem) {
        storage.setPinned(!item.pinned, for: item.id)
    }

    private func delete(_ item: ClipboardItem) {
        storage.delete(item)
    }
}

