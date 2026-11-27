import SwiftUI
import UIKit

extension Color {
    /// Açık ve koyu mod için ayrı renk
    init(acik: UInt32, koyu: UInt32) {
        self.init(uiColor: UIColor { ozellik in
            let h = ozellik.userInterfaceStyle == .dark ? koyu : acik
            return UIColor(red: CGFloat((h >> 16) & 0xff) / 255,
                           green: CGFloat((h >> 8) & 0xff) / 255,
                           blue: CGFloat(h & 0xff) / 255, alpha: 1)
        })
    }
}

enum Tema {
    static let zemin = Color(acik: 0xF3EAD8, koyu: 0x0C1619)
    static let kagit = Color(acik: 0xFFFDF7, koyu: 0x16242A)
    static let murekkep = Color(acik: 0x2A2118, koyu: 0xF1ECE2)
    static let altin = Color(acik: 0xA8822F, koyu: 0xC9A45A)
    static let turkuaz = Color(acik: 0x1F6B62, koyu: 0x3A9D8F)
    static let turkuazKoyu = Color(acik: 0x134A44, koyu: 0x1F6B62)
    static let ayirac = Color(acik: 0xECE3D1, koyu: 0x25363C)
    static let ayetZemin = Color(acik: 0xFBF3E4, koyu: 0x2A2418)
    static let ayetEtiket = Color(acik: 0x9A6B17, koyu: 0xD9A94A)
    static let bantYazi = Color(acik: 0xF6E3B4, koyu: 0xF6E3B4)
    static let yesil = Color(acik: 0x34C759, koyu: 0x30D158)
    static let vakitYazi = Color(acik: 0x1C150E, koyu: 0xF1ECE2)
    static let turuncu = Color(acik: 0xD97706, koyu: 0xFF9F0A)
    static let kirmizi = Color(acik: 0xE5383B, koyu: 0xD63A3D)
}

/// Sade tasavvufi arka plan: parşömen zemin üzerinde ince altın sekiz köşeli yıldızlar.
struct TasavvufArkaPlan: View {
    var body: some View {
        ZStack {
            Tema.zemin
            Canvas { ctx, boyut in
                let adim: CGFloat = 64
                let r: CGFloat = 14
                let kosegen = r * 1.4142
                var yol = Path()
                var y: CGFloat = 0
                while y < boyut.height + adim {
                    var x: CGFloat = 0
                    while x < boyut.width + adim {
                        let m = CGPoint(x: x + adim / 2, y: y + adim / 2)
                        yol.addRect(CGRect(x: m.x - r, y: m.y - r, width: 2 * r, height: 2 * r))
                        yol.move(to: CGPoint(x: m.x, y: m.y - kosegen))
                        yol.addLine(to: CGPoint(x: m.x + kosegen, y: m.y))
                        yol.addLine(to: CGPoint(x: m.x, y: m.y + kosegen))
                        yol.addLine(to: CGPoint(x: m.x - kosegen, y: m.y))
                        yol.closeSubpath()
                        yol.addEllipse(in: CGRect(x: m.x - 6, y: m.y - 6, width: 12, height: 12))
                        x += adim
                    }
                    y += adim
                }
                ctx.stroke(yol, with: .color(Tema.altin.opacity(0.16)), lineWidth: 1)
            }
            RadialGradient(colors: [Tema.zemin.opacity(0), Tema.zemin.opacity(0.6)],
                           center: .center, startRadius: 140, endRadius: 520)
        }
        .ignoresSafeArea()
    }
}
