import Foundation
import CoreLocation
import Observation

struct Sehir: Identifiable, Hashable {
    let ad: String
    let enlem: Double
    let boylam: Double
    var id: String { ad }
}

/// Namaz vakitlerini sağlar:
/// 1) İnternet varsa Diyanet yöntemiyle (Aladhan, method=13) çeker ve telefona kaydeder.
/// 2) İnternet yoksa telefonda hesaplar.
/// Konum: telefonun konumu ya da listeden seçilen şehir.
@Observable
@MainActor
final class VakitServisi {
    static let sehirler: [Sehir] = [
        Sehir(ad: "Adana", enlem: 37.00, boylam: 35.32), Sehir(ad: "Ankara", enlem: 39.93, boylam: 32.86),
        Sehir(ad: "Antalya", enlem: 36.90, boylam: 30.70), Sehir(ad: "Aydın", enlem: 37.85, boylam: 27.84),
        Sehir(ad: "Balıkesir", enlem: 39.65, boylam: 27.88), Sehir(ad: "Bolu", enlem: 40.73, boylam: 31.61),
        Sehir(ad: "Bursa", enlem: 40.19, boylam: 29.06), Sehir(ad: "Çanakkale", enlem: 40.15, boylam: 26.41),
        Sehir(ad: "Denizli", enlem: 37.78, boylam: 29.09), Sehir(ad: "Diyarbakır", enlem: 37.91, boylam: 40.24),
        Sehir(ad: "Edirne", enlem: 41.68, boylam: 26.56), Sehir(ad: "Elazığ", enlem: 38.67, boylam: 39.22),
        Sehir(ad: "Erzurum", enlem: 39.90, boylam: 41.27), Sehir(ad: "Eskişehir", enlem: 39.78, boylam: 30.52),
        Sehir(ad: "Gaziantep", enlem: 37.07, boylam: 37.38), Sehir(ad: "Hatay", enlem: 36.20, boylam: 36.16),
        Sehir(ad: "İstanbul", enlem: 41.01, boylam: 28.98), Sehir(ad: "İzmir", enlem: 38.42, boylam: 27.14),
        Sehir(ad: "Kahramanmaraş", enlem: 37.58, boylam: 36.94), Sehir(ad: "Kayseri", enlem: 38.73, boylam: 35.48),
        Sehir(ad: "Kocaeli", enlem: 40.77, boylam: 29.94), Sehir(ad: "Konya", enlem: 37.87, boylam: 32.48),
        Sehir(ad: "Malatya", enlem: 38.35, boylam: 38.31), Sehir(ad: "Manisa", enlem: 38.61, boylam: 27.43),
        Sehir(ad: "Mardin", enlem: 37.31, boylam: 40.74), Sehir(ad: "Mersin", enlem: 36.81, boylam: 34.64),
        Sehir(ad: "Muğla", enlem: 37.21, boylam: 28.36), Sehir(ad: "Rize", enlem: 41.02, boylam: 40.52),
        Sehir(ad: "Sakarya", enlem: 40.78, boylam: 30.40), Sehir(ad: "Samsun", enlem: 41.29, boylam: 36.33),
        Sehir(ad: "Sivas", enlem: 39.75, boylam: 37.02), Sehir(ad: "Şanlıurfa", enlem: 37.16, boylam: 38.79),
        Sehir(ad: "Tekirdağ", enlem: 40.98, boylam: 27.51), Sehir(ad: "Trabzon", enlem: 41.00, boylam: 39.72),
        Sehir(ad: "Van", enlem: 38.49, boylam: 43.38), Sehir(ad: "Zonguldak", enlem: 41.45, boylam: 31.79),
    ]

    /// nil = telefonun konumunu kullan
    private(set) var sehirAdi: String?
    private(set) var konum: CLLocationCoordinate2D?
    private var indirilen: [String: [Date]] = [:]

    @ObservationIgnored private let konumYoneticisi = CLLocationManager()
    @ObservationIgnored private var yukleniyor: Set<String> = []

    init() {
        sehirAdi = UserDefaults.standard.string(forKey: "sehir")
    }

    var konumAdi: String {
        if let sehirAdi { return sehirAdi }
        return konum == nil ? "İstanbul" : "Konumum"
    }

    private var koordinat: (Double, Double) {
        if let ad = sehirAdi, let s = Self.sehirler.first(where: { $0.ad == ad }) { return (s.enlem, s.boylam) }
        if let k = konum { return (k.latitude, k.longitude) }
        return (41.01, 28.98)
    }

