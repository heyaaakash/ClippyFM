// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClippyFM",
    platforms: [.macOS(.v15)],
    products: [.executable(name: "ClippyFM", targets: ["ClippyFM"])],
    targets: [
        .executableTarget(
            name: "ClippyFM",
            path: "ClippyFM",
            exclude: ["Info.plist", "AssetsSrc", "BuildIcons", "Localizable.strings"],
            swiftSettings: [.swiftLanguageMode(.v5), .define("CLIPPYFM_CLI"), .unsafeFlags(["-default-isolation", "MainActor", "-enable-upcoming-feature", "MemberImportVisibility"])]
        )
    ]
)
