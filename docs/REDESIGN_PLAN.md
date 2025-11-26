# ClippyFM UI/UX Redesign Plan

**Date:** 2025-11-26
**Status:** Draft
**Goal:** Transform ClippyFM into a modern, accessible, and intuitive macOS application with fluid animations and interactions.

---

## 1. Design Philosophy: "Native+"

We will adopt a "Native+" design language. This means adhering strictly to Apple's Human Interface Guidelines (HIG) for familiarity, while adding modern flourishes like glassmorphism, fluid animations, and rich micro-interactions that delight users.

**Core Pillars:**
*   **Translucency & Vibrancy:** Use `NSVisualEffectView` (Material) backgrounds to blend with the user's wallpaper.
*   **Depth & Layering:** Use shadows and borders subtly to define hierarchy, not just flat colors.
*   **Motion:** Interfaces should not just "appear"; they should flow.
*   **Accessibility First:** Design for keyboard users and screen readers from the start, not as an afterthought.

---

## 2. Key Interface Redesigns

### 2.1. The Quick Select Overlay (Spotlight Style)
*Current:* Functional but likely standard window.
*New Design:*
*   **Appearance:** Floating, centered window with a heavy blur (UltraThinMaterial). Rounded corners (20px).
*   **Input:** Large, clear search bar at the top with a magnifying glass icon.
*   **List:** Below the search bar, a scrollable list of clipboard items.
*   **Selection:** The selected item highlights with a vibrant accent color (rounded rect).
*   **Preview:** A side panel (or expandable row) that shows a large preview of the content (image, rich text) instantly.
*   **Footer:** A subtle status bar showing keyboard shortcuts (e.g., "⏎ Paste  ⌘C Copy  ⌫ Delete").

### 2.2. Main Window (The "Manager")
*Current:* Menu bar app with list/grid views.
*New Design:*
*   **Structure:** Sidebar + Content Area (Split View).
    *   **Sidebar:** Categories (All, Images, Text, Files, Favorites). Translucent background.
    *   **Content Area:** The grid or list of items.
*   **Grid View:**
    *   Masonry or uniform grid with "squircle" shapes.
    *   Images fill the tile. Text shows a clean typographic preview.
    *   **Hover Effect:** Tiles lift up slightly (scale 1.02) and cast a deeper shadow on hover.
*   **List View:**
    *   Tall rows with rich metadata.
    *   Icon on the left (app icon source), content summary in middle, timestamp on right.

### 2.3. Toast & Feedback
*Current:* Standard notifications.
*New Design:*
*   **In-App Toasts:** Small, pill-shaped overlays that slide in from the bottom/top when an item is copied or an action is taken.
*   **Sound:** Subtle "pop" or "click" sounds (customizable) for feedback.

---

## 3. Interactions & Animations

### 3.1. Micro-interactions
*   **Buttons:** Scale down slightly on press.
*   **Toggle Switches:** Smooth sliding animation.
*   **Hover:** Cursor changes and background highlights should be instant but smooth (200ms duration).

### 3.2. Transitions
*   **Opening Quick Select:** Fade in + slight scale up (0.95 -> 1.0).
*   **Pasting:** When an item is selected to paste, the window should "shrink" away or fade out quickly to reveal the app below.
*   **List Updates:** When a new item is added, it should slide in from the top, pushing other items down.

---

## 4. Accessibility Improvements

*   **Contrast:** Ensure text colors meet WCAG AA standards on translucent backgrounds.
*   **VoiceOver:** All custom views (like Grid Tiles) must have `.accessibilityElement(children: .combine)` and proper labels.
*   **Reduced Motion:** Respect the system "Reduce Motion" setting to disable heavy animations.
*   **Focus Rings:** Clearly visible focus states for keyboard navigation.

---

## 5. Implementation Roadmap

### Phase 1: Foundation & Theming (Week 1)
*   [x] Update `UITheme.swift` with new color palette (semantic colors) and metrics.
*   [x] Create a `GlassBackground` view modifier using `NSVisualEffectView`.
*   [x] Standardize typography using system fonts (SF Pro).

### Phase 2: Quick Select Overhaul (Week 2)
*   [x] Redesign `QuickSelectView` to use the new "Spotlight" layout.
*   [x] Implement the "Preview" side panel.
*   [x] Add keyboard shortcut hints footer.

### Phase 3: Main Window & Components (Week 3)
*   [x] Refactor `ClipboardListView` and `GridView` to use new card styles.
*   [x] Add hover effects and animations to tiles/rows.
*   [x] Implement the Sidebar navigation structure.

### Phase 4: Polish & Accessibility (Week 4)
*   [x] Add entrance/exit animations.
*   [x] Audit VoiceOver support.
*   [x] Final design tweaks (spacing, shadows).

---

## 6. Technical Notes

*   **SwiftUI:** Use `withAnimation(.spring())` for natural motion.
*   **Materials:** Use `.background(.ultraThinMaterial)` for that native macOS glass look.
*   **Icons:** Use SF Symbols 5.0+ for consistent iconography.
