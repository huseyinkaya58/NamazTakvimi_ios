# Namaz Takvimi – iOS Uygulaması

Her gün ayrı bir takvim yaprağı gösteren bir uygulama. Yaprakta günün ayeti ya da hadisi, beş vakit namaz için tik kutuları ve sıradaki namaz vaktinin saati var. Arka plan sade, tasavvufi bir desen. Vakitten önce (15, 30, 45 dk ve 1 saat; istediğin kadarını birlikte seçebilirsin) ve vakit girince bildirim gelir. 3 bildirim sesi var: Tını, Kristal, Uyarı. İstersen telefonun kendi sesini de seçebilirsin. Ayarlar'daki "Telefondan ses seç" ile telefonundaki bir ses dosyasını da kullanabilirsin; dosya sadece telefonda kalır. Açık ve koyu renk modu var.

Bu klasör **Mac olmadan** derlenecek şekilde hazırlandı. Derleme, GitHub'ın ya da Codemagic'in internetteki Mac sunucularında yapılır.

---

## Yol 1 — Ücretsiz: kendi iPhone'una kur (Windows + GitHub + Sideloadly)

### A) Uygulamayı GitHub'da derle
1. **github.com** adresinde ücretsiz bir hesap aç.
2. Sağ üstteki **+ → New repository** yolunu izle. Ad olarak `NamazTakvimi` yaz ve **Public** seç. Public depolarda Mac derleme süresi ücretsiz. → **Create repository**
3. Açılan sayfada **uploading an existing file** bağlantısına tıkla. Bu zip'in içindeki her şeyi (`NamazTakvimi` klasörü, `project.yml`, `codemagic.yaml`, `BENIOKU.md`) sürükleyip bırak → **Commit changes**.
4. `.github` klasörü gizli olduğu için sürüklerken gelmeyebilir. Gelmediyse:
   **Add file → Create new file** yolunu izle. Dosya adı olarak `.github/workflows/derle.yml` yaz, `derle.yml` dosyasının içeriğini yapıştır → **Commit**.
5. Üstteki **Actions** sekmesini aç. "iOS uygulamasını derle" işi çalışmaya başlar ve yaklaşık 5-10 dakika sürer.
   - Yeşil tik çıkarsa işe tıkla. Sayfanın altındaki **Artifacts** bölümünden **NamazTakvimi-ipa** dosyasını indir ve zip'ten çıkar. İçinden `NamazTakvimi.ipa` çıkar.
   - Kırmızı çarpı çıkarsa hata sayfasının ekran görüntüsünü ya da metnini Claude'a gönder.

### B) iPhone'a kur
1. Windows'a Apple'ın sitesinden **iTunes** ve **iCloud** programlarını kur. Microsoft Store sürümünü değil, apple.com'dakini kullan.
2. **sideloadly.io** adresinden **Sideloadly** programını indirip kur.
3. iPhone'u kabloyla bilgisayara bağla ve telefonda "Bu bilgisayara güven" uyarısına onay ver.
4. Sideloadly'yi aç, `NamazTakvimi.ipa` dosyasını pencereye sürükle, Apple ID'ni yaz → **Start**.
5. iPhone'da:
   - **Ayarlar → Gizlilik ve Güvenlik → Geliştirici Modu** seçeneğini aç. Telefon yeniden başlar.
   - **Ayarlar → Genel → VPN ve Cihaz Yönetimi** bölümünde Apple ID'ne **Güven** de.
6. Uygulama ana ekranda görünür.

> Ücretsiz Apple ID ile kurulan uygulama **7 günde bir** yenilenmeli. Telefonu bilgisayara bağla ve Sideloadly'de tekrar **Start**'a bas. Kayıtların silinmez.

---

## Yol 2 — App Store'a koy (ücretli Apple geliştirici hesabı)

### 1. Apple Developer Program'a üye ol
- **developer.apple.com/programs** adresinden "Bireysel" (Individual) olarak kaydol.
- Ücret yıllık 99 ABD doları ya da kayıt sırasında gösterilen yerel karşılığıdır. Onay genellikle 1-2 gün sürer.

### 2. Uygulama kimliğini belirle
- `project.yml` ve `codemagic.yaml` dosyalarındaki `com.namaztakvimi.app` yazısını sana özel bir adla değiştir. Örnek: `com.ahmetyilmaz.namaztakvimi`.

