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
        ),
        .library(
            name: "Signature Timestamped",
            targets: ["Signature Timestamped"]
        ),
        .library(
            name: "Signature Test Support",
            targets: ["Signature Test Support"]
        ),
    ],
    traits: [
        .trait(name: "RSA", description: "Signature.RSA, Signature.RS256 and Signature.PS256: an RSA private key read from its PEM text, and what it signs")
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2104", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5280", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5958", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-7468", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8017", branch: "main"),
        .package(url: "https://github.com/rule-codes/integer", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8824-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8825-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/nist-fips-180", branch: "main"),
    ],
    targets: [
        .target(
            name: "Signature",
            dependencies: [
                .product(name: "Byte", package: "byte", condition: .when(traits: ["RSA"])),
                .product(name: "IETF RFC 5280", package: "ietf-rfc-5280", condition: .when(traits: ["RSA"])),
                .product(name: "IETF RFC 5958", package: "ietf-rfc-5958", condition: .when(traits: ["RSA"])),
                .product(name: "IETF RFC 7468", package: "ietf-rfc-7468", condition: .when(traits: ["RSA"])),
                .product(name: "IETF RFC 8017", package: "ietf-rfc-8017", condition: .when(traits: ["RSA"])),
                .product(name: "ISO 8824-1", package: "iso-8824-1", condition: .when(traits: ["RSA"])),
                .product(name: "ISO 8825-1", package: "iso-8825-1", condition: .when(traits: ["RSA"])),
            ]
        ),
        .target(
            name: "Signature Test Support",
            dependencies: [
                .target(name: "Signature"),
                .product(name: "Byte Test Support", package: "byte", condition: .when(traits: ["RSA"])),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648", condition: .when(traits: ["RSA"])),
                .product(name: "IETF RFC 5280", package: "ietf-rfc-5280", condition: .when(traits: ["RSA"])),
                .product(name: "IETF RFC 5958", package: "ietf-rfc-5958", condition: .when(traits: ["RSA"])),
                .product(name: "IETF RFC 8017", package: "ietf-rfc-8017", condition: .when(traits: ["RSA"])),
                .product(name: "Integer", package: "integer", condition: .when(traits: ["RSA"])),
                .product(name: "ISO 8824-1", package: "iso-8824-1", condition: .when(traits: ["RSA"])),
                .product(name: "ISO 8825-1", package: "iso-8825-1", condition: .when(traits: ["RSA"])),
            ]
        ),
        .target(
            name: "Signature Timestamped",
            dependencies: [
                .target(name: "Signature"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 2104", package: "ietf-rfc-2104"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "NIST FIPS 180", package: "nist-fips-180"),
            ]
        ),
        .testTarget(
            name: "Signature Timestamped Tests",
            dependencies: [
                .target(name: "Signature"),
                .target(name: "Signature Timestamped"),
            ]
        ),
        .testTarget(
            name: "Signature Tests",
            dependencies: [
                .target(name: "Signature"),
                .target(name: "Signature Test Support"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["RSA"])),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648", condition: .when(traits: ["RSA"])),
                .product(name: "IETF RFC 8017", package: "ietf-rfc-8017", condition: .when(traits: ["RSA"])),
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
