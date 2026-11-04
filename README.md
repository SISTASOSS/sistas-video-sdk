# Sistas RTC iOS SDK — Swift Package Manager ile Kurulum

**Sürüm:** 1.0.7 · **Platform:** iOS 13.0+ · **WebRTC:** M120 – M157

## 1. Paketi ekleyin

Xcode → **File ▸ Add Package Dependencies…**

```
https://github.com/SISTASOSS/sistas-video-sdk
```

- **Dependency Rule:** *Exact Version* → `1.0.7`
- **Product:** `SistasWebrtcIOSSDK` → uygulama target'ına ekleyin.

`Package.swift` kullanan projeler için:

```swift
dependencies: [
    .package(url: "https://github.com/SISTASOSS/sistas-video-sdk", .exact("1.0.7"))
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

## Yayınlayan için: yeni sürüm

SDK reposunda (`SistasRTCIOSSDK`) sürüm tag'ini push etmek yeterlidir:

```bash
git tag vX.Y.Z && git push origin vX.Y.Z
```

CI otomatik olarak: XCFramework'ü derler → bu repoda `Package.swift` (url + checksum) ve
README'yi günceller → commit'ler → `vX.Y.Z` tag'ini bu commit'e atar → release'i oluşturup
zip ve checksum dosyalarını yükler.

- Tag biçimi **vX.Y.Z** olmalıdır (SPM dört haneli sürümü tanımaz).
- Bu repodaki `Package.swift` ve `README.md` CI tarafından yazılır; elle düzenlemeyin.
  Kaynağı SDK reposundaki `Distribution/` klasörüdür.
