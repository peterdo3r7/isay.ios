// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "isay",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .executable(name: "isay", targets: ["isay"]),
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "isay",
            dependencies: [],
            path: "Sources/isay"
        ),
    ]
)
