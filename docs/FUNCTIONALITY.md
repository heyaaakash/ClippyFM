## ClippyFM — Master Product & Technical Reference

Version: 1.0
Last updated: 2025-11-14

Purpose: a single authoritative product + developer reference that describes what ClippyFM does, who it’s for, the user flows, technical architecture, storage model, privacy considerations, and where to change code. This document is written for product managers, designers, and contributors.

---

## 1 — Product overview

Short description
ClippyFM is a lightweight, keyboard-first macOS clipboard manager. It continuously captures items placed on the system pasteboard (text, images, files), stores a searchable history, and provides fast access through a menu-bar app and a quick-access overlay.

Who it’s for
- Power users who rely on rich clipboard history and keyboard navigation (developers, designers, writers)
- Users who want quick visual access to recent images and files

Key value propositions
- Save time: paste recent items without re-copying or switching apps
- Visual recall: thumbnails and previews for images and files
- Privacy-first: local-only storage with easy deletion

---

## 2 — Core features (what we ship)

1. Clipboard monitoring & history
	- Continuous monitoring of the macOS pasteboard
	- Capture multiple types: plain text, rich text, NSImage/bitmap data, file URLs
2. Quick Select overlay
	- Global hotkey opens a keyboard-driven overlay to search and paste
	- Supports fuzzy search, arrow navigation, and immediate paste/preview actions
3. Menu-bar app & main window
	- Click the menu-bar icon to open the main UI with list/grid switch
4. Grid & list views
	- Grid view with thumbnails for image/file visual browsing
	- Dense list view showing metadata and quick actions
5. Previews & metadata
	- On-demand previews for images and rich-text
	- Image metadata viewer for camera/source details
6. Persistent local storage
	- Items persist between launches; configurable limits in Preferences
7. Global hotkeys
	- Registerable global hotkey for Quick Select; configurable by user
8. Notifications & sound feedback
	- Optional notifications for saves/actions and brief sound feedback
9. Preferences & theming
	- Configure hotkeys, history size, theme (light/dark), and behavior

---

## 3 — Primary user flows

Flow A — Capture and paste quickly (typical)
1. User copies content in any app (Cmd+C).
2. ClippyFM detects a change via `ClipboardMonitor` and saves a `ClipboardItem`.
3. User presses the global hotkey (or clicks the menu-bar icon) to open Quick Select.
4. User types to filter or uses arrow keys to navigate to the desired item.
5. Press Enter to paste into the previously active application, or press Cmd+C to copy the item again.

Flow B — Visual recall for images
1. User copies an image from the web or app.
2. Open the menu-bar main window and switch to Grid view.
3. Scan thumbnails and click a tile to preview larger and view metadata.
4. Use the action menu to paste, copy, or delete.

Flow C — Manage history
1. Open Preferences to set history size and retention.
2. In the main view, delete individual items or clear history using the toolbar actions.

Onboarding (first-run)
- Show short modal or tooltip explaining the global hotkey and permissions to grant (Accessibility for hotkeys, Notifications if enabled).
- Provide a link to `docs/KEYBOARD_SHORTCUTS.md` and a short privacy note.

---

## 4 — Tech architecture (developer view)

High-level layers
- Integration: `MenuBarController`, `GlobalHotKey`, system pasteboard, macOS Notifications
- Capture & model: `ClipboardMonitor`, `ClipboardItem` — normalize incoming pasteboard data into a single model type
- Persistence: `ClipboardStorage` — responsible for serialization, retention policy, and read/write operations
- Presentation: SwiftUI views (see file map) and small reusable components (`ActionButton`, `SearchBar`)
- Quick access: `QuickSelectView` and `QuickSelectViewModel` implement keyboard-first selection logic

Data flow
1. System pasteboard change -> `ClipboardMonitor` observes change
2. `ClipboardMonitor` creates `ClipboardItem` and sends it to `ClipboardStorage`
3. `ClipboardStorage` persists item and notifies observers (UI) via published properties / Combine
4. UI renders items in `ClipboardListView` / `GridView` and Quick Select overlays

Persistence details (what to check / extend)
- Primary persistence is in `ClipboardStorage.swift`. Inspect to see whether it uses JSON, plist, or Core Data. When extending, ensure migration paths and schema versioning.
- Retention policy: Preferences control maximum stored items and/or TTL. Enforce deletions on write to keep storage bounded.

