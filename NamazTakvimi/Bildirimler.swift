import Foundation
import UserNotifications
import AVFoundation
import AudioToolbox

/// Her vakit için iki yerel bildirim: 15 dakika önce ve vakit girdiğinde.
/// iOS en fazla 64 bekleyen bildirime izin verdiği için önümüzdeki 6 gün planlanır;
/// uygulama her açıldığında liste yenilenir.
@MainActor
enum Bildirimler {
    /// Seçilebilir hatırlatma süreleri (dakika)
    static let sureler = [15, 30, 45, 60]
    /// Seçilebilir sesler: (dosya adı, görünen ad, açıklama). "varsayilan" = telefonun sesi
    static let sesler: [(String, String, String)] = [
        ("varsayilan", "Varsayılan", "Telefonun kendi bildirim sesi"),
        ("tini", "Tını", "İki notalı berrak ding-dong"),
        ("kristal", "Kristal", "Hızlı yükselen arpej"),
        ("uyari", "Uyarı", "Üçlü bip, iki kez – en dikkat çekici"),
    ]

    /// Seçili hatırlatma süreleri ("15,30" biçiminde saklanır; boş = sadece vakit girince)
    static var onceDakikalar: [Int] {
        guard let s = UserDefaults.standard.string(forKey: "onceler") else {
            let eski = UserDefaults.standard.integer(forKey: "once") // eski sürümden
            return [sureler.contains(eski) ? eski : 15]
        }
        return s.split(separator: ",").compactMap { Int($0) }.filter { sureler.contains($0) }.sorted()
    }

    static func sureListesi(_ l: [Int]) -> String {
        let y = l.sorted().map { $0 == 60 ? "1 saat" : "\($0) dk" }
        guard y.count > 1 else { return y.first ?? "" }
        return y.dropLast().joined(separator: ", ") + " ve " + y.last!
    }
    static var secilenSes: String {
        let s = UserDefaults.standard.string(forKey: "ses") ?? "tini"
        if s == "ozel", ozelDosya != nil { return s }
        return sesler.contains { $0.0 == s } ? s : "tini"
    }

    // MARK: Telefondan seçilen özel ses
    // iOS bildirim sesini uygulamanın Library/Sounds klasöründen çalabilir.
    // Seçilen dosya buraya en fazla 29 saniyelik .caf olarak dönüştürülüp kopyalanır;
    // dosya telefonda kalır, hiçbir yere yüklenmez.

    static var ozelDosya: String? { UserDefaults.standard.string(forKey: "ozelSesDosya") }

