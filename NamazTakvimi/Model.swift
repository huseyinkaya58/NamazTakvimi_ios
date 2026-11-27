import Foundation
import SwiftData

let VAKITLER = ["Sabah", "Öğle", "İkindi", "Akşam", "Yatsı"]

/// Bir günün kaydı: hangi vakitler kılındı ve günün notu.
@Model
final class GunKaydi {
    @Attribute(.unique) var anahtar: String   // "2026-11-26"
    var kilinanMaske: Int                     // her bit bir vakit
    var notMetni: String

    init(anahtar: String) {
        self.anahtar = anahtar
        self.kilinanMaske = 0
        self.notMetni = ""
    }

    func kilindi(_ i: Int) -> Bool { kilinanMaske & (1 << i) != 0 }
    func degistir(_ i: Int) { kilinanMaske ^= (1 << i) }
    var kilinanSayisi: Int { (0..<5).filter { kilindi($0) }.count }
}

/// Tarih yardımcıları (Türkçe, hafta Pazartesi başlar)
enum Gun {
    static let tr = Locale(identifier: "tr_TR")

    static var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.locale = tr
        c.firstWeekday = 2
        c.timeZone = .current
        return c
    }

    static let aylar = ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran",
                        "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"]
    static let gunler = ["Pazar", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi"]
    static let kisaGunler = ["Paz", "Pzt", "Sal", "Çar", "Per", "Cum", "Cmt"]

    static func anahtar(_ d: Date) -> String {
        let c = cal.dateComponents([.year, .month, .day], from: d)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
    static func ekle(_ d: Date, _ n: Int) -> Date {
        cal.date(byAdding: .day, value: n, to: d) ?? d
    }
    /// Uygulamanın ilk açıldığı gün
    static var kurulum: Date {
        (UserDefaults.standard.object(forKey: "kurulum") as? Date) ?? cal.startOfDay(for: .now)
    }
    static func gunNo(_ d: Date) -> Int { cal.component(.day, from: d) }
    static func ayYil(_ d: Date) -> String {
        let c = cal.dateComponents([.year, .month], from: d)
        return "\(aylar[(c.month ?? 1) - 1]) \(c.year ?? 0)"
    }
    static func gunAdi(_ d: Date) -> String { gunler[cal.component(.weekday, from: d) - 1] }
    static func kisaGun(_ d: Date) -> String { kisaGunler[cal.component(.weekday, from: d) - 1] }
    static func saat(_ d: Date) -> String {
        let c = cal.dateComponents([.hour, .minute], from: d)
        return String(format: "%02d:%02d", c.hour ?? 0, c.minute ?? 0)
    }
    static func kalan(_ hedef: Date, _ simdi: Date) -> String {
        let dk = max(0, Int(ceil(hedef.timeIntervalSince(simdi) / 60)))
        return dk >= 60 ? "\(dk / 60) sa \(dk % 60) dk" : "\(dk) dk"
    }
}
