# Development

ClippyFM is a SwiftUI and AppKit application targeting macOS 15 or later. The command-line build uses Swift Package Manager and Apple's macOS SDK; it does not require Xcode. There are no external Swift package dependencies.

```sh
./scripts/verify.sh
./scripts/build-app.sh
./scripts/build-test-app.sh
./scripts/package.sh
./scripts/screenshots.sh
```

`verify.sh` checks shell syntax, plists, documentation layout, clipboard-item encoding, and isolated storage operations. It does not test the running app. The packaging scripts produce ad-hoc-signed, unnotarized DMGs in `PrivateAssets/<version>/`; see [release instructions](RELEASE.md).

The screenshot renderer builds the actual grid, list, and settings views with fictional text. It needs AppKit and a macOS graphical session. See [the screenshot notes](../screenshots/README.md). Check the [compatibility and validation](VALIDATION.md) before making compatibility claims.

`./scripts/build-test-app.sh` creates `PrivateAssets/<version>/test/<architecture>/ClippyFM Test.app` with a separate bundle identifier and sandbox container. `./scripts/run-test-app.sh` builds and opens it. Quit the regular ClippyFM app first so its global shortcut does not compete with the test app. The test app has separate preferences, clipboard history, Accessibility authorization, and login-item identity. Its sandbox still observes clipboard changes while it runs; use disposable test content.

## Source layout and compatibility

The active Swift package uses `ClippyFM/`. `ClippyFMApp.swift` and `MenuBarController.swift` manage the app and popover; `ContentView.swift` contains the clipboard interface; `ClipboardMonitor.swift` and `ClipboardStorage.swift` handle capture and local storage; `Preferences.swift` stores settings. Tests and screenshot fixtures live in `Tests/`.

The CLI migration started from source commit `973a124`. The app keeps bundle identifier `aakash.ClippyFM`, the macOS 15 minimum, and the original sandbox entitlements. The command-line toolchain and bundle-building process differ from the original project, so check upgrades and behavior on target Macs before release. Screenshot fixtures use isolated preferences and storage and do not represent real clipboard or auto-dismiss testing.

The source uses Apple frameworks and has no external Swift package dependencies. The app icon originated in the earlier ClippyFM-App repository.
