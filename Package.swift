// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "signature",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Signature",
            targets: ["Signature"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/nist-fips-180-4", branch: "main"),
    ],
    targets: [
        .target(
            name: "Signature",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "NIST FIPS 180-4", package: "nist-fips-180-4"),
            ]
        ),
        .testTarget(
            name: "Signature Tests",
            dependencies: [
                .target(name: "Signature"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
