// swift-tools-version:5.9
import PackageDescription

// Swift Package Manager manifest for cordova-ios 8+ (`package="swift"` on the iOS platform in plugin.xml).
// cordova-ios < 8 ignores this file and installs JitsiMeetSDK through the <pod> in plugin.xml,
// so keep both versions in sync.
//
// The package and product are named after the plugin id: cordova-ios references
// `.product(name: "<plugin id>", package: "<plugin id>")` from its generated cordova-ios-plugins package.
// The cordova-ios dependency line is rewritten by cordova-ios to a local path at install time.
let package = Package(
    name: "@seamlink/cordova-plugin-jitsi",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "@seamlink/cordova-plugin-jitsi", targets: ["JitsiPlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/apache/cordova-ios.git", "8.0.0"..<"9.0.0"),
        .package(url: "https://github.com/jitsi/jitsi-meet-ios-sdk-releases.git", exact: "13.1.1"),
        // JitsiMeetSDK only declares `from: "2.2.12"`, but its binary is built against exactly 2.2.12
        // (see its podspec). Newer Giphy releases changed the API and crash at launch with
        // "Symbol not found", so pin it here. Update together with the JitsiMeetSDK version.
        .package(url: "https://github.com/Giphy/giphy-ios-sdk", exact: "2.2.12")
    ],
    targets: [
        .target(
            name: "JitsiPlugin",
            dependencies: [
                .product(name: "Cordova", package: "cordova-ios"),
                .product(name: "JitsiMeetSDK", package: "jitsi-meet-ios-sdk-releases"),
                .product(name: "GiphyUISDK", package: "giphy-ios-sdk")
            ],
            path: "src/ios",
            publicHeadersPath: "."
        )
    ]
)
