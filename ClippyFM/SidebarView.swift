import SwiftUI

enum SidebarCategory: String, CaseIterable, Identifiable {
    case all = "All Items"
    case text = "Text"
    case images = "Images"
    case files = "Files"
    case pinned = "Pinned"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .all: return "tray.full"
        case .text: return "text.alignleft"
        case .images: return "photo"
        case .files: return "doc"
        case .pinned: return "pin"
        }
    }
}

struct SidebarView: View {
    @Binding var selection: SidebarCategory
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Library")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
                .padding(.horizontal, 12)
                .padding(.bottom, 4)
            
            ForEach(SidebarCategory.allCases) { category in
                SidebarRow(category: category, isSelected: selection == category) {
                    selection = category
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .frame(width: UIConstants.sidebarWidth)
        .glassBackground(material: .sidebar, blendingMode: .behindWindow)
    }
}

struct SidebarRow: View {
    let category: SidebarCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: category.icon)
                    .font(.body)
                    .frame(width: 20)
                    .foregroundColor(isSelected ? .white : .primary)
                
                Text(category.rawValue)
                    .font(.system(size: 13, weight: isSelected ? .medium : .regular))
                    .foregroundColor(isSelected ? .white : .primary)
                
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(isSelected ? Color.accentColor : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
