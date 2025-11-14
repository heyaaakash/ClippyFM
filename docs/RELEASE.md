# Release & Update Guide

This document explains how to build, sign, notarize, and publish ClippyFM releases — and how the in-app "Check for Updates" flow should work depending on distribution.

1) Choose distribution method
- Mac App Store: submit builds through App Store Connect. The App Store handles update delivery. Do NOT bundle a third-party updater (Sparkle) in App Store builds.
- Direct distribution (website/GitHub Releases): use Sparkle or a similar updater to provide in-app update checks and painless installs.

2) Build, sign, and notarize (direct distribution)
- Build a Release configuration in Xcode.
- Sign the app with your Apple Developer ID (Developer ID Application certificate).
- Create a notarization package and submit to Apple for notarization. After notarization completes, staple the ticket to the app.

3) Publish releases
- Option A — GitHub Releases:
  - Create a release with the new version tag (vX.Y.Z) and upload the signed, notarized .zip of the .app bundle.
  - If using Sparkle, update the appcast/feed (or Sparkle's GitHub Release integration) so the feed points to the new release and includes the signature/hash.

- Option B — Self-hosted server:
  - Upload the signed, notarized .zip to a secure HTTPS server.
  - Update the Sparkle feed (an XML/JSON file) with the new version, release notes, and the download URL and signature.

4) Sparkle integration (recommended for direct distribution)
- Use Sparkle (https://sparkle-project.org/). It handles secure update checking, downloading, verification, and installing.
- Configure the update feed URL in your app’s Sparkle settings.
- Use EdDSA/RSA or Sparkle's signing options to sign releases so the app can verify authenticity before installing.

5) "Check for Updates" (in-app behavior)
- Manual check: Button should contact the configured update feed, compare versions, and show release notes if an update exists.
- Background check: App can periodically check (daily/weekly) and notify the user when an update is available.
- Security: Ensure the updater uses HTTPS and verifies cryptographic signatures. Do not send clipboard data during update checks.

6) Rollout & emergency
- Staged rollout: if supported by hosting, roll out to a subset of users first.
- Emergency rollback: remove or replace the feed entry and publish a fixed version.

7) Testing
- Test update flow on a clean macOS user account where ClippyFM has not been installed previously.
- Verify preferences and data persist across updates.
- Test failure cases: network loss, tampered download (should be rejected), and interrupted downloads.

8) Release checklist (short)
- [ ] Bump version in Xcode
- [ ] Build Release and sign with Developer ID
- [ ] Notarize and staple
- [ ] Upload signed artifact to GitHub Releases / server
- [ ] Update update feed (if using Sparkle)
- [ ] Verify updates from a test machine
- [ ] Announce release (release notes)
