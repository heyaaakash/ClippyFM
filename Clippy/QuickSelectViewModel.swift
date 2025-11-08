import Combine
import Foundation

final class QuickSelectViewModel: ObservableObject {
    @Published var searchText: String = "" {
        didSet { applyFilter() }
    }

    @Published private(set) var filteredItems: [ClipboardItem] = []
    @Published var selectedIndex: Int = 0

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

        guard !searchText.isEmpty else {
            DispatchQueue.main.async {
                self.filteredItems = items
                self.selectedIndex = min(self.selectedIndex, max(items.count - 1, 0))
            }
            return
        }

        let lowercasedQuery = searchText.lowercased()
        let filtered = items.filter { item in
            var haystacks: [String] = [dateFormatter.string(from: item.date).lowercased()]

            if let text = item.text?.lowercased() {
                haystacks.append(text)
            }

            return haystacks.contains { $0.contains(lowercasedQuery) }
        }

        DispatchQueue.main.async {
            self.filteredItems = filtered
            self.selectedIndex = min(self.selectedIndex, max(filtered.count - 1, 0))
        }
    }
}
