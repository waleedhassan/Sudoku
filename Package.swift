// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SudokuApp",
    platforms: [.iOS(.v16)],
    targets: [
        .executableTarget(
            name: "SudokuApp",
            path: "Sources/SudokuApp",
            resources: [
                .process("Assets.xcassets")
            ]
        )
    ]
)