Concurrency & threading
- Clipboard access and file IO should happen off the main thread. UI updates must be dispatched back to the main thread.
- QuickSelect search/filter operations should be debounced and performed efficiently (string search or indexed if needed).

Permissions & macOS integration
- Global hotkeys may require Accessibility permission. Document the exact permission prompts in onboarding.
- Notifications require user permission (UserNotifications framework). Use `Notifications.swift` to centralize request & delivery.

---

## 5 — Data model summary

ClipboardItem (concept)
- id: UUID
- type: enum (text, image, file, rtf, html, other)
- content: raw payload or reference (for large images, prefer file-backed storage)
- metadata: {sourceApp, timestamp, size, imageDimensions, mimeType}
- thumbnails: cached small images for grid view

Storage considerations
- Avoid keeping large binary blobs in memory. Use file-backed caches for images and reference them from `ClipboardItem`.
- Provide export/import hooks for backup (JSON batch export or globs for images).

---

## 6 — UI & UX guidelines (product + design notes)

Design goals
- Minimal friction: primary actions (search, paste) must be one or two keystrokes.
- Visual clarity: thumbnails and metadata for quick recognition.
- Respect privacy: make delete/history-clearing discoverable.

Accessibility
- Ensure keyboard focus order in Quick Select is logical.
- Use semantic labels for images and buttons for VoiceOver.

Keyboard-first behavior
- Quick Select should be usable entirely from keyboard: open, search, navigate, select, and paste.

Preferences to expose (recommended)
- Global hotkey mapping
- Max history size / retention days
- Toggle for saving images or only text
- Toggle for notification/sound feedback

---

## 7 — File map (where to look / modify)

Core
- `ClipboardMonitor.swift` — pasteboard observation and normalizer
- `ClipboardItem.swift` — model
- `ClipboardStorage.swift` — persistence and retention

App lifecycle
- `ClippyFMApp.swift`, `ContentView.swift`, `ClippyApp.swift` — app launch and scene management
- `MenuBarController.swift` — menu bar integration

Views
- Main & navigation: `ClipboardMainView.swift`
- List view: `ClipboardListView.swift`, `ClipboardItemRow.swift`
- Grid & thumbnails: `GridView.swift`, `GridThumbnailView.swift`, `ClipboardTileView.swift`, `ThumbnailView.swift`
- Quick access: `QuickSelectView.swift`, `QuickSelectViewModel.swift`
- Helpers: `PreviewHelper.swift`, `ImageMetadataView.swift`, `SearchBar.swift`, `EmptyStateView.swift`, `ToastView.swift`

Utilities
- `GlobalHotKey.swift`, `Notifications.swift`, `SoundPlayer.swift`, `Preferences.swift`, `PreferencesView.swift`, `UITheme.swift`, `UIConstants.swift`

Docs
- `docs/KEYBOARD_SHORTCUTS.md`, `docs/PREFERENCES_REDESIGN.md`, `docs/PREFERENCES_UI_GUIDE.md`

---

## 8 — Developer workflows

Run locally
1. Open the project in Xcode (workspace preferred if present):

```bash
open ClippyFM.xcworkspace || open ClippyFM.xcodeproj
```
2. Build & run on macOS. On first run grant requested permissions.

Debugging tips
- If global hotkey doesn’t register, check Console.app for permission errors and verify Accessibility entitlements.
- To debug persistence: add temporary logs in `ClipboardStorage.swift` to trace write/read paths and the storage file location.

Testing
- Add unit tests for `ClipboardStorage` serialization and retention rules.
- Add UI tests for Quick Select keyboard flows.

Code style & contribution
- Follow existing Swift + SwiftUI patterns used across the repo.
- Keep UI logic in views and business logic in models/services. Use Combine/ObservableObject for state propagation.

---

## 9 — Privacy, security & compliance

Privacy model
- All clipboard data is stored locally. No remote services are contacted by default.
- Users should be informed in onboarding that sensitive data copied to the clipboard will be stored locally until deleted.

Security recommendations
- Avoid logging full clipboard contents to persistent logs.
- Encrypt exported backups if you add cloud/import features.

Permissions required
- Accessibility (if global hotkeys need it)
- Notifications (optional; user-controlled)

---

## 10 — Troubleshooting & common issues

