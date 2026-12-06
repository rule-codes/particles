// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "particles",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Particles", targets: ["Particles"])
    ],
    traits: [],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ballistics", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-14496-22", branch: "main"),
        .package(url: "https://github.com/rule-codes/lock", branch: "main"),
        .package(url: "https://github.com/rule-codes/matrix", branch: "main"),
        .package(url: "https://github.com/rule-codes/mesh", branch: "main"),
        .package(url: "https://github.com/rule-codes/numeric", branch: "main"),
        .package(url: "https://github.com/rule-codes/rate", branch: "main"),
        .package(url: "https://github.com/rule-codes/rational", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/picture",
            branch: "main",
            traits: ["CPU", "Coder", "Drawing", "Metal", "PNG", "FileCache"]
        ),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/threefry", branch: "main"),
        .package(url: "https://github.com/rule-codes/timeline", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main", traits: ["Angle"]),
    ],
    targets: [
        .target(
            name: "Particles",
            dependencies: [
                .product(name: "Ballistics", package: "ballistics"),
                .product(name: "Matrix", package: "matrix"),
                .product(name: "Mesh", package: "mesh"),
                .product(name: "Numeric", package: "numeric"),
                .product(name: "Picture", package: "picture"),
                .product(name: "Picture Coder", package: "picture"),
                .product(name: "Rate", package: "rate"),
                .product(name: "Rational", package: "rational"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "Threefry", package: "threefry"),
                .product(name: "Timeline", package: "timeline"),
                .product(name: "Vector", package: "vector"),
                .product(name: "Vector Angle", package: "vector"),
            ]
        ),
        .testTarget(
            name: "Particles Tests",
            dependencies: [
                .target(name: "Particles"),
                .product(name: "ISO 14496-22 Test Support", package: "iso-14496-22"),
                .product(name: "Lock", package: "lock"),
                .product(name: "Numeric", package: "numeric"),
                .product(name: "Picture CPU", package: "picture"),
                .product(name: "Picture Coder", package: "picture"),
                .product(name: "Picture Test Support", package: "picture"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "Timeline", package: "timeline"),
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
