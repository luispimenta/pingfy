// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Pingfy",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "Pingfy", targets: ["Pingfy"])],
    targets: [
        .executableTarget(name: "Pingfy"),
        .testTarget(name: "PingfyTests", dependencies: ["Pingfy"]),
    ]
)
