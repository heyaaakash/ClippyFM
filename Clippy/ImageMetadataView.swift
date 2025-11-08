import SwiftUI

struct ImageMetadataView: View {
    let item: ClipboardItem

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Image Details")
                .font(.headline)
                .padding(.bottom, 5)

            if let imageURL = ClipboardStorage.shared.imageURL(for: item),
               let image = NSImage(contentsOf: imageURL),
               let rep = image.representations.first as? NSBitmapImageRep {

                HStack {
                    Text("Dimensions:")
                        .fontWeight(.bold)
                    Text("\(rep.pixelsWide) x \(rep.pixelsHigh) px")
                }

                HStack {
                    Text("File Size:")
                        .fontWeight(.bold)
                    Text(fileSize(from: imageURL))
                }

                HStack {
                    Text("Type:")
                        .fontWeight(.bold)
                    Text(imageURL.pathExtension.uppercased())
                }
            } else {
                Text("Metadata not available.")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(width: 200)
        .background(Color(nsColor: .windowBackgroundColor))
        .cornerRadius(10)
        .shadow(radius: 5)
    }

    private func fileSize(from url: URL) -> String {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            if let fileSize = attributes[.size] as? NSNumber {
                let formatter = ByteCountFormatter()
                formatter.allowedUnits = [.useKB, .useMB]
                formatter.countStyle = .file
                return formatter.string(fromByteCount: fileSize.int64Value)
            }
        } catch {
            #if DEBUG
            print("Error getting file size: \(error)")
            #endif
        }
        return "N/A"
    }
}
