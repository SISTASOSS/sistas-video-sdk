# Sistas RTC iOS SDK — Swift Package Manager ile Kurulum

**Sürüm:** 1.0.6 · **Platform:** iOS 13.0+ · **WebRTC:** M120 – M157

## 1. Paketi ekleyin

Xcode → **File ▸ Add Package Dependencies…**

```
https://github.com/SISTASOSS/sistas-video-sdk
```

- **Dependency Rule:** *Exact Version* → `1.0.6`
- **Product:** `SistasWebrtcIOSSDK` → uygulama target'ına ekleyin.

`Package.swift` kullanan projeler için:

```swift
dependencies: [
    .package(url: "https://github.com/SISTASOSS/sistas-video-sdk", .exact("1.0.6"))
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "SistasWebrtcIOSSDK", package: "sistas-video-sdk")
    ])
]
```

## 2. WebRTC'yi ekleyin (zorunlu)

WebRTC SDK paketine **dahil değildir**. Uygulamanız M120 – M157 aralığında bir
`WebRTC.xcframework` içermelidir:

- Framework'ü projeye ekleyin, **Frameworks, Libraries, and Embedded Content** altında
  **Embed & Sign** seçin.
- Uygulamada tek bir WebRTC kopyası olmalıdır (iki farklı WebRTC eklemeyin).

## 3. Info.plist

```
NSMicrophoneUsageDescription
NSCameraUsageDescription
```

Arka planda arama sürecekse: **Background Modes ▸ Audio, AirPlay, and Picture in Picture** ve
**Voice over IP**.

## Ses ayarları hakkında

Host uygulamanın WebRTC ses ayarı (`RTCAudioSessionConfiguration`, `useManualAudio`,
`initializeInput` vb.) yapmasına **gerek yoktur**; SDK gerekli ayarları kendisi yapar.
Uygulamanın kendi `AVAudioSession` (PlayAndRecord) ve CallKit kurulumu olduğu gibi kalabilir.

---

## Yayınlayan için: yeni sürüm adımları

1. SDK reposunda `vX.Y.Z` tag'i atın → CI, dağıtım reposunun release'ine
   `SistasSDK-iOS-vX.Y.Z.zip` ve `SistasSDK-iOS-vX.Y.Z.checksum.txt` yükler.
2. Dağıtım reposunun kökündeki `Package.swift` içinde `url` ve `checksum` değerlerini
   güncelleyin (checksum = `.checksum.txt` içeriği).
3. Commit'leyip push edin. CI release'i oluştururken dağıtım reposunda `vX.Y.Z` tag'ini
   **eski** commit'e atmış olur; SPM bu tag'i kullandığı için tag'i yeni commit'e taşıyın
   (release ve asset'ler korunur):

   ```bash
   git tag -f vX.Y.Z && git push -f origin vX.Y.Z
   ```

   SPM `v` önekli tag'leri sürüm olarak tanır (`vX.Y.Z` → `X.Y.Z`).
