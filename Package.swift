// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "MossClientUI",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "MossClientUI",
            targets: ["MossClientUI"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/MosaviOrg/MossKit.git", exact: "2.0.2"),
        .package(url: "https://github.com/MosaviOrg/MossClientCore.git", exact: "0.8.12"),
        .package(url: "https://github.com/MosaviOrg/MossNostrKit.git", from: "0.3.2"),
        .package(url: "https://github.com/MosaviOrg/MossWebKit.git", exact: "0.2.4"),
        .package(url: "https://github.com/MosaviOrg/NXNavigationExtension.git", exact: "4.2.7-mosavi.1"),
        .package(url: "https://github.com/JiongXing/PhotoBrowser.git", .upToNextMinor(from: "3.1.5")),
        .package(url: "https://github.com/SnapKit/SnapKit.git", from: "5.7.0"),
        .package(url: "https://github.com/SDWebImage/SDWebImage.git", from: "5.21.7"),
        .package(url: "https://github.com/MosaviOrg/AlertToast.git", exact: "1.3.9-fork.master.1"),
        .package(url: "https://github.com/MosaviOrg/LEEAlert.git", exact: "1.8.2-fork.master.1"),
        .package(url: "https://github.com/MosaviOrg/SheetViewController.git", exact: "0.1.0"),
        .package(url: "https://github.com/MosaviOrg/FWPopupView.git", exact: "0.1.1"),
        .package(url: "https://github.com/TimOliver/TOCropViewController.git", from: "3.1.0"),
        .package(url: "https://github.com/airbnb/lottie-ios.git", from: "4.4.0"),
        .package(url: "https://github.com/MosaviOrg/HXPhotoPicker.git", exact: "5.0.5-fork.master.1")
    ],
    targets: [
        .target(
            name: "MossClientUI",
            dependencies: [
                .product(name: "NXNavigationExtension", package: "NXNavigationExtension"),
                .product(name: "JXPhotoBrowser", package: "PhotoBrowser"),
                .product(name: "SnapKit", package: "SnapKit"),
                .product(name: "SDWebImage", package: "SDWebImage"),
                .product(name: "AlertToast", package: "AlertToast"),
                .product(name: "LEEAlert", package: "LEEAlert"),
                .product(name: "SheetViewController", package: "SheetViewController"),
                .product(name: "FWPopupView", package: "FWPopupView"),
                .product(name: "MossNostrKit", package: "MossNostrKit"),
                .product(name: "MossWebKit", package: "MossWebKit"),
                .product(name: "TOCropViewController", package: "TOCropViewController"),
                .product(name: "Lottie", package: "lottie-ios"),
                .product(name: "HXPhotoPicker", package: "HXPhotoPicker"),
                .product(
                    name: "MossClientCore",
                    package: "MossClientCore"
                ),
                .product(
                    name: "MossClientNet",
                    package: "MossClientCore"
                ),
                .product(
                    name: "MossKit",
                    package: "MossKit"
                )
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "MossClientUITests",
            dependencies: ["MossClientUI"]
        )
    ]
)
