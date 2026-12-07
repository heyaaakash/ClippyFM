# Screenshot previews

These images render the app's `ContentView` and `PreferencesView` from source using fictional clipboard entries. They show the grid, list, and general settings in light and dark appearances. Offscreen rendering does not reproduce every macOS material or the menu bar, and does not test clipboard capture, permissions, keyboard interaction, or installation.

| View | Light | Dark |
| --- | --- | --- |
| Grid | [Light](grid-light.png) | [Dark](grid-dark.png) |
| List | [Light](list-light.png) | [Dark](list-dark.png) |
| Settings | [Light](settings-light.png) | [Dark](settings-dark.png) |

Run `./scripts/screenshots.sh` in a macOS graphical session to regenerate them. The screenshot-only build uses isolated preferences and disables clipboard polling and storage; it is not included in release builds. Review the images before sharing them. The icon and cover artwork came from the earlier ClippyFM-App repository.
