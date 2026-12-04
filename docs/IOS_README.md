# Sistas iOS WebRTC SDK

**Versiyon:** 1.0.8  
**Platform:** iOS 13+  
**WebRTC:** M120 – M157  
**Son Güncelleme:** Aralık 2026

## Entegrasyon ve Kullanım Kılavuzu

Bu döküman, Sistas WebRTC SDK'sının bir iOS uygulamasına nasıl entegre edileceğini ve temel kullanım senaryolarını adım adım açıklamaktadır. Kılavuzda ayrıca teknik gereksinimler, yapılandırma detayları ve entegrasyon sırasında dikkat edilmesi gereken önemli noktalar yer almaktadır.

### 📋 İçindekiler

1. [SDK Yapısı ve Genel Bakış](#1-sdk-yapısı-ve-genel-bakış)
2. [Teknik Gereksinimler](#2-teknik-gereksinimler-ve-bağımlılıklar)
3. [Info.plist Konfigürasyonu](#3-infoplist-konfigürasyonu)
4. [SDK'nın Temel Kullanımı](#4-sdknın-temel-kullanımı)
   - [Görüntüleme Bileşenleri](#41-görüntüleme-bileşenlerinin-hazırlanması)
   - [Çağrı Başlatma](#42-çağrı-başlatma)
   - [Çağrı Sonlandırma](#43-çağrı-sonlandırma)
   - [Mikrofon ve Kamera Kontrolü](#44-mikrofon-ve-kamera-kontrolü)
   - [Otomatik Ses Çıkışı](#45-otomatik-ses-çıkışı-yönetimi)
   - [Video Çözünürlük Ayarları](#46-video-çözünürlük-ayarları)
   - [Bağlantı Yenileme Ayarları](#47-bağlantı-yenileme-ayarları)
   - [Çağrı Sırasında Mesajlaşma](#48-çağrı-sırasında-mesajlaşma-sip-info)
   - [Ağ (VPN) ve Log Ayarları](#49-ağ-vpn-ve-log-ayarları)
5. [CallState Enum Değerleri](#5-callstate-enum-değerleri)
   - [Ended Reason Değerleri](#51-ended-reason-değerleri)
6. [Entegrasyon Notları](#6-entegrasyon-ve-yayın-sürecinde-dikkat-edilmesi-gerekenler)
   - [Thread Kuralları](#61-thread-kuralları)
   - [CallKit Senkronizasyonu](#62-callkit-senkronizasyonu)
7. [Hata Yönetimi](#7-hata-yönetimi)
8. [Tüm Public API'lar](#8-tüm-public-apilar)
9. [Özet Akış](#9-özet-akış)
10. [Demo Proje](#10-demo-proje)
11. [Destek](#11-destek)
12. [Sürüm Geçmişi](#12-sürüm-geçmişi)

---

## 1. SDK Yapısı ve Genel Bakış

Sistas WebRTC SDK'sı, iOS tabanlı uygulamalarda WebRTC üzerinden video arama fonksiyonalitesi sağlamak amacıyla geliştirilmiştir. SDK'nın amacı, video arama altyapısını minimum entegrasyon maliyetiyle uygulamanıza kazandırmaktır.

---

## 2. Teknik Gereksinimler ve Bağımlılıklar

### Minimum SDK Sürümü
- **iOS 13** veya üstü kullanılması önerilir.

### Gerekli Bağımlılıklar
- SDK, **WebRTC** kütüphanesini kullanmaktadır. WebRTC SDK paketine **dahil değildir**; uygulamanız
  kendi `WebRTC.xcframework`'ünü içermelidir (**Embed & Sign**). Test edilen aralık: **M120 – M157**.
- Uygulamada tek bir WebRTC kopyası bulunmalıdır.

### Kurulum

**Swift Package Manager (önerilen):** Xcode → **File ▸ Add Package Dependencies…**

```
https://github.com/SISTASOSS/sistas-video-sdk
```

- **Dependency Rule:** *Exact Version* → kullanmak istediğiniz sürüm (ör. `1.0.8`)
- **Product:** `SistasWebrtcIOSSDK` → uygulama target'ına ekleyin.

Yeni sürüme geçmek için proje ▸ **Package Dependencies** sekmesinde sürüm numarasını
güncellemeniz yeterlidir. Sürüm notları repository'nin **Releases** bölümündedir.

**Manuel (XCFramework):** `SistasWebrtcIOSSDK.xcframework`'ü projeye ekleyip **Embed & Sign**
seçin. SPM'e geçerken elle eklenmiş framework'ü kaldırın; iki kopya birlikte bulunmamalıdır.

### Ses Ayarları
Host uygulamanın WebRTC ses ayarı (`RTCAudioSessionConfiguration`, `useManualAudio`,
`initializeInput` vb.) yapmasına **gerek yoktur**; SDK sesli arama için gerekli ayarları
kendisi yapar (v1.0.6+). Uygulamanın kendi `AVAudioSession` ve CallKit kurulumu olduğu gibi
kalabilir.

---

## 3. Info.plist Konfigürasyonu

Aşağıdaki izinlerin `Info.plist` dosyanızda tanımlı olması gerekmektedir:

```xml
<key>NSCameraUsageDescription</key>
<string>Görüntülü görüşme için kameranıza erişmemiz gerekiyor.</string>

<key>NSMicrophoneUsageDescription</key>
<string>Görüntülü görüşme için mikrofonunuza erişmemiz gerekiyor.</string>
```

> ℹ️ Başka özel izin veya servis tanımı gerekmemektedir.

> ⚠️ **İzin sorumluluğu host uygulamadadır (v1.0.5.3+):** SDK kamera/mikrofon izni **istemez**.
> `startCall()` öncesinde izinler `AVCaptureDevice.requestAccess(for:)` ile alınmış olmalıdır.
> İzin yoksa (`.denied`, `.restricted` veya henüz sorulmamış `.notDetermined`) çağrı hiç
> başlatılmaz; `startCall()` `false` döner ve `.ended(CAMERA_PERMISSION_DENIED /
> MICROPHONE_PERMISSION_DENIED)` bildirilir.
>
> ```swift
> func requestMediaPermissions(_ completion: @escaping (Bool) -> Void) {
>     AVCaptureDevice.requestAccess(for: .video) { video in
>         AVCaptureDevice.requestAccess(for: .audio) { audio in
>             DispatchQueue.main.async { completion(video && audio) }
>         }
>     }
> }
> ```

---

## 4. SDK'nın Temel Kullanımı

### 4.1. Görüntüleme Bileşenlerinin Hazırlanması

SDK, video akışlarını göstermek için `RTCMTLVideoView` tipinde View bileşenleri kullanır. Uygulamanızda iki adet `RTCMTLVideoView` tanımlayın:

```swift
private let remoteView = RTCMTLVideoView(frame: .zero)
private let localView  = RTCMTLVideoView(frame: .zero)

private func setupVideoViews() {
    remoteView.translatesAutoresizingMaskIntoConstraints = false
    localView.translatesAutoresizingMaskIntoConstraints = false
    
    // Remote video (arka plan, tam ekran)
    remoteView.videoContentMode = .scaleAspectFit
    remoteView.contentMode = .scaleAspectFill
    
    // Local video (küçük pencere, köşede)
    localView.videoContentMode  = .scaleAspectFill
    localView.layer.cornerRadius = 10
    localView.clipsToBounds = true

    view.insetsLayoutMarginsFromSafeArea = false
    view.addSubview(remoteView)
    view.addSubview(localView) 
}
```

Swift tarafında, bu View'lar doğrudan property olarak tanımlanır ve ilgili ViewController içinde ekrana eklenir:

```swift
override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .black
    setupVideoViews()
    setupButtons()
    layoutUI()
    callManager.stateDelegate = self
}
```

---

### 4.2. Çağrı Başlatma

Bir video çağrısı başlatmak için öncelikle `CallManager` sınıfının bir örneğini oluşturmanız gerekir:

```swift
private let callManager = CallManager()
```

Daha sonra, çağrı başlatmak için aşağıdaki fonksiyonu kullanabilirsiniz. `startCall()`
birkaç saniye sürebilen senkron bir kurulum yapar; bu yüzden **arka plan kuyruğundan**
çağrılmalıdır (main thread'den çağrılırsa UI bu süre boyunca bloklanır):

```swift
DispatchQueue.global(qos: .userInitiated).async {
    let started = self.callManager.startCall(
        localview: localView,    // Yerel video görüntüsü için
        remoteview: remoteView,  // Karşı tarafın videosu için
        domain: domain,          // İstek yapılacak adres
        port: port,              // İstek yapılacak port
        callTo: callTo,          // Aranacak kullanıcı adı/numarası
        fromUser: fromUser,      // Arayan kullanıcı adı/numarası
        extraheaders: nil        // Opsiyonel: Özel header'lar
    )
    if !started {
        // Çağrı başlatılamadı. Sebep, stateDelegate'e .ended ile ayrıca bildirilir
        // (ör. call_lock_busy, CAMERA_PERMISSION_DENIED, webrtc_engine_unavailable).
        DispatchQueue.main.async { self.closeCallScreen() }
    }
}
```

**`startCall()` dönüş değeri:**
- `true` → kurulum başladı; ilerleme `.callId` → `.connected` state'leri ile gelir.
- `false` → çağrı başlatılamadı; sebep `.ended` reason'ı ile bildirilir (bkz. [5.1](#51-ended-reason-değerleri)).
  Bu durumda `endCall()` çağırmak güvenlidir (idempotent).

> ℹ️ **Tek aktif çağrı:** Uygulama genelinde aynı anda yalnızca bir çağrı olabilir. Başka
> bir çağrı sürerken `startCall()` `false` döner ve `.ended("call_lock_busy")` bildirilir.
> Her çağrı için yeni bir `CallManager` oluşturmak da, tek bir örneği tekrar kullanmak da
> desteklenir.

#### 4.2.1. Kullanıcıya Özel Header (User Data) Gönderimi

SDK, çağrı başlatılırken kullanıcıya özel parametrelerin veya header'ların iletilmesine olanak tanır. Bunun için, `startCall` metoduna `[String: String]` headers parametresi iletilir:

```swift
let extra: [String: String] = [
    "X-Device-Model": model,
    "X-OS-Version": ios,
    "X-Client-Version": "iOS-Demo-1.0"
]

callManager.startCall(
    localview: localView,
    remoteview: remoteView,
    domain: domain,
    port: port,
    callTo: callTo,
    fromUser: fromUser,
    extraheaders: extra
)
```

Bu yapı ile kimlik, özel anahtar, token veya isteğe özel başka bir bilgi SIP/WebRTC oturumuna eklenebilir.

> ⚠️ **Not:** Header anahtar ve değerlerinin uygulamanızın iş gereksinimlerine uygun olması gereklidir.

> ℹ️ **Header'lar yalnızca yeni dialog açan INVITE'larda gider (v1.0.5+):** Ağ değişiminde
> gönderilen re-INVITE'larda müşteri header'ları tekrar gönderilmez (karşı tarafta attached
> data'nın ezilmemesi için). Her mesaja SDK versiyonu için `X-SistasRTC-Version` eklenir.

---

#### 4.2.2. Olay Dinleyicisi Ayarlama

Aşağıda, SDK ile bir çağrının nasıl başlatıldığı ve çağrı durumlarını dinlemek için `SistasCallStateListener`'ın nasıl ayarlandığı örneklenmiştir:

```swift
final class CallViewController: UIViewController, SistasCallStateListener {
    private let callManager = CallManager()

    override func viewDidLoad() {
        super.viewDidLoad()
        callManager.stateDelegate = self
    }
    
    func callManager(_ manager: CallManager, didChangeState state: CallState, reason: CallReason) {
        switch state {
        case .ended:
            print("onCallStateChanged -> Call Ended, reason: \(reason)")
            closeCallScreen()   // + CallKit çağrısını sonlandırın (bkz. 6.2)
            
        case .connected:
            print("onCallStateChanged -> Call Connected")
            
        case .callId:
            if case .text(let callId) = reason {
                print("Call ID: \(callId)")
            }
            
        default:
            break
        }
    }

    private func closeCallScreen() {
        if let nav = navigationController {
            nav.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }
}
```

**Açıklama:**
- `stateDelegate`, çağrı durumu değişikliklerini dinleyen ana delegate'dir.
- `didChangeState` fonksiyonu, çağrı durumunu (`state`) ve nedeni (`reason`) parametre olarak alır.
- Tüm delegate çağrıları **main thread'de** yapılır; UI güncellemesi doğrudan yapılabilir.
- `reason` değeri: sayısal SIP kodları `.sipCode(Int)`, diğer tüm sebepler `.text(String)`,
  INFO içerikleri `.info(...)` olarak gelir.

---

#### 4.2.3. Call ID'nin Kullanımı

`startCall` metodu ile çağrı başlatıldığında, çağrı başarılı şekilde başlatılırsa sistem size `callId` (çağrıya özel benzersiz kimlik) döndürür. Bu `callId` değeri, çağrının takibi, sonlandırılması, istatistik/log kaydı veya çağrıya özel işlemler için kullanılabilir.

Çağrı başlatıldığında `callId`, `SistasCallStateListener` üzerinden `.callId` state'i ile birlikte iletilir.

**Örnek Kullanım:**

```swift
func callManager(_ manager: CallManager, didChangeState state: CallState, reason: CallReason) {
    switch state {
    case .callId:
        if case .text(let callId) = reason {
            print("Başlatılan Call ID: \(callId)")
            // Burada callId ile log, kullanıcıya gösterim veya başka işlemler yapılabilir
        }
        
    case .connected:
        print("Çağrı Bağlandı")
        
    case .ended, .disconnected:
        print("Çağrı Bitti")
        closeCallScreen()
        
    default:
        break
    }
}
```

**Call ID Kullanım Alanları:**
- Çağrıyı sonlandırırken
- Çağrıya özel kayıt/log tutarken
- Kullanıcıya çağrı bilgisini gösterirken

> 📝 Her yeni çağrıda farklı bir `callId` üretilir. Paralel veya ardışık çağrılar arasında ayırt edici kimlik olarak kullanılır.

> ⚠️ **Aynı çağrıda `.callId` birden fazla gelebilir (v1.0.5+):** Bağlantı, çağrı cevaplanmadan
> önce koptuysa ve sunucu ilk INVITE'ı hiç görmediyse SDK yeni bir INVITE (yeni Call-ID) ile
> çağrıyı kurtarır. Loglama/eşleştirme için **en son gelen** `callId` değerini kullanın.

---

### 4.3. Çağrı Sonlandırma

Bir çağrıyı sonlandırmak için:

```swift
callManager.endCall()
```

- Çağrı kurulmuşsa **BYE**, henüz cevaplanmamışsa **CANCEL** gönderilir.
- **İdempotent:** Aynı çağrı için birden çok kez çağrılabilir (kapat butonu, `viewWillDisappear`,
  CallKit `CXEndCallAction` vb.); yalnızca ilki işlenir.
- Her thread'den çağrılabilir ve **bloklamaz**.
- Kurulum sürerken (ör. `startCall()` henüz dönmeden) çağrılırsa kurulum güvenle iptal edilir;
  sunucuya INVITE gönderilmez ve `startCall()` `false` döner (v1.0.5.4+).
- Kullanıcı tarafından başlatılan kapatmada ayrıca bir hata reason'ı gönderilmez.

---

### 4.4. Mikrofon ve Kamera Kontrolü

**Mikrofonu aç/kapat:**

```swift
let isMicMuted = callManager.toggleMic()
// Returns: true (kapalı) veya false (açık)
```

**Kameralar arası geçiş (ön/arka):**

```swift
callManager.switchCamera()
```

**Kamerayı geçici olarak kapat/aç:** *(v1.0.4+)*

```swift
// Kamerayı kapat (video gönderimi durdurulur)
callManager.disableLocalCamera()

// Kamerayı aç (video gönderimi devam eder)
callManager.enableLocalCamera()
```

**Kullanım Örneği:**

```swift
@IBAction func cameraToggleButtonTapped(_ sender: UIButton) {
    if isCameraEnabled {
        callManager.disableLocalCamera()
        sender.setTitle("Kamerayı Aç", for: .normal)
        isCameraEnabled = false
    } else {
        callManager.enableLocalCamera()
        sender.setTitle("Kamerayı Kapat", for: .normal)
        isCameraEnabled = true
    }
}
```

> **Kullanım Senaryoları:**
> - 👤 Gizlilik: Hassas anlarda videoyu kapatma
> - 📶 Bant genişliği tasarrufu: Zayıf ağlarda videoyu devre dışı bırakma
> - 🔋 Pil tasarrufu: Uzun görüşmelerde kamera kapatma
> - 🔄 SIP yeniden müzakeresi gerektirmez (hafif işlem)

> ℹ️ **Not:** Kamera kapalıyken karşı taraf siyah ekran görür. Çağrı devam eder, sadece video akışı durur.

---

### 4.5. Otomatik Ses Çıkışı Yönetimi

SDK, ses yönlendirme işlemlerini otomatik olarak yönetir:

- ✅ Bir **Bluetooth kulaklık** veya harici bir ses cihazı bağlıysa, görüşme sesi otomatik olarak bu cihaza yönlendirilir.
- ✅ Eğer harici bir cihaz bağlı değilse, ses çıkışı **sistem hoparlörüne** yönlendirilir.

Bu yapı sayesinde, son kullanıcıdan herhangi bir ek ayar veya müdahale gerektirmez; ses her zaman aktif ve uygun çıkış kanalından iletilir.

> ℹ️ **Not:** Ses çıkışı davranışı, çağrı süresince cihaz bağlantı durumuna göre dinamik olarak güncellenir.
> Görüşme sırasında çıkış ahizeye dönerse (ör. kulaklık çıkarıldığında) SDK sesi yeniden hoparlöre alır.
> Host uygulamanın ses çıkışı için `overrideOutputAudioPort` vb. kod yazmasına gerek yoktur (v1.0.8+).
>
> ⚠️ v1.0.6 ve v1.0.7'de harici cihaz yokken ses ahizeye gidebilir; v1.0.8'e geçilmesi önerilir.

---

### 4.6. Video Çözünürlük Ayarları

```swift
callManager.setVideoConstraints(
    width: 640,   // Genişlik
    height: 480,  // Yükseklik
    fps: 30       // Saniyedeki kare sayısı
)
```

**Varsayılan Değerler:**
- `width = 640`
- `height = 480`
- `fps = 30`

Video çözünürlüğü yapılandırma isteği parametreleri özel olarak belirtilmezse varsayılan parametre değerleri kullanılır. İstenildiğinde parametreler değiştirilerek video çözünürlük ayarları yapılandırılabilir.

> ℹ️ **Değerler üst sınırdır (tavan):** Kamera, verilen çözünürlük ve FPS'i **aşmayan**
> desteklenen en büyük formatla açılır (yön bağımsız: 640x480 ile 480x640 aynı kabul edilir).
> Cihazda bu sınırın altında format yoksa en küçük format seçilir ve uyarı loglanır.
> `setVideoConstraints` çağrısı `startCall()`'dan **önce** yapılmalıdır; bir sonraki çağrıya uygulanır.

---

### 4.7. Bağlantı Yenileme Ayarları

```swift
callManager.setReconnectOptions(
    maxReconnectAttempts: 10,    // Yeniden bağlanma deneme sayısı
    reconnectDelayMs: 3000       // Yeniden bağlanma deneme aralığı (ms)
)
```

**Varsayılan Değerler:**
- `maxReconnectAttempts = 10`
- `reconnectDelayMs = 3000` (3 saniye)

Bağlantı yenileme isteği özel olarak belirtilmezse varsayılan parametre değerleri kullanılır. Yani 3'er saniye aralıklarla 10 kez yeniden bağlanmayı dener. İstenildiğinde parametreler değiştirilerek yeniden bağlanma yapılandırılabilir.

**Yeniden bağlanma davranışı (v1.0.5+):**

| Durum | SDK davranışı |
|-------|---------------|
| Çağrı kurulu (cevaplanmış) | Yeni ağda ICE restart + re-INVITE; çağrı devam eder (`.networkChange`) |
| Cevaplanmamış, sunucu INVITE'ı görmemiş | Yeni Call-ID ile INVITE tekrar gönderilir (yeni `.callId` gelir) |
| Cevaplanmamış, sunucu INVITE'a yanıt vermiş | Çift çaldırmayı önlemek için CANCEL + `.ended("RECONNECT_BEFORE_ANSWER")` |
| Deneme hakkı bitti | `.ended("reconnect_failed")` |
| WebSocket hiç açılamadı | `.ended("ws_connect_failed")` |

---

### 4.8. Çağrı Sırasında Mesajlaşma (SIP INFO)

SDK, aktif bir çağrı süresince iki uç arasında **SIP INFO** protokolü üzerinden metin mesajı gönderme/alma özelliği sunar. Bu özellik, Türkçe karakterler ve emoji dahil tüm UTF-8 karakterleri destekler ve Android SDK ile tam interoperabilite sağlar.

#### 4.8.1. Mesaj Gönderme

```swift
// Basit metin
let success = callManager.sendChatMessage("Merhaba!")

// Türkçe karakterler
let success = callManager.sendChatMessage("Şşş, görüşme başladı")

// Emoji desteği
let success = callManager.sendChatMessage("👋 Selam!")

// Başarı kontrolü
if !success {
    print("Mesaj gönderilemedi - çağrı aktif değil veya bağlantı yok")
}
```

**Önemli Notlar:**
- ✅ Mesaj göndermek için aktif bir çağrı olmalı (`startCall` çağrılmış olmalı)
- ✅ WebSocket bağlantısı aktif olmalı
- ✅ Boş string (`""`) gönderilebilir
- ⚠️ Çok büyük mesajlar (>15KB) önerilmez
- ⚠️ Çağrı yokken `sendChatMessage` çağrılırsa `false` döner, mesaj gönderilmez

#### 4.8.2. Mesaj Alma

Gelen mesajlar ayrı bir protokol olan `SistasCallMessagingDelegate`'in `didReceiveSipInfo`
metodu ile alınır. İki şekilde bağlanabilir:

- `callManager.messagingDelegate = self` ile açıkça atayarak, **veya**
- `stateDelegate` olarak atanan nesne `SistasCallMessagingDelegate`'e de uyuyorsa SDK onu otomatik kullanır.

```swift
extension CallViewController: SistasCallStateListener, SistasCallMessagingDelegate {
    
    func callManager(_ manager: CallManager, didChangeState state: CallState, reason: CallReason) {
        // Çağrı durumu değişiklikleri burada işlenir
    }
    
    func callManager(_ manager: CallManager, didReceiveSipInfo contentType: String, body: String) {
        // 🆕 Gelen mesajlar burada teslim edilir
        print("Mesaj alındı: \(body)")
        
        // UI güncelleme (zaten main thread'dedir)
        chatTextView.text += "\n[Karşı taraf]: \(body)"
    }
}
```

**Önemli Notlar:**
- ✅ `didReceiveSipInfo` **main thread'de** çağrılır, UI güncellemesi güvenlidir
- ✅ `CHATB64V2|<GÖNDEREN>|<base64>` ve eski `CHATB64|<base64>` formatındaki mesajlar otomatik decode edilir; uygulamaya yalnızca metin iletilir
- ✅ SDK'nın kontrol mesajları (kamera değiştirme, fotoğraf, keep-alive) buraya **ulaşmaz**
- ✅ Eski formatla gelen mesajlar (CHATB64 olmadan) olduğu gibi iletilir (geriye dönük uyumluluk)

#### 4.8.3. Filtrelenen Mesajlar

Aşağıdaki mesajlar SDK içinde işlenir ve `didReceiveSipInfo` callback'ine **ulaşmaz**:

| Mesaj | Davranış |
|-------|----------|
| `SWITCHCAMERA` | Kamera değiştirme (SDK tarafından otomatik işlenir) |
| `PHOTO` | Fotoğraf yakalama isteği (SDK tarafından otomatik işlenir) |
| `PHOTOSTART\|...` | Fotoğraf chunk'ları (SDK içinde tüketilir) |
| `PHOTOCHUNK\|...` | Fotoğraf chunk'ları (SDK içinde tüketilir) |
| `PHOTOEND\|...` | Fotoğraf chunk'ları (SDK içinde tüketilir) |
| `updatemessage` | Softphone keep-alive (case-insensitive, SDK içinde tüketilir) |

#### 4.8.4. Android ↔ iOS Interoperability

Bu özellik, Android SDK ile birebir uyumludur:

✅ iOS → Android: iOS'tan gönderilen mesajlar Android tarafında doğru decode edilir  
✅ Android → iOS: Android'den gönderilen mesajlar iOS tarafında doğru decode edilir  
✅ Türkçe karakter desteği: Şşş, Ğğ, İı, Çç, Öö, Üü karakterleri kayıpsız taşınır  
✅ Emoji desteği: 👋 🎉 ❤️ gibi emojiler tam destek  
✅ UTF-8 güvenli: Wire'da Base64 ile taşındığı için karakter bozulması olmaz

**Wire formatı (v1.0.5+):** Gönderilen mesajlar `CHATB64V2|SOURCE|<base64>` olarak gider.
`SOURCE` gönderen alanıdır (mobil taraf her zaman `SOURCE`); SIP trafiğini dinleyen sistemlerin
mesajı kimin yazdığını ayırt etmesi içindir ve uygulamaya iletilmez. Eski `CHATB64|` formatı
okuma tarafında desteklenmeye devam eder.

**Örnek Kullanım Senaryoları:**
- 💬 Çağrı sırasında metin sohbet
- 📍 Konum/adres bilgisi paylaşımı
- 📝 Not/talimat gönderimi
- ⚠️ Acil durum mesajları

---

### 4.9. Ağ (VPN) ve Log Ayarları

Bu ayarlar statiktir; uygulama başlangıcında (ör. `AppDelegate`) ve çağrı başlatılmadan önce yapılmalıdır.

**VPN arayüzleri (v1.0.5+):**

```swift
// Varsayılan: true (VPN arayüzleri ICE aday taramasına DAHİL)
CallManager.setIncludeVPNNetworks(true)
```

Varsayılan değer `true`'dur. Medyaya VPN üzerinden erişilen ortamlar (ör. SBC'nin private IP
verdiği UAT kurulumları) ek ayar gerektirmeden çalışır. Gerçek müşteri cihazlarında VPN arayüzü
bulunmadığından bu varsayılan PROD'u etkilemez. VPN'i tamamen dışlamak isteyen entegrasyonlar
`false` geçebilir.

**Loglama:**

SDK logları varsayılan olarak `os_log` (subsystem: `com.sistas.rtc`) ile yazılır. Logları kendi
sisteminize (dosya, Crashlytics vb.) yönlendirmek için `SistasLogger` protokolünü uygulayın:

```swift
final class MyLogger: SistasLogger {
    func log(_ message: String, level: SistasLogLevel, file: String, function: String, line: Int) {
        // ör. dosyaya yaz / Crashlytics.log(...)
    }
}
SistasLoggerManager.shared.setLogger(MyLogger())
```

Varsayılan logger'ın seviyesi `DefaultSistasLogger.minimumLevel` ile ayarlanabilir
(`.debug`, `.info`, `.warning`, `.error`).

> ⚠️ **Logger thread'i (v1.0.6+):** Özel logger her zaman SDK'nın arka plan log kuyruğundan,
> sırası korunarak çağrılır; SDK log yazılmasını beklemez. Logger içinde UI güncellemesi
> yapılıyorsa bu işlem `DispatchQueue.main` üzerinden yapılmalıdır.

Teşhis amaçlı WebRTC iç loglarını ayrıntılı seviyeye almak için (çok konuşkandır, yalnızca
destek ekibinin istediği teşhis build'lerinde kullanın):

```swift
CallManager.enableVerboseWebRTCLogging()
```

> 📝 Destek talebinde lütfen çağrının başından sonuna kadar olan **tüm** SDK loglarını ve
> ilgili `callId` değerini iletin. Loglarda SDK versiyonu `I.` önekiyle (ör. `I.1.0.8`) görünür.

---

## 5. CallState Enum Değerleri

SDK, çağrı durumlarını aşağıdaki `CallState` enum değerleri ile bildirir:

| State | Açıklama |
|-------|----------|
| `.callId` | Çağrı başarıyla başlatıldı, Call ID döndürüldü |
| `.connected` | Çağrı bağlantısı kuruldu |
| `.disconnected` | Bağlantı kesildi |
| `.info` | Bilgilendirme mesajı (örn: switchCamera, photo isteği) |
| `.networkChange` | Ağ değişikliği algılandı, yeniden bağlanma başlatıldı |
| `.ended` | Çağrı sonlandırıldı |
| `.notAcceptableHere` | SDP uyuşmazlığı (488) |
| `.createAnswerError` | Answer oluşturma hatası |
| `.serverInternalError` | Sunucu hatası (500) |
| `.sdpEmpty` | SDP boş geldi |
| `.unknown` | Bilinmeyen durum |

### 5.1. Ended Reason Değerleri

`.ended` state'i aşağıdaki reason'larla gelebilir:

**SIP kodları (`.sipCode(Int)`):**

| Reason | Anlamı |
|--------|--------|
| `.sipCode(200)` | Karşı taraf çağrıyı kapattı (BYE) |
| `.sipCode(487)` | Cevaplanmamış çağrı iptal edildi (CANCEL) |
| `.sipCode(4xx/5xx/6xx)` | Sunucu çağrıyı reddetti (bkz. [Yaygın SIP Kodları](#yaygın-sip-kodları)) |

**SDK sebepleri (`.text(String)`):**

| Reason | Anlamı | Sürüm |
|--------|--------|-------|
| `CAMERA_PERMISSION_DENIED` | Kamera izni yok; çağrı başlatılmadı | 1.0.5.3 |
| `MICROPHONE_PERMISSION_DENIED` | Mikrofon izni yok; çağrı başlatılmadı | 1.0.5.3 |
| `CAMERA_UNAVAILABLE` | Yerel medya kurulamadı; sessiz çağrıyı önlemek için iptal edildi | 1.0.5.3 |
| `call_lock_busy` | Başka bir çağrı zaten aktif | 1.0.5 |
| `webrtc_engine_unavailable` | WebRTC motoru yanıt vermiyor / bağlantı oluşturulamadı | 1.0.5 |
| `webrtc_offer_failed` | Yerel SDP üretilemedi/ayarlanamadı | 1.0.5.4 |
| `invalid_server_url` | `domain`/`port` ile geçerli sunucu adresi oluşturulamadı | 1.0.5 |
| `ws_connect_failed` | Sunucuya WebSocket bağlantısı kurulamadı | 1.0.5 |
| `call_setup_timeout` | 30 sn içinde çağrı kurulumu tamamlanamadı (INVITE gönderilemedi) | 1.0.5 |
| `invite_timeout` | INVITE'a 30 sn içinde sunucudan hiç yanıt gelmedi | 1.0.5.1 |
| `RECONNECT_BEFORE_ANSWER` | Çağrı cevaplanmadan bağlantı koptu; çift çaldırmayı önlemek için iptal edildi | 1.0.5 |
| `reconnect_failed` | Yeniden bağlanma denemeleri tükendi | 1.0.5 |
| `stale_lock_reclaimed` | Çağrı kurulumda 45 sn'den uzun askıda kaldı, yeni çağrı devraldı (eski `CallManager`'a gelir) | 1.0.5.4 |

> ℹ️ `CAMERA_PERMISSION_DENIED`, `MICROPHONE_PERMISSION_DENIED` ve `CAMERA_UNAVAILABLE`
> sebep kodları Android SDK ile ortaktır.

---

## 6. Entegrasyon ve Yayın Sürecinde Dikkat Edilmesi Gerekenler

### ⚠️ Önemli Notlar

1. **Minimum iOS Sürümü:** iOS 13 ve üzeri olarak ayarlanmalıdır. Daha düşük sürümlerde çalışma garantisi verilmemektedir.

2. **SIP Hata Kodları:** Çağrı durumu değiştiğinde dönen reason kodları loglanmalı ve gerekli durumlarda kullanıcıya bilgilendirme yapılmalıdır.

3. **Hata Yönetimi:** Tüm 4xx, 5xx ve 6xx hata kodları uygun şekilde loglanmalı ve teknik ekip tarafından incelenmelidir.

### 6.1. Thread Kuralları

| API | Thread |
|-----|--------|
| `startCall()` | **Arka plan** kuyruğu (senkron kurulum birkaç sn sürebilir) |
| `endCall()`, `toggleMic()`, kamera kontrolleri, `sendChatMessage()` | Herhangi bir thread; bloklamaz |
| Delegate callback'leri | SDK her zaman **main thread**'de çağırır |
| Özel logger (`SistasLogger`) | SDK'nın arka plan log kuyruğu (v1.0.6+) |

### 6.2. CallKit Senkronizasyonu

SDK CallKit'i **yönetmez**; yalnızca `.ended` event'i gönderir. Çağrı ekranının veya CallKit
çağrısının takılı kalmaması için:

- `.ended` state'inde reason ne olursa olsun CallKit çağrısını sonlandırın
  (`CXProvider.reportCall(with:endedAt:reason:)`) ve çağrı ekranını kapatın.
- `startCall()` `false` döndüğünde de CallKit çağrısını sonlandırın.
- CallKit'ten gelen `CXEndCallAction` içinde `callManager.endCall()` çağırın.

`.ended` birden fazla kez gelebileceği için kapatma kodunuz idempotent olmalıdır.

### Yaygın SIP Kodları

| Kod | Anlamı |
|-----|--------|
| 200 | OK - Başarılı |
| 400 | Bad Request - Hatalı istek |
| 403 | Forbidden - Yasaklandı |
| 404 | Not Found - Bulunamadı |
| 408 | Request Timeout - İstek zaman aşımı |
| 480 | Temporarily Unavailable - Geçici olarak kullanılamıyor |
| 486 | Busy Here - Meşgul |
| 487 | Request Terminated - İstek sonlandırıldı |
| 488 | Not Acceptable Here - Kabul edilemez (SDP sorunu) |
| 500 | Server Internal Error - Sunucu hatası |
| 503 | Service Unavailable - Servis kullanılamıyor |
| 603 | Decline - Reddedildi |

---

## 7. Hata Yönetimi

Çağrı veya bağlantı süreçlerinde oluşabilecek hatalar için:

1. **CallStateListener** delegate metodlarını kullanarak hata yönetimi yapın
2. Geliştirme aşamasında **log çıktıları** `CallManager` ve `WebRtcClient` üzerinden takip edin
3. Tüm **4xx, 5xx ve 6xx** hata kodları uygun şekilde loglayın
4. Kritik hatalar için kullanıcıya bilgilendirme gösterin

**Örnek Hata Yönetimi:**

```swift
func callManager(_ manager: CallManager, didChangeState state: CallState, reason: CallReason) {
    switch state {
    case .notAcceptableHere:
        showError("Bağlantı kurulamadı. Lütfen tekrar deneyin.")
        
    case .serverInternalError:
        showError("Sunucu hatası. Lütfen daha sonra tekrar deneyin.")
        
    case .ended:
        endCallKitCall()   // her durumda
        switch reason {
        case .sipCode(let code) where code >= 400:
            showError("Çağrı sonlandırıldı. Hata kodu: \(code)")
        case .text("CAMERA_PERMISSION_DENIED"), .text("MICROPHONE_PERMISSION_DENIED"):
            showPermissionAlert()      // Ayarlar'a yönlendir
        case .text("call_lock_busy"):
            showError("Devam eden bir görüşme var.")
        case .text("ws_connect_failed"), .text("invite_timeout"), .text("call_setup_timeout"),
             .text("webrtc_engine_unavailable"), .text("webrtc_offer_failed"),
             .text("CAMERA_UNAVAILABLE"), .text("reconnect_failed"),
             .text("RECONNECT_BEFORE_ANSWER"), .text("invalid_server_url"):
            showError("Görüşme kurulamadı. Lütfen tekrar deneyin.")
        default:
            break   // normal kapanış (200, 487, stale_lock_reclaimed)
        }
        closeCallScreen()
        
    default:
        break
    }
}
```

---

## 8. Tüm Public API'lar

### CallManager Metodları

```swift
// Çağrı Yönetimi
func startCall(localview: RTCMTLVideoView,
               remoteview: RTCMTLVideoView,
               domain: String,
               port: Int,
               callTo: String,
               fromUser: String,
               extraheaders: [String: String]?) -> Bool  // v1.0.5: Returns success

func endCall()

// Process-wide call state (v1.0.5)
static var isCallActive: Bool  // Check if ANY call is active
static func resetCallState()  // ⚠️ Emergency only - never call with active call

// Ağ ve teşhis (statik, çağrıdan önce)
static func setIncludeVPNNetworks(_ include: Bool)  // v1.0.5+, varsayılan true
static func enableVerboseWebRTCLogging()            // v1.0.5+, yalnızca teşhis

// Delegate'ler
weak var stateDelegate: SistasCallStateListener?
weak var messagingDelegate: SistasCallMessagingDelegate?   // v1.0.5+

// Mikrofon Kontrolü
func toggleMic() -> Bool

// Kamera Kontrolü
func switchCamera()
func disableLocalCamera()  // v1.0.4+
func enableLocalCamera()   // v1.0.4+

// Mesajlaşma (v1.0.5+)
func sendChatMessage(_ text: String) -> Bool

// Yapılandırma
func setVideoConstraints(width: Int, height: Int, fps: Int)
func setReconnectOptions(maxReconnectAttempts: Int, reconnectDelayMs: Int)
```

### Delegate Protokolleri

```swift
protocol SistasCallStateListener: AnyObject {
    func callManager(_ manager: CallManager, 
                    didChangeState state: CallState, 
                    reason: CallReason)
}

// Çağrı sırasında mesaj alma (v1.0.5+)
@objc protocol SistasCallMessagingDelegate: AnyObject {
    func callManager(_ manager: CallManager,
                    didReceiveSipInfo contentType: String,
                    body: String)
}
```

### CallReason

```swift
enum CallReason: Equatable {
    case sipCode(Int)          // 200 / 4xx / 5xx / 6xx
    case info(InfoPayload)     // SIP INFO içerikleri
    case text(String)          // Call-ID ve SDK sebep kodları
}
```

### Loglama

```swift
protocol SistasLogger { func log(_ message: String, level: SistasLogLevel, file: String, function: String, line: Int) }
SistasLoggerManager.shared.setLogger(_ logger: SistasLogger)
DefaultSistasLogger().minimumLevel   // .debug / .info / .warning / .error
```

---

## 9. Özet Akış

1. ✅ SDK'yı (SPM önerilir) ve WebRTC'yi (M120 – M157) projenize ekleyin
2. ✅ `Info.plist` izinlerini ekleyin ve izinleri **çağrıdan önce** isteyin
3. ✅ Minimum SDK seviyesini iOS 13+ olarak ayarlayın
4. ✅ Video View'larını (`RTCMTLVideoView`) tanımlayın
5. ✅ `startCall()`'ı arka plan kuyruğundan çağırın, dönüş değerini kontrol edin
6. ✅ `SistasCallStateListener` ile durum değişikliklerini dinleyin
7. ✅ `.ended` geldiğinde (tüm reason'larda) CallKit çağrısını ve ekranı kapatın
8. ✅ Logları kendi sisteminize yönlendirin (`SistasLoggerManager`)

---

## 10. Demo Proje

Tam çalışan bir örnek için proje içindeki demo uygulamayı inceleyebilirsiniz.

---

## 11. Destek

Herhangi bir sorun veya soru için:
- 📧 Email: ahmet.singan@sistas.com.tr
- 🌐 Web: https://sistas.com.tr

---

---

## 12. Sürüm Geçmişi

### v1.0.8 (Aralık 2026) — Ses çıkışı düzeltmesi
- Harici cihaz yokken ses yeniden hoparlörden gelir (1.0.6/1.0.7'de ahizeye gidebiliyordu)
- Görüntülü görüşmeye uygun ses modu (VideoChat); çağrı boyunca ses çıkışı koruması

### v1.0.7 (Kasım 2026)
- v1.0.6 değişikliklerini içerir; SPM üzerinden sürüm güncellemesi ile dağıtılan ilk sürüm

### v1.0.6 (Kasım 2026) — WebRTC M157 ses desteği, SPM
- WebRTC M120 – M157 desteği: M157'de mikrofon sesinin gitmemesi ve iki yönlü sessizlik giderildi
  (mikrofon girişi ve ses oturumu kategorisi SDK tarafından otomatik ayarlanır)
- SIP: ACK 200 OK alınır alınmaz gönderilir; tekrarlanan 200 OK / re-INVITE'a standarda uygun cevap
- Loglar çağrı akışını bekletmez (özel logger arka plan kuyruğundan çağrılır)
- Swift Package Manager desteği

### v1.0.5.5 (Ekim 2026) — Hotfix
- Çağrı sonunda (endCall, BYE veya `ws_connect_failed` sonrası) SIP istemcisi bellekten çıkarken oluşan crash giderildi

### v1.0.5.4 (Ekim 2026) — Crash-hardening
- Prod crash'in kök nedeni giderildi: önceki çağrının bağlantı kapanışı artık uygulama genelinde bekleniyor (her çağrıda yeni `CallManager` kullanan entegrasyonlar dahil)
- SDK genelinde force-unwrap kaldırıldı, thread güvenliği sağlandı
- Kurulum sırasında `endCall()` güvenli; hızlı aç-kapa-aç senaryoları sağlamlaştırıldı
- Güvenli stale-lock devralma, yetim kilit düzeltmesi, SIP istemcisi sızıntısı giderildi
- Yeni reason'lar: `webrtc_offer_failed`, `stale_lock_reclaimed`

### v1.0.5.3 (Eylül 2026) — Sessiz çağrı önlemi
- Kamera/mikrofon izin ön kontrolü; yerel medya kurulamazsa çağrı başlatılmaz
- Yeni reason'lar: `CAMERA_PERMISSION_DENIED`, `MICROPHONE_PERMISSION_DENIED`, `CAMERA_UNAVAILABLE`

### v1.0.5.1 (Temmuz 2026) — Askıda kalma düzeltmeleri
- INVITE-yanıt zaman aşımı (`invite_timeout`, 30 sn), stale-lock kurtarma (45 sn)
- WebSocket açılmadan INVITE gönderilmesi yarışı giderildi, `endCall()` idempotent

### v1.0.5 (Haziran–Temmuz 2026)
- Ağ değişiminde çift ses sorunu çözüldü, re-INVITE güvenilirliği
- Çağrı sırasında mesajlaşma (CHATB64V2), process-wide call lock
- Donma/deadlock düzeltmeleri, WebRTC motor sağlık kontrolü, VPN ayarı (`setIncludeVPNNetworks`)
- Yeniden bağlanma kurtarma stratejisi, userdata yalnızca yeni dialog'da

**Detaylar için:** https://github.com/SISTASOSS/sistas-video-sdk/releases

---

**Son Güncelleme:** Aralık 2026  
**SDK Versiyonu:** 1.0.8  
**Platform:** iOS 13+
