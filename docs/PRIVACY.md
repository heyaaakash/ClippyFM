# Privacy and local data

ClippyFM monitors the system clipboard while it runs. Copied text and images may contain passwords, private messages, or other sensitive information. App exclusions are not available to block capture from selected apps.

The storage code writes clipboard metadata as JSON and copied images under `MyClipboardApp` in the app's Application Support directory. Sandboxed builds use the app container. Preferences use macOS UserDefaults. The storage code does not add encryption to the JSON or images.

Items can be removed in the app. Check deletion and retention behavior in the packaged build before relying on it for sensitive data. The source requests Accessibility access for the event-tap shortcut and falls back to a Carbon hotkey when access is unavailable. Permission and removal behavior need runtime testing.

Screenshots in this repository use fictional text. Do not include real clipboard contents in issues or screenshots.
