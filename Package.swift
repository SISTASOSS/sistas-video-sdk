// swift-tools-version:5.3
//
// Sistas RTC iOS SDK — Swift Package Manager manifest
//
// Bu dosya dağıtım reposunun (SISTASOSS/sistas-video-sdk) KÖK dizinine konur.
// Her sürümde `url` ve `checksum` güncellenir:
//   - url:      CI'ın release'e yüklediği SistasSDK-iOS-v<versiyon>.zip
//   - checksum: aynı release'teki SistasSDK-iOS-v<versiyon>.checksum.txt içeriği
//               (`swift package compute-checksum` çıktısı)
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
            url: "https://github.com/SISTASOSS/sistas-video-sdk/releases/download/v1.0.6/SistasSDK-iOS-v1.0.6.zip",
            checksum: "7042ec0c4e5e13a7436224c6a6a0854c40b729a20617b940f22761d17a35d7bb"
        )
    ]
)
