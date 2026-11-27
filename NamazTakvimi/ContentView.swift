import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Environment(VakitServisi.self) private var servis
    @Query private var kayitlar: [GunKaydi]

    @State private var gun = Gun.cal.startOfDay(for: .now)
    @State private var yon = 1
    @State private var tarihSec = false
    @State private var sehirSec = false
    @State private var ayarlarTam = true
    @State private var yenile = 0
    @AppStorage("bildirim") private var bildirimAcik = true
    @AppStorage("ses") private var bildirimSesi = "tini"
    @AppStorage("ozelSesDosya") private var ozelSesDosya = ""
    @AppStorage("onceler") private var onceler = "15"
    @Environment(\.scenePhase) private var sahne

    private var k: String { Gun.anahtar(gun) }
    private var kayit: GunKaydi? { kayitlar.first { $0.anahtar == k } }
    private var bugunMu: Bool { Gun.cal.isDateInToday(gun) }

    var body: some View {
        ZStack {
            TasavvufArkaPlan()

            VStack(spacing: 0) {
                ustBar
                HaftaSeridi(secili: gun, kayitlar: kayitlar) { git($0) }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)

                ScrollView {
                    VStack(spacing: 14) {
                        TakvimYapragi(gun: gun, kayit: kayit) { tikle($0) }
                            .id(k)
                            .transition(.asymmetric(
                                insertion: .move(edge: yon > 0 ? .trailing : .leading).combined(with: .opacity),
                                removal: .move(edge: yon > 0 ? .leading : .trailing).combined(with: .opacity)))
                        SiradakiVakitKarti()
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                }
                .scrollIndicators(.hidden)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 30).onEnded { d in
                        guard abs(d.translation.width) > abs(d.translation.height) else { return }
                        if d.translation.width < -60 { git(Gun.ekle(gun, 1)) }
                        if d.translation.width > 60 { git(Gun.ekle(gun, -1)) }
                    }
                )

                altKisim
            }
        }
        .sheet(isPresented: $tarihSec) {
            TarihSecici(secili: gun, kayitlar: kayitlar) { git($0) }
                .presentationDetents([.large])
        }
        .sheet(isPresented: $sehirSec) {
            SehirSecici(bildirimGoster: ayarlarTam)
        }
        .task { await servis.baslat() }
        .task(id: k + "|" + servis.konumAdi) { await servis.yukle(gun) }
        .task(id: "\(servis.konumAdi)|\(bildirimAcik)|\(bildirimSesi)|\(ozelSesDosya)|\(onceler)|\(yenile)") {
            await Bildirimler.planla(servis: servis, acik: bildirimAcik)
        }
        .onChange(of: sahne) { _, yeni in
            if yeni == .active { yenile += 1 }
        }
    }

    // MARK: Üst bar

    private var ustBar: some View {
        HStack {
            Button { git(Gun.ekle(gun, -1)) } label: {
                Image(systemName: "chevron.left").font(.title3.weight(.semibold)).frame(width: 44, height: 44)
            }
            Button { ayarlarTam = true; sehirSec = true } label: {
                Image(systemName: "gearshape").font(.title3).frame(width: 44, height: 44)
            }
            .accessibilityLabel("Ayarlar")
            Spacer()
            if bugunMu {
                Text("Bugün").font(.headline)
            } else {
                Button("Bugün") { git(.now) }.font(.body)
            }
            Spacer()
            Button { tarihSec = true } label: {
                Image(systemName: "calendar").font(.title3).frame(width: 44, height: 44)
            }
            Button { git(Gun.ekle(gun, 1)) } label: {
                Image(systemName: "chevron.right").font(.title3.weight(.semibold)).frame(width: 44, height: 44)
            }
        }
        .padding(.horizontal, 6)
        .tint(Tema.turkuaz)
        .foregroundStyle(Tema.murekkep)
    }

    // MARK: Alt kısım: ilerleme + şehir

    private var altKisim: some View {
        let sayi = kayit?.kilinanSayisi ?? 0
        return VStack(spacing: 8) {
            HStack {
                Text(sayi == 5 ? "Maşallah, beş vakit tamam!" : sayi > 0 ? "Kılınan namazlar" : "Henüz işaretlenmedi")
                Spacer()
                Text("\(sayi)/5").monospacedDigit()
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 4)

            ProgressView(value: Double(sayi), total: 5)
                .tint(Tema.yesil)
                .animation(.snappy, value: sayi)

            // imza
            VStack(spacing: 1) {
                Text("✦  © \(String(Gun.cal.component(.year, from: .now))) Hüseyin Kaya  ✦")
                    .font(.custom("Montserrat-SemiBold", size: 13))
                    .foregroundStyle(Tema.altin)
                Text("Tüm hakları saklıdır")
                    .font(.system(size: 10))
                    .tracking(0.6)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 8)
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    // MARK: İşlemler

    private func git(_ yeni: Date) {
        let hedef = Gun.cal.startOfDay(for: yeni)
        guard hedef != gun else { return }
        yon = hedef > gun ? 1 : -1
        withAnimation(.snappy(duration: 0.3)) { gun = hedef }
    }

    private func kayitGetir() -> GunKaydi {
        if let kayit { return kayit }
        let yeni = GunKaydi(anahtar: k)
        context.insert(yeni)
        return yeni
    }

    private func tikle(_ i: Int) {
        let r = kayitGetir()
        withAnimation(.snappy) { r.degistir(i) }
    }
}

#Preview {
    ContentView()
        .environment(VakitServisi())
        .environment(\.locale, Locale(identifier: "tr_TR"))
        .modelContainer(for: GunKaydi.self, inMemory: true)
}
