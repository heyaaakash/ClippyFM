# Compatibility and validation

This table separates implementation visible in the source from behavior verified in a packaged app. Some runtime checks remain open.

| Area | Source | Validation remaining |
| --- | --- | --- |
| Clipboard history | Captures text and images and stores history locally. | Capture, restore, limits, and deletion on supported macOS versions. |
| Views | Grid and list views, search, and pinning are implemented. | Navigation and search in a running packaged app. |
| Global shortcut | Configurable shortcut with an Accessibility event tap and Carbon fallback. | Permission grant, denial, and shortcut conflicts. |
| Launch at login | Uses `SMAppService`. | Registration and behavior after restart with the distributed build. |
| Exclusions | App exclusions are not available. | Do not rely on them to block sensitive clipboard capture. |
| Distribution | Local scripts build arm64 and x86_64 DMGs with checksums. | Clean installation and runtime on both architectures; minimum macOS version. |
| Signing | Local packages use ad-hoc signing. | Developer ID signing and notarization are not configured. |

The screenshots show rendered views using fictional text. They do not validate clipboard capture, permissions, keyboard interaction, or installation.

## Local checks

- `./scripts/verify.sh` checks shell syntax, plist format, documentation layout, clipboard-item JSON encoding, and isolated storage checks for ordering, pinning, reload, deletion, undo, and clearing.
- The CLI build produced arm64 and x86_64 DMGs. The packaging script mounted each image and checked the Applications shortcut, app signature, executable architecture, version, and checksums.
- The screenshot renderer produced grid, list, and settings previews using fictional text in light and dark appearance.

## Preview checks

On Apple Silicon with macOS 27.2.1, an isolated fixture exercised grid and list double-click, long multiline text and scrolling, image and missing-image states, Done and Escape, filtered preview, and Command-1 on filtered results. Double-click did not invoke the fixture copy action with auto-dismiss enabled; a grid single-click did. A semitransient popover fixture also opened and dismissed a preview. The fixture substitutes its own storage and copy callback, so these checks do not validate the real clipboard or release app's auto-dismiss behavior. Empty text now displays a message instead of a blank sheet. Intel and macOS 15 runtime checks remain open.

## Still to test

Test clean installation and launch, permissions, clipboard capture, search, pinning, deletion, login at startup, and upgrades on the Macs and macOS versions to be supported. Intel is cross-compiled and has not been tested on an Intel Mac. Neither a signature check nor a rendered preview establishes runtime compatibility.
