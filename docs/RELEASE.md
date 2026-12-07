# Releasing ClippyFM

Builds, checks, and release preparation run locally. There are no GitHub Actions workflows. The CLI packages are ad-hoc signed and not notarized. They need Swift and a compatible macOS SDK from Apple’s Command Line Tools.

## Prepare

1. Update `VERSION`, `BUILD_NUMBER`, `CHANGELOG.md`, and [release notes](RELEASE_NOTES.md).
2. Run `./scripts/verify.sh` for repository checks. Run `./scripts/prepare-release.sh` to build and package both architectures. It stages DMGs, checksums, release notes, and build information in `PrivateAssets/<version>/release/`.
3. Test the built apps on both architectures and supported macOS versions. Cross-compiling and checking a signature do not establish runtime compatibility. Test installation, clipboard capture, accessibility, login, upgrades, and removal with disposable data.
4. Commit the reviewed source and rerun preparation from the clean commit. Confirm that `BUILD_INFO.txt` identifies the commit and says `source_state=clean`. Review the actual DMGs and checksums.

Individual builds are stored in `PrivateAssets/<version>/apps/<architecture>/`; working DMGs are in `PrivateAssets/<version>/packages/`. The build prefers the macOS 26.5 SDK when installed, as the macOS 27 Command Line Tools SDK lacks SwiftUI macro plugins on the current development machine. Set `SDKROOT` to choose a compatible SDK. Set `CLIPPYFM_ARCH=arm64` or `x86_64` when running `./scripts/package.sh` for a single architecture. `CLIPPYFM_OUTPUT_ROOT` changes the output directory. Generated output is excluded from Git.

## Draft a release

After review, create and push a tag pointing to the clean commit:

```sh
git tag -a "v$(cat VERSION)" -m "ClippyFM $(cat VERSION)"
git push origin "v$(cat VERSION)"
./scripts/draft-release.sh
```

The draft script checks the local and remote tag, build provenance, notes, and checksums before uploading both DMGs to `heyaaakash/ClippyFM`. It creates a draft, not a public release. Download and test the draft assets before publishing. GitHub CLI authentication is required for the upload.

Ad-hoc signing does not identify the developer, and Gatekeeper may block the package. Developer ID signing, notarization, and stapling require a separate distribution workflow and have not been configured here. Never describe a package as notarized without verifying it.

The historical DMG in `ClippyFM-App` has not been validated against this source. Inspect and test it before making it available as a release asset. The old repository's initial release has no attached assets.