    private func anahtar(_ gun: Date) -> String {
        let (a, b) = koordinat
        return Gun.anahtar(gun) + "|" + String(format: "%.2f,%.2f", a, b)
    }

    // MARK: Vakitler

    /// [Sabah, Öğle, İkindi, Akşam, Yatsı]
    func vakitler(_ gun: Date) -> [Date] {
        if let v = indirilen[anahtar(gun)] { return v }
        let (a, b) = koordinat
        return VakitHesap.hesapla(tarih: gun, enlem: a, boylam: b)
    }

    func kaynak(_ gun: Date) -> String {
        indirilen[anahtar(gun)] == nil ? "telefonda hesaplandı" : "Diyanet"
    }

    func siradaki(simdi: Date) -> (indeks: Int, saat: Date, yarin: Bool) {
        let bugun = vakitler(simdi)
        if let i = bugun.firstIndex(where: { $0 > simdi }) { return (i, bugun[i], false) }
        return (0, vakitler(Gun.ekle(simdi, 1))[0], true)
    }

    // MARK: Yükleme

    /// Uygulama açılınca: konumu al, bugünün ve yarının vakitlerini indir.
    func baslat() async {
        let bugun = Date()
        await yukle(bugun)
        await yukle(Gun.ekle(bugun, 1))
        if sehirAdi == nil {
            await konumAl()
            await yukle(bugun)
            await yukle(Gun.ekle(bugun, 1))
        }
    }

    func sehirSec(_ ad: String?) {
        sehirAdi = ad
        if let ad { UserDefaults.standard.set(ad, forKey: "sehir") }
        else { UserDefaults.standard.removeObject(forKey: "sehir") }
        Task { await baslat() }
    }

    private func konumAl() async {
        let durum = konumYoneticisi.authorizationStatus
        if durum == .denied || durum == .restricted { return }
        if durum == .notDetermined { konumYoneticisi.requestWhenInUseAuthorization() }

        let gorev = Task { () -> CLLocationCoordinate2D? in
            for try await guncelleme in CLLocationUpdate.liveUpdates() {
                if let l = guncelleme.location { return l.coordinate }
            }
            return nil
        }
        let zamanAsimi = Task {
            try? await Task.sleep(for: .seconds(25))
            gorev.cancel()
        }
        if let k = try? await gorev.value { konum = k }
        zamanAsimi.cancel()
    }

    func yukle(_ gun: Date) async {
        let k = anahtar(gun)
        if indirilen[k] != nil || yukleniyor.contains(k) { return }

        if let kayitli = UserDefaults.standard.array(forKey: "vakit|" + k) as? [Double], kayitli.count == 5 {
            indirilen[k] = kayitli.map { Date(timeIntervalSince1970: $0) }
            return
        }

        yukleniyor.insert(k)
        defer { yukleniyor.remove(k) }

        let (a, b) = koordinat
        let c = Gun.cal.dateComponents([.year, .month, .day], from: gun)
        let tarih = String(format: "%02d-%02d-%04d", c.day ?? 1, c.month ?? 1, c.year ?? 2000)
        guard let url = URL(string: "https://api.aladhan.com/v1/timings/\(tarih)?latitude=\(a)&longitude=\(b)&method=13") else { return }

        do {
            let (veri, _) = try await URLSession.shared.data(from: url)
            let t = try JSONDecoder().decode(AladhanCevap.self, from: veri).data.timings
            let gunBasi = Gun.cal.startOfDay(for: gun)
            var sonuc: [Date] = []
            for metin in [t.Fajr, t.Dhuhr, t.Asr, t.Maghrib, t.Isha] {
                let p = metin.prefix(5).split(separator: ":")
                guard p.count == 2, let s = Int(p[0]), let d = Int(p[1]) else { return }
                sonuc.append(gunBasi.addingTimeInterval(TimeInterval(s * 3600 + d * 60)))
            }
            indirilen[k] = sonuc
            UserDefaults.standard.set(sonuc.map { $0.timeIntervalSince1970 }, forKey: "vakit|" + k)
        } catch {
            // İnternet yok: telefondaki hesap kullanılır
        }
    }
}

private struct AladhanCevap: Decodable {
    struct Veri: Decodable { let timings: Vakitler }
    struct Vakitler: Decodable {
        let Fajr: String
        let Dhuhr: String
        let Asr: String
        let Maghrib: String
        let Isha: String
    }
    let data: Veri
}
