import SwiftUI

enum UIConstants {
    // Preferred width for labels in preference rows to ensure alignment across the pane
    static let preferenceLabelWidth: CGFloat = 120

    // Standard spacing used between controls and labels
    static let controlSpacing: CGFloat = 14

    // Default minimum height for rows to provide comfortable hit targets
    static let rowMinHeight: CGFloat = 36

    // Content padding inside the preferences scrolling container
    static let contentPadding: CGFloat = 24

    // Small width used for compact key display in shortcut rows
    static let shortcutKeyWidth: CGFloat = 60
    
    // MARK: - New Design Constants
    
    // Sidebar
    static let sidebarWidth: CGFloat = 200
    static let sidebarItemHeight: CGFloat = 32
    
    // Quick Select
    static let quickSelectWidth: CGFloat = 700
    static let quickSelectHeight: CGFloat = 450
    static let searchBarHeight: CGFloat = 44
    
    // Grid
    static let gridItemMinSize: CGFloat = 140
    static let gridSpacing: CGFloat = 16
}
