import Foundation

/// İnternet yokken telefonda namaz vakti hesabı.
/// Diyanet yöntemi: imsak 18°, yatsı 17°, ikindi gölge katsayısı 1,
/// temkin: öğle +5, ikindi +4, akşam +7 dakika.
enum VakitHesap {
    private static func rad(_ d: Double) -> Double { d * .pi / 180 }
    private static func deg(_ r: Double) -> Double { r * 180 / .pi }
    private static func dsin(_ d: Double) -> Double { sin(rad(d)) }
    private static func dcos(_ d: Double) -> Double { cos(rad(d)) }
    private static func dtan(_ d: Double) -> Double { tan(rad(d)) }
    private static func dasin(_ x: Double) -> Double { deg(asin(x)) }
    private static func dacos(_ x: Double) -> Double { deg(acos(max(-1, min(1, x)))) }
    private static func datan2(_ y: Double, _ x: Double) -> Double { deg(atan2(y, x)) }
    private static func dacot(_ x: Double) -> Double { deg(atan(1 / x)) }
    private static func duzelt(_ a: Double, _ b: Double) -> Double {
        let r = a - b * floor(a / b)
        return r < 0 ? r + b : r
    }

    private static func julian(_ yy: Int, _ mm: Int, _ d: Int) -> Double {
        var y = yy, m = mm
        if m <= 2 { y -= 1; m += 12 }
        let a = floor(Double(y) / 100)
        let b = 2 - a + floor(a / 4)
        return floor(365.25 * Double(y + 4716)) + floor(30.6001 * Double(m + 1)) + Double(d) + b - 1524.5
    }

    private static func gunes(_ jd: Double) -> (egim: Double, denklem: Double) {
        let d = jd - 2451545
        let g = duzelt(357.529 + 0.98560028 * d, 360)
        let q = duzelt(280.459 + 0.98564736 * d, 360)
        let l = duzelt(q + 1.915 * dsin(g) + 0.020 * dsin(2 * g), 360)
        let e = 23.439 - 0.00000036 * d
        let ra = duzelt(datan2(dcos(e) * dsin(l), dcos(l)) / 15, 24)
        return (dasin(dsin(e) * dsin(l)), q / 15 - ra)
    }

    /// [Sabah, Öğle, İkindi, Akşam, Yatsı]
    static func hesapla(tarih: Date, enlem lat: Double, boylam lng: Double) -> [Date] {
        let cal = Gun.cal
        let c = cal.dateComponents([.year, .month, .day], from: tarih)
        let jd = julian(c.year ?? 2000, c.month ?? 1, c.day ?? 1) - lng / (15 * 24)
        let gunBasi = cal.startOfDay(for: tarih)
        let tz = Double(cal.timeZone.secondsFromGMT(for: gunBasi.addingTimeInterval(12 * 3600))) / 3600

        func ogle(_ t: Double) -> Double { duzelt(12 - gunes(jd + t).denklem, 24) }
        func aci(_ a: Double, _ t: Double, _ once: Bool) -> Double {
            let s = gunes(jd + t)
            let fark = dacos((-dsin(a) - dsin(s.egim) * dsin(lat)) / (dcos(s.egim) * dcos(lat))) / 15
            return ogle(t) + (once ? -fark : fark)
        }
        func ikindi(_ t: Double) -> Double {
            let s = gunes(jd + t)
            return aci(-dacot(1 + dtan(abs(lat - s.egim))), t, false)
        }

        let saatler = [aci(18, 5.0 / 24, true), ogle(12.0 / 24), ikindi(13.0 / 24),
                       aci(0.833, 18.0 / 24, false), aci(17, 18.0 / 24, false)]
        let temkin: [Double] = [0, 5, 4, 7, 0]
        return saatler.enumerated().map { i, h in
            let dakika = ((h + tz - lng / 15) * 60 + temkin[i]).rounded()
            return gunBasi.addingTimeInterval(dakika * 60)
        }
    }
}
