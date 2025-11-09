import Combine
import Foundation

final class QuickSelectViewModel: ObservableObject {
    @Published var searchText: String = "" {
        didSet { applyFilter() }
    }

    @Published var selectedChip: Chip = .all {
        didSet { applyFilter() }
    }

    @Published private(set) var filteredItems: [ClipboardItem] = []
    @Published var selectedIndex: Int = 0

    enum Chip: String, CaseIterable {
        case all = "All"
        case text = "Text"
        case images = "Images"
        case links = "Links"
    }

    private var cancellables = Set<AnyCancellable>()
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter
    }()

    init() {
        NotificationCenter.default.publisher(for: ClipboardStorage.didUpdateNotification)
            .sink { [weak self] _ in self?.applyFilter() }
            .store(in: &cancellables)

        applyFilter()
    }

    func selectNext() {
        guard !filteredItems.isEmpty else { return }
        selectedIndex = (selectedIndex + 1) % filteredItems.count
    }

    func selectPrevious() {
        guard !filteredItems.isEmpty else { return }
        selectedIndex = (selectedIndex - 1 + filteredItems.count) % filteredItems.count
    }

    func selectedItem() -> ClipboardItem? {
        guard filteredItems.indices.contains(selectedIndex) else { return nil }
        return filteredItems[selectedIndex]
    }

    // Expose a public refresh method so views can request an immediate refresh.
    func refreshItems() {
        applyFilter()
    }

    private func applyFilter() {
        let items = ClipboardStorage.shared.items

        // Filter by chip first
        let byChip: [ClipboardItem] = {
            switch selectedChip {
            case .all:
                return items
            case .text:
                return items.filter { $0.type == .text }
            case .images:
                return items.filter { $0.type == .image }
            case .links:
                return items.filter { item in
                    guard item.type == .text, let txt = item.text else { return false }
                    return Self.containsLink(in: txt)
                }
            }
        }()

        // If no search text, return byChip
        guard !searchText.isEmpty else {
            DispatchQueue.main.async {
                self.filteredItems = byChip
                self.selectedIndex = min(self.selectedIndex, max(byChip.count - 1, 0))
            }
            return
        }

        let lowercasedQuery = searchText.lowercased()
        let filtered = byChip.filter { item in
            var haystacks: [String] = [dateFormatter.string(from: item.date).lowercased()]
            if let text = item.text?.lowercased() {
                haystacks.append(text)
            }
            if let name = item.displayName?.lowercased() {
                haystacks.append(name)
            }
            return haystacks.contains { $0.contains(lowercasedQuery) }
        }

        DispatchQueue.main.async {
            self.filteredItems = filtered
            self.selectedIndex = min(self.selectedIndex, max(filtered.count - 1, 0))
        }
    }

    private static func containsLink(in text: String) -> Bool {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return false }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        let matches = detector.matches(in: text, options: [], range: range)
        return !matches.isEmpty
    }
}