- Global hotkeys not working: Verify Accessibility permission in System Settings → Privacy & Security → Accessibility.
- History not persisting: Check file permissions and inspect `ClipboardStorage.swift` for the file path and serialization format.
- Missing thumbnails: Confirm `PreviewHelper` supports the mime type and that image caching is functioning.

---

## 11 — Roadmap & suggested improvements

- Add export/import for backups and migration documentation
- Add per-item pinning or tagging for persistent items
- Add secure mode to exclude sensitive content from history automatically (pattern-based)
- Add optional encrypted cloud sync (user opt-in)

---

## 12 — Quick references

- Open project: `open ClippyFM.xcworkspace || open ClippyFM.xcodeproj`
- Main model: `ClipboardItem.swift`
- Persistence: `ClipboardStorage.swift`
- Quick access overlay: `QuickSelectView.swift` + `QuickSelectViewModel.swift`

If you want, I can split this into two artifacts: a short user-facing "Getting Started" guide and a developer handbook with diagrams and example code snippets. Tell me which you prefer and I'll produce it next.

---

## 13 — User interaction details (dropdowns, contextual menus, preferences)

This section enumerates the precise interactions users will encounter in the UI: menu-bar dropdowns, per-item context menus, toolbar actions, and the Preferences window. It is written as a reference for product, design and engineering so behavior and microcopy are consistent.

Menu-bar dropdown (primary entry)
- Trigger: click the menu-bar icon. The dropdown anchors under the icon and supports keyboard focus.
- Top area: Search field (focusable). Typing filters visible items immediately.
- Primary list area: shows either the recent items (default) or the current selection depending on view mode.
- Item rows/tiles: each item shows a small action menu (three-dots / kebab) and supports click/Enter for paste. Hovering reveals secondary controls (copy, preview, pin).
- Footer: Actions row with buttons for "Open App", "Clear History", and a small preferences cog icon. These buttons are clickable and have keyboard shortcuts where applicable.

Item interactions (list and grid)
- Single-click (or Enter when focused): selects and previews item; in Quick Select pressing Enter pastes into the previously active app.
- Double-click (or double-tap): action configurable, typically copies item to pasteboard and closes the overlay.
- Right-click / Ctrl-click: opens contextual menu with actions:
	- Copy (copies item to pasteboard)
	- Paste (pastes into the previously active app and closes overlay)
	- Preview / Open (opens a larger preview window or Quick Look)
	- Pin/unpin (marks item as persistent at top of history)
	- Delete (removes item from storage; shows confirmation for image/file deletion if enabled in Preferences)
	- Export (if implemented; saves item to disk or opens share sheet)
- Modifier keys:
	- Cmd+Click: copy without closing overlay
	- Option+Click: reveal original file in Finder (when item is a file URL)
	- Shift+Enter: paste but keep overlay open (useful for repeated pastes)

Action menu (three-dots) behavior
- Tapping the action menu shows a small dropdown of item-specific options mirroring the right-click menu. This menu must be keyboard navigable and announce the selected action for accessibility.

Quick Select overlay (keyboard-driven)
- Open: global hotkey (configurable) or via menu-bar icon. Focus goes to the search field.
- Typing: incremental, fuzzy match across text, filename, and metadata. Matches are highlighted.
- Navigation: Up/Down arrows to move selection. PageUp/PageDown to jump blocks. Home/End move to start/end.
- Actions while focused:
	- Enter: paste & close (default)
	- Cmd+C: copy item to clipboard (stay open)
	- Cmd+Return / Shift+Enter: paste but keep overlay open
	- Esc: close overlay without action
	- Tab: open selected item's action menu
- Result feedback: after paste or copy, show a transient `ToastView` confirmation and optionally a sound if enabled.

Grid vs List nuances
- Grid view
	- Thumbnails are the affordance. Keyboard navigation moves by row/column.
	- Hover shows an overlay with quick actions (copy, preview, delete).
	- Thumbnails lazy-load; placeholder shown until image is available.
- List view
	- More metadata shown: source app, snippet of text, timestamp.
	- Quick actions are visible as icons on the row for faster mouse interactions.


Preferences window — exact items and mapping to code
This section enumerates every control currently implemented in `PreferencesView.swift` (as of this commit) and the corresponding `Preferences` model keys (in `Preferences.swift`). Use this as the definitive source when adjusting UI, labels, or behavior.