    static func sesKlasoru() -> URL {
        FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0].appendingPathComponent("Sounds")
    }

    struct SesHatasi: Error {}

    @discardableResult
    static func ozelSesKaydet(_ kaynak: URL) throws -> String {
        let erisim = kaynak.startAccessingSecurityScopedResource()
        defer { if erisim { kaynak.stopAccessingSecurityScopedResource() } }

        let klasor = sesKlasoru()
        try FileManager.default.createDirectory(at: klasor, withIntermediateDirectories: true)

        let ad = "ozel-\(Int(Date().timeIntervalSince1970)).caf"
        let hedef = klasor.appendingPathComponent(ad)

        let giris = try AVAudioFile(forReading: kaynak)
        let bicim = giris.processingFormat
        let ayar: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: bicim.sampleRate,
            AVNumberOfChannelsKey: bicim.channelCount,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false,
        ]
        let cikis = try AVAudioFile(forWriting: hedef, settings: ayar,
                                    commonFormat: bicim.commonFormat, interleaved: bicim.isInterleaved)

        let toplam = min(giris.length, AVAudioFramePosition(bicim.sampleRate * 29))
        let parca: AVAudioFrameCount = 8192
        guard let tampon = AVAudioPCMBuffer(pcmFormat: bicim, frameCapacity: parca) else { throw SesHatasi() }
        var okunan: AVAudioFramePosition = 0
        while okunan < toplam {
            let kalan = AVAudioFrameCount(min(AVAudioFramePosition(parca), toplam - okunan))
            try giris.read(into: tampon, frameCount: kalan)
            if tampon.frameLength == 0 { break }
            try cikis.write(from: tampon)
            okunan += AVAudioFramePosition(tampon.frameLength)
        }
        guard okunan > 0 else { throw SesHatasi() }

        // eski özel sesi sil
        if let eski = ozelDosya { try? FileManager.default.removeItem(at: klasor.appendingPathComponent(eski)) }
        let gorunenAd = kaynak.deletingPathExtension().lastPathComponent
        UserDefaults.standard.set(ad, forKey: "ozelSesDosya")
        UserDefaults.standard.set(gorunenAd, forKey: "ozelSesAd")
        UserDefaults.standard.set("ozel", forKey: "ses")
        return gorunenAd
    }

    static func sureYazi(_ dk: Int) -> String { dk == 60 ? "1 saat" : "\(dk) dakika" }

    private static var calar: AVAudioPlayer?
    /// Ayarlar ekranında sesi dinletir
    static func dinlet(_ ad: String) {
        guard ad != "varsayilan" else {
            AudioServicesPlaySystemSound(1007)
            return
        }
        let url: URL?
        if ad == "ozel" {
            url = ozelDosya.map { sesKlasoru().appendingPathComponent($0) }
        } else {
            url = Bundle.main.url(forResource: ad, withExtension: "wav")
        }
        guard let url else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        calar = try? AVAudioPlayer(contentsOf: url)
        calar?.play()
    }

    static func izinIste() async -> Bool {
        let merkez = UNUserNotificationCenter.current()
        let ayar = await merkez.notificationSettings()
        switch ayar.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            return (try? await merkez.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        default:
            return false
        }
    }

    static func planla(servis: VakitServisi, acik: Bool) async {
        let merkez = UNUserNotificationCenter.current()
        merkez.removeAllPendingNotificationRequests()
        guard acik, await izinIste() else { return }

        let simdi = Date()
        var sayac = 0
        for fark in 0..<6 {
            let gun = Gun.ekle(simdi, fark)
            await servis.yukle(gun)
            for (i, saat) in servis.vakitler(gun).enumerated() {
                for once in onceDakikalar + [0] {
                    let an = saat.addingTimeInterval(TimeInterval(-once * 60))
                    guard an > simdi, sayac < 60 else { continue }

                    let icerik = UNMutableNotificationContent()
                    if once == 0 {
                        icerik.title = "\(VAKITLER[i]) vakti girdi"
                        icerik.body = "Vakit: \(Gun.saat(saat)). Kıldıktan sonra tik atmayı unutma."
                    } else {
                        icerik.title = "\(VAKITLER[i]) vaktine \(sureYazi(once)) kaldı"
                        icerik.body = "Vakit: \(Gun.saat(saat))"
                    }
                    let ses = secilenSes
                    switch ses {
                    case "varsayilan":
                        icerik.sound = .default
                    case "ozel":
                        icerik.sound = ozelDosya.map { UNNotificationSound(named: UNNotificationSoundName($0)) } ?? .default
                    default:
                        icerik.sound = UNNotificationSound(named: UNNotificationSoundName("\(ses).wav"))
                    }

                    let bilesen = Gun.cal.dateComponents([.year, .month, .day, .hour, .minute], from: an)
                    let tetik = UNCalendarNotificationTrigger(dateMatching: bilesen, repeats: false)
                    let istek = UNNotificationRequest(
                        identifier: "vakit-\(Gun.anahtar(gun))-\(i)-\(once)",
                        content: icerik, trigger: tetik)
                    merkez.add(istek, withCompletionHandler: nil)
                    sayac += 1
                }
            }
        }
    }
}

/// Uygulama açıkken de bildirimin ekranda görünmesini sağlar.
final class BildirimTemsilcisi: NSObject, UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
