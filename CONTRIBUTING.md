# Contributing to ClippyFM

Issues and pull requests are welcome. For a bug report, include the app version, macOS version, Mac architecture, steps to reproduce, and what you expected. Remove clipboard contents and other private data from screenshots and logs.

For a substantial change, open an issue first. Fork the repository, create a branch, and describe the change and the checks you ran in your pull request. Update documentation when behavior changes.

Run `./scripts/verify.sh` before submitting. Build and exercise affected behavior locally; repository checks do not test the app. GitHub Actions is not used. See [release instructions](docs/RELEASE.md) for local packaging.

Do not commit clipboard data, signing credentials, generated builds, or Xcode user state. Report security issues through the route in [SECURITY.md](SECURITY.md).
