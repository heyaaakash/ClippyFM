import SwiftUI

struct PreviewPanel: View {
    let item: ClipboardItem?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let item = item {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // Header
                        HStack {
                            Image(systemName: item.type == .image ? "photo" : "text.alignleft")
                                .font(.title2)
                                .foregroundColor(.secondary)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.displayName ?? (item.type == .image ? "Image" : "Text"))
                                    .font(.headline)
                                    .lineLimit(1)
                                
                                Text(item.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if item.pinned {
                                Image(systemName: "pin.fill")
                                    .foregroundColor(.accentColor)
                            }
                        }
                        .padding(.bottom, 8)
                        
                        Divider()
                        
                        // Content
                        if item.type == .image, let filename = item.imageFilename {
                            if let nsImage = NSImage(contentsOfFile: filename) {
                                Image(nsImage: nsImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(maxWidth: .infinity)
                                    .background(Color(nsColor: .controlBackgroundColor))
                                    .cornerRadius(8)
                                    .shadow(radius: 2)
                                
                                if let metadata = item.imageMetadata {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Metadata")
                                            .font(.caption)
                                            .fontWeight(.bold)
                                            .foregroundColor(.secondary)
                                        
                                        ForEach(metadata.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                                            HStack {
                                                Text(key)
                                                    .font(.caption2)
                                                    .foregroundColor(.secondary)
                                                Spacer()
                                                Text(value)
                                                    .font(.caption2)
                                                    .monospaced()
                                            }
                                        }
                                    }
                                    .padding(.top, 8)
                                }
                            } else {
                                Text("Image not found")
                                    .foregroundColor(.secondary)
                                    .italic()
                            }
                        } else if let text = item.text {
                            Text(text)
                                .font(.system(.body, design: .monospaced))
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(20)
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary.opacity(0.5))
                    Text("Select an item to preview")
                        .font(.callout)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(UITheme.secondaryBackground.opacity(0.5))
        .overlay(
            Rectangle()
                .fill(UITheme.borderColor)
                .frame(width: 1)
                .frame(maxWidth: .infinity, alignment: .leading)
        )
    }
}
