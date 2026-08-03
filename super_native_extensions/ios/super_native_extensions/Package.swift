// swift-tools-version: 5.9

// Swift Package Manager support for the iOS plugin.
//
// The Rust core is NOT built by SPM. A sandboxed SPM build cannot run
// cargo (no network, no cargo home), so the Rust staticlib is prebuilt
// into super_native_extensions_rust.xcframework (device + simulator
// slices) and vendored here as a binary target. To refresh it after
// changing rust/, run ../../build_rust_xcframework.sh.
//
// CocoaPods consumers are unaffected; the podspec still builds Rust
// through cargokit at compile time.

import PackageDescription

let package = Package(
    name: "super_native_extensions",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "super-native-extensions", targets: ["super_native_extensions"])
    ],
    targets: [
        .binaryTarget(
            name: "super_native_extensions_rust",
            path: "super_native_extensions_rust.xcframework"
        ),
        .target(
            name: "super_native_extensions",
            dependencies: ["super_native_extensions_rust"],
            linkerSettings: [
                .linkedFramework("CoreServices")
            ]
        ),
    ]
)
