# ClippyFM 1.3.1

This release brings ClippyFM's source and direct-download packages together.

- Settings open inside the menu bar panel, with the global shortcut and history controls in one place.
- Use Command-1 through Command-9 to copy visible items, and double-click an item to preview it.
- Repeated text or images reuse an existing history entry and keep its pin.
- Auto-dismiss attempts to return focus to the previously active app after copying.

The macOS 15 deployment target is configured. Apple Silicon and Intel DMGs were built locally; the Intel build is cross-compiled and has not been tested on Intel hardware. Minimum-version installation and upgrade behavior still need verification. Packages are ad-hoc signed and not notarized; macOS may block their first launch. Clipboard history is stored locally without app-level encryption. App exclusions are not available.
