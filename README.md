<p align="center"><img src="screenshots/icon.png" alt="" width="104"></p>

<h1 align="center">ClippyFM for macOS</h1>

<p align="center">Keep your clipboard history close, with search, pinned items, and a keyboard shortcut.</p>

<p align="center">
  <a href="#download"><strong>Download</strong></a> ·
  <a href="docs/GETTING_STARTED.md">Getting started</a> ·
  <a href="docs/VALIDATION.md">Compatibility</a> ·
  <a href="#build-from-source">Build from source</a>
</p>

<p align="center">
  <a href="screenshots/grid-dark.png"><img src="screenshots/grid-dark.png" alt="ClippyFM grid in dark appearance, showing search, filters, and sample clipboard items" width="240"></a>
  <a href="screenshots/grid-light.png"><img src="screenshots/grid-light.png" alt="ClippyFM grid in light appearance with sample clipboard items" width="240"></a>
</p>

ClippyFM keeps copied text and images in a menu bar history. Open it with the menu bar icon or a configurable shortcut, search your history, and select an item to copy it again. Switch between grid and list views, or pin items you want to keep close.

## What you can do

- Browse clipboard history in a grid or list, with previews for text and images.
- Search and filter items by text, images, files, links, or pinned status.
- Pin, copy, delete, and export items. Double-click an item to preview its full contents.
- Change the global shortcut and history size, or enable launch at login in Preferences.

<details>
<summary>List view and settings</summary>

<p align="center">
  <a href="screenshots/list-dark.png"><img src="screenshots/list-dark.png" alt="List view with pinned and recent sample clipboard items" width="220"></a>
  <a href="screenshots/settings-dark.png"><img src="screenshots/settings-dark.png" alt="Settings within the menu bar panel with history, sound, and shortcut controls" width="220"></a>
</p>

</details>

The screenshots show app views rendered with fictional text. See [all six previews](screenshots/README.md) and the [keyboard shortcut guide](docs/KEYBOARD_SHORTCUTS.md).

## Download

Download [ClippyFM 1.3.1](https://github.com/heyaaakash/ClippyFM/releases/tag/v1.3.1).

| Apple Silicon | Intel | Verification |
| --- | --- | --- |
| [arm64 DMG](https://github.com/heyaaakash/ClippyFM/releases/download/v1.3.1/ClippyFM-1.3.1-macos-arm64.dmg) | [x86_64 DMG](https://github.com/heyaaakash/ClippyFM/releases/download/v1.3.1/ClippyFM-1.3.1-macos-x86_64.dmg) | [SHA-256 checksums](https://github.com/heyaaakash/ClippyFM/releases/download/v1.3.1/SHA256SUMS.txt) |

Open the DMG and drag **ClippyFM** to Applications. The packages are ad-hoc signed and not notarized, so macOS Gatekeeper may block them. Only open packages you trust. The older [ClippyFM-App repository](https://github.com/heyaaakash/ClippyFM-App) contains a historical DMG that has not been verified against this source.

## Requirements and use

ClippyFM targets macOS 15 or later. Apple Silicon and Intel packages build locally; clean installation, Intel runtime, and minimum-version compatibility still need testing. See [compatibility and validation](docs/VALIDATION.md).

Copy items as usual, then click the ClippyFM menu bar icon or press **Command-Shift-V**. You can change the shortcut in Preferences. The app requests Accessibility access for its event-tap shortcut and can fall back to a Carbon hotkey. See [Getting started](docs/GETTING_STARTED.md).

## Build from source

You need a Mac with Swift and the macOS SDK from Apple’s Command Line Tools.

```sh
git clone https://github.com/heyaaakash/ClippyFM.git
cd ClippyFM
./scripts/verify.sh
./scripts/build-app.sh
open "PrivateAssets/$(cat VERSION)/apps/$(uname -m)/ClippyFM.app"
```

Run `./scripts/package.sh` to create a DMG for the current architecture, or `./scripts/prepare-release.sh` to prepare both architectures and checksums under `PrivateAssets/<version>/release/`. Builds and checks run locally. See [development](docs/DEVELOPMENT.md) and the [release guide](docs/RELEASE.md).

## Privacy and license

Clipboard text and images are stored locally in the app’s Application Support directory. The current storage implementation does not add encryption. App exclusions are not available, so avoid copying sensitive data you do not want saved. See [privacy and local data](docs/PRIVACY.md).

ClippyFM is available under the [MIT license](LICENSE). See [contributing](CONTRIBUTING.md) and [security reporting](SECURITY.md).

[Report a bug](https://github.com/heyaaakash/ClippyFM/issues) · [Documentation](docs/README.md) · [Changelog](CHANGELOG.md)