Top-level tabs
- Icon tabs (top row): General, Shortcuts, Exclusion Rules, Sync, Advanced, Labs, About. Tabs switch the main content area (see `selectedTab` logic in `PreferencesView.swift`).

General tab (selectedTab == 0)
- Launch: "Start at Login" toggle — bound to `preferences.startAtLogin`.
- Sound: "Enable Sound Effect" toggle (`preferences.enableSoundEffect`) with a "Test" button that plays the copy sound via `SoundPlayer`.
- Sound: "Stop Playing Sound in Focus Mode" toggle (`preferences.stopSoundInFocusMode`).
- Support: "Send Feedback" button that opens mailto (mailto:aakashrohilla.work@gmail.com) and an inline mailto link.
- Updates: "Check for Updates" button (placeholder) and a text label showing "Current Version: 1.0.0 (1)".
- Quit: "Quit ClippyFM" button (terminates app).

Shortcuts tab (selectedTab == 1)
- Header: "Show Clipboard Manager" (static text)
- Hotkey recorder row: `HotkeyRecorderButton` that displays `formattedHotkey()` and, when recording, captures key press and modifier. Writes values to `preferences.hotkeyKeyCode` and `preferences.hotkeyModifiers` on record.
- Quick Actions reference: visual rows listing mappings for quick keys: "1-9: Copy item", "P: Pin/Unpin", "Esc: Close window", "?: Show help" (these are UI guidance rows rendered in `shortcutDisplayRow`).

Exclusion Rules tab (selectedTab == 2)
- Informational text: ClippyFM will not record clipboard changes from listed apps/websites.
- Common Exclusions list (static examples rendered by `exclusionRow`): Password Manager Pro, 1Password, Keychain, Banking Apps, PayPal. Each row has a remove button (minus icon) wired for removal (currently placeholder action).

Sync tab (selectedTab == 3)
- iCloud Sync row: a disabled toggle (currently `.constant(false)`) with label "Sync via iCloud" — UI indicates sync is not available in this version.
- Illustration and copy: "Coming in ClippyFM 2.0" with an `icloud.slash` icon.

Advanced tab (selectedTab == 4)
- Auto-dismiss: "Close after copy" toggle bound to `preferences.autoDismiss`.
- Storage: segmented `Picker` bound to `preferences.storagePolicy` using `StoragePolicy.allCases` with options: Keep All, 3 Days, 1 Week, 1 Month (`StoragePolicy` enum in `Preferences.swift`).

Labs tab (selectedTab == 5)
- Experimental toggles (all currently disabled): "Advanced search", "Custom categories", "Smart suggestions". These are rendered with `.constant(false)` and `.disabled(true)`.

About tab (selectedTab == 6)
- App artwork and branding text (ClippyFM, tagline, credit).
- Version row showing "Version: 1.0.0 (1)" and a "Send Feedback" button (mailto).
- Destructive "Quit ClippyFM" button at bottom.

Hidden / model-only preferences (present in `Preferences.swift` but not exposed in `PreferencesView.swift`)
- `preferences.autoPaste` — exists in model but not surfaced in the current UI.
- `preferences.maxItems` — persists allowed presets ([30, 60, 90]) but there is no explicit UI row in `PreferencesView.swift` for editing the max-items value.
- `preferences.gridDensity` — model enum `GridDensity` (compact/normal/spacious); no visible control in the current preferences UI.
- `preferences.preferredView` — model enum `ViewMode` (list/grid); no explicit picker shown in the presented `PreferencesView.swift`.

Notes for product & engineering
- Keep model keys and UI controls aligned. If you expose `maxItems`, `gridDensity`, or `preferredView` in the UI, ensure `Preferences` migrations logic in the initializer still handles unexpected saved values.
- Hotkey recording uses a local NSEvent monitor; ensure accessibility guidance is present where needed (the view already exposes `openAccessibilityPreferences()` and an accessibility alert flow).
- Sync and Labs sections are intentionally stubbed with disabled controls and explanatory copy — these indicate roadmap features and can be enabled once backend/integration is implemented.


---

Update status
- This user-interaction section has been added to the master reference to ensure consistent behavior between design and engineering. If you'd like, I can convert each subsection into acceptance criteria and a QA checklist for release testing.

