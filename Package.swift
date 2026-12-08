// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MacAesthetic",
    platforms: [.macOS(.v26)],
    targets: [
        .executableTarget(
            name: "MacAesthetic",
            // App code runs on the main thread unless you say otherwise.
            swiftSettings: [.defaultIsolation(MainActor.self)]
        ),
    ]
)