### 3. App Store Connect'te uygulamayı oluştur
- **appstoreconnect.apple.com → Uygulamalar → + → Yeni Uygulama** yolunu izle.
- Platform: iOS. Ad: "Namaz Takvimi" ya da başka bir ad (App Store'da benzersiz olmalı). Dil: Türkçe. Paket kimliği: 2. adımdaki ad.

### 4. App Store Connect API anahtarı oluştur
- **App Store Connect → Kullanıcılar ve Erişim → Entegrasyonlar → App Store Connect API** yolunu izle. Yeni anahtar oluştur ve rol olarak **App Manager** seç.
- `.p8` dosyasını indir. Bu dosya bir kez indirilebilir, kaybetme. **Issuer ID** ve **Key ID** değerlerini de not et.

### 5. Codemagic ile derle ve yükle
1. **codemagic.io** adresinde GitHub hesabınla giriş yap. Ücretsiz planda her ay 500 dakika Mac derleme süresi var.
2. **Teams → Personal Account → Integrations → Developer Portal** yolunu izle. API anahtarını ekle ve adını **AppStoreConnectAnahtari** koy.
3. **Add application** ile GitHub'daki `NamazTakvimi` deposunu seç. Codemagic `codemagic.yaml` dosyasını kendisi bulur.
4. **Start new build → app-store** yolunu izle. Codemagic derler, imzalar ve **TestFlight**'a yükler.
5. iPhone'a **TestFlight** uygulamasını kur. Uygulamanı oradan deneyebilirsin, 7 gün sınırı yok.

### 6. App Store sayfasını doldur ve incelemeye gönder
App Store Connect'te uygulamanın sayfasında şunlar gerekir:
- **Ekran görüntüleri:** iPhone 6,9" boyutunda en az 3 tane. TestFlight'tan kurduğun uygulamadan ekran görüntüsü alabilirsin.
- **Açıklama, anahtar kelimeler, destek web adresi.**
- **Gizlilik politikası web adresi** (zorunlu). Uygulama konum kullanıyor. Konum yalnızca vakit hesabı için kullanılıyor, kayıtlar telefonda kalıyor ve hiçbir veri toplanmıyor.
- **Uygulama Gizliliği** bölümü: "Veri toplanmıyor" seçilebilir. Konum bilgisi yalnızca vakitleri almak için gönderiliyor (api.aladhan.com) ve saklanmıyor.
- **Yaş derecelendirmesi** anketi ve **fiyat** (ücretsiz).
- Hepsi tamam olunca: **İncelemeye Gönder**. Apple incelemesi genellikle 1-3 gün sürer.

---

## Yol 3 — Mac ile (varsa)
1. `brew install xcodegen` ve ardından bu klasörde `xcodegen generate` komutunu çalıştır.
2. Oluşan `NamazTakvimi.xcodeproj` dosyasını Xcode'da aç.
3. **Signing & Capabilities** bölümünde Team olarak Apple ID'ni seç.
4. iPhone'u bağla ve ▶︎ butonuna bas.

---

## Dosyalar
| Dosya | İçerik |
|---|---|
| project.yml | Xcode projesi tanımı (XcodeGen) |
| .github/workflows/derle.yml | GitHub'da ücretsiz derleme |
| codemagic.yaml | App Store / TestFlight'a derleme ve yükleme |
| NamazTakvimi/NamazTakvimiApp.swift | Uygulamanın giriş noktası |
| NamazTakvimi/Model.swift | Günlük kayıt ve tarih yardımcıları |
| NamazTakvimi/Soz.swift | Günün ayeti / hadisi |
| NamazTakvimi/VakitHesap.swift | İnternetsiz namaz vakti hesabı |
| NamazTakvimi/VakitServisi.swift | Konum, şehir, vakitleri indirme |
| NamazTakvimi/Bildirimler.swift | Vakit bildirimleri |
| NamazTakvimi/Tema.swift | Renkler ve arka plan |
| NamazTakvimi/ContentView.swift | Ana ekran |
| NamazTakvimi/Parcalar.swift | Ekran parçaları, ayarlar |
| NamazTakvimi/Assets.xcassets | Uygulama simgesi |
| NamazTakvimi/Sesler | Bildirim sesleri: Tını, Kristal, Uyarı (.wav) |

## Yazı tipi
İmzadaki yazı tipi **Montserrat SemiBold**. SIL Open Font License 1.1 ile lisanslıdır; uygulamaya gömülebilir. Lisans metni pakette `Montserrat-OFL.txt` dosyasındadır.
