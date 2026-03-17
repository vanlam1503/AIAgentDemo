// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AIAgentDemo",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "AIAgentDemoKit",
            targets: ["AIAgentDemoKit"]
        ),
    ],
    targets: [
        .target(
            name: "AIAgentDemoKit",
            path: "Shared"
        ),
    ]
)
