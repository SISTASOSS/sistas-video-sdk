// swift-tools-version:5.3
//
// Sistas RTC iOS SDK — Swift Package Manager manifest
//
// ŞABLON — elle düzenlemeyin. SDK reposunda vX.Y.Z tag'i push edildiğinde CI
// (build-xcframework-and-publish.yml) v1.0.7 ve f4d60b6322edd3c31b3e13e5cc14ae3d66935d2923eb8cfa88d079d830dde639 alanlarını doldurup
// dağıtım reposunun (SISTASOSS/sistas-video-sdk) köküne commit'ler ve tag'i taşır.
//
// WebRTC bu pakete DAHİL DEĞİLDİR. Host uygulama, desteklenen aralıkta (M120 – M157)
// kendi WebRTC.xcframework'ünü projeye ekler. Bu sayede uygulama hangi WebRTC
// build'ini kullanacağını kendisi seçer ve farklı WebRTC kopyaları çakışmaz.

import PackageDescription

let package = Package(
    name: "SistasWebrtcIOSSDK",
    platforms: [
        .iOS(.v13)
    ],
    products: [
        .library(
            name: "SistasWebrtcIOSSDK",
            targets: ["SistasWebrtcIOSSDK"]
        )
    ],
    targets: [
        .binaryTarget(
            name: "SistasWebrtcIOSSDK",
            url: "https://github.com/SISTASOSS/sistas-video-sdk/releases/download/v1.0.7/SistasSDK-iOS-v1.0.7.zip",
            checksum: "f4d60b6322edd3c31b3e13e5cc14ae3d66935d2923eb8cfa88d079d830dde639"
        )
    ]
)
