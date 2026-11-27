import SwiftUI
import UniformTypeIdentifiers

// MARK: Hafta şeridi

struct HaftaSeridi: View {
    let secili: Date
    let kayitlar: [GunKaydi]
    let secildi: (Date) -> Void

    private var gunler: [Date] {
        let bas = Gun.cal.dateInterval(of: .weekOfYear, for: secili)?.start ?? secili
        return (0..<7).map { Gun.ekle(bas, $0) }
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(gunler, id: \.self) { g in
                let anahtar = Gun.anahtar(g)
                let sayi = kayitlar.first { $0.anahtar == anahtar }?.kilinanSayisi ?? 0
                let tam = sayi == 5
                let seciliMi = Gun.cal.isDate(g, inSameDayAs: secili)
                let bugun = Gun.cal.isDateInToday(g)
                // geçmiş bir günde bir vakit bile eksikse kırmızı (uygulamanın kurulduğu günden itibaren)
                let kacirildi = sayi < 5 && g < Gun.cal.startOfDay(for: .now) && g >= Gun.kurulum
                let dolu = tam || kacirildi

                Button { secildi(g) } label: {
                    VStack(spacing: 1) {
                        Text(Gun.kisaGun(g))
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(dolu ? Color.white.opacity(0.85) : Color.secondary)
                        Text("\(Gun.gunNo(g))")
                            .font(.headline)
                            .monospacedDigit()
                            .foregroundStyle(dolu ? Color.white : (bugun ? Tema.turkuaz : Tema.murekkep))
                        Circle()
                            .fill(sayi > 0 && !dolu ? Color.secondary.opacity(0.6) : Color.clear)
                            .frame(width: 5, height: 5)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(tam ? Tema.yesil : (kacirildi ? Tema.kirmizi : Tema.kagit), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(seciliMi ? Tema.turkuaz : Color.clear, lineWidth: 2)
                    )
                    .shadow(color: .black.opacity(0.06), radius: 1, y: 1)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: Takvim yaprağı

struct TakvimYapragi: View {
    @Environment(VakitServisi.self) private var servis
    let gun: Date
    let kayit: GunKaydi?
    let tikle: (Int) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text(Gun.ayYil(gun))
                .font(.subheadline.bold())
                .foregroundStyle(Tema.bantYazi)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(LinearGradient(colors: [Tema.turkuaz, Tema.turkuazKoyu], startPoint: .top, endPoint: .bottom))

            HStack(alignment: .center, spacing: 10) {
                Text("\(Gun.gunNo(gun))")
                    .font(.system(size: 44, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                Text(Gun.gunAdi(gun))
                    .font(.title2.weight(.bold))
            }
            .foregroundStyle(Tema.murekkep)
            .padding(.top, 10)
            .padding(.bottom, 4)

            GununSozu(soz: Soz.gunun(gun))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)

            Line()
                .stroke(Tema.ayirac, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                .frame(height: 1)
                .padding(.horizontal, 14)

            VStack(spacing: 0) {
                ForEach(0..<5, id: \.self) { i in
                    VakitSatiri(ad: VAKITLER[i], saat: Gun.saat(servis.vakitler(gun)[i]), kilindi: kayit?.kilindi(i) ?? false) { tikle(i) }
                    if i < 4 { Divider().overlay(Tema.ayirac).padding(.leading, 16) }
                }
            }
            .padding(.vertical, 4)
        }
        .background(Tema.kagit)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 12, y: 6)
    }
}

private struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}

struct GununSozu: View {
    let soz: Soz

    var body: some View {
        VStack(spacing: 3) {
            Text(soz.ayet ? "Günün Ayeti" : "Günün Hadisi")
                .font(.caption.bold())
                .foregroundStyle(Tema.ayetEtiket)
            Text(soz.metin)
                .font(.custom("Georgia", size: 15))
                .multilineTextAlignment(.center)
                .foregroundStyle(Tema.murekkep)
                .fixedSize(horizontal: false, vertical: true)
            Text(soz.kaynak)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(Tema.ayetZemin, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct VakitSatiri: View {
    let ad: String
    let saat: String
    let kilindi: Bool
    let tikle: () -> Void
    @Environment(\.colorScheme) private var renkModu

    var body: some View {
        Button(action: tikle) {
            HStack {
                Text(ad)
                    .font(.body.weight(.semibold))
                    // açık modda vakit isimleri hep koyu, koyu modda kılınan vakit yeşil
                    .foregroundStyle(renkModu == .light ? Tema.vakitYazi : (kilindi ? Tema.yesil : Tema.murekkep))
                Spacer()
                // saatler kutunun hemen solunda, alt alta hizalı
                Text(saat)
                    .font(.system(size: 18, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Tema.altin)
                    .frame(minWidth: 54, alignment: .trailing)
                    .padding(.trailing, 10)
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(kilindi ? Tema.yesil : Color.clear)
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(kilindi ? Tema.yesil : Color.secondary, lineWidth: 2)
                    if kilindi {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(width: 28, height: 28)
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.success, trigger: kilindi) { _, yeni in yeni }
        .accessibilityAddTraits(kilindi ? .isSelected : [])
    }
}

// MARK: Sıradaki vakit kartı

struct SiradakiVakitKarti: View {
    @Environment(VakitServisi.self) private var servis

    var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { baglam in
            let s = servis.siradaki(simdi: baglam.date)
            HStack(spacing: 14) {
                Image(systemName: s.indeks == 0 || s.indeks >= 3 ? "moon.stars" : "sun.max")
                    .font(.title3)
                    .foregroundStyle(Tema.altin)
                    .frame(width: 42, height: 42)
                    .background(Tema.ayetZemin, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(s.yarin ? "Sıradaki vakit (yarın)" : "Sıradaki vakit")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(VAKITLER[s.indeks])
                        .font(.title3.bold())
                        .foregroundStyle(Tema.murekkep)
                }
                Spacer()
                Text("\(Gun.kalan(s.saat, baglam.date)) kaldı")
                    .font(.system(size: 23, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Tema.altin)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Tema.kagit.opacity(0.94), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Tema.altin.opacity(0.35), lineWidth: 1)
            )
        }
    }
}

// MARK: Tarih seçici (yıl, ay, gün) — günler yeşil/kırmızı kutulu

struct TarihSecici: View {
    let kayitlar: [GunKaydi]
    let secildi: (Date) -> Void
    @Environment(\.dismiss) private var kapat
    @State private var yil: Int
    @State private var ay: Int
    @State private var gun: Int

    private let aylarKisa = ["Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"]
    private let ucSutun = Array(repeating: GridItem(.flexible(), spacing: 6), count: 4)
    private let yediSutun = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    init(secili: Date, kayitlar: [GunKaydi], secildi: @escaping (Date) -> Void) {
        let c = Gun.cal.dateComponents([.year, .month, .day], from: secili)
        _yil = State(initialValue: c.year ?? 2026)
        _ay = State(initialValue: c.month ?? 1)
        _gun = State(initialValue: c.day ?? 1)
        self.kayitlar = kayitlar
        self.secildi = secildi
    }

    private func tarih(_ g: Int) -> Date {
        Gun.cal.date(from: DateComponents(year: yil, month: ay, day: g)) ?? .now
    }
    private var gunSayisi: Int { Gun.cal.range(of: .day, in: .month, for: tarih(1))?.count ?? 30 }
    /// Pazartesi = 0
    private var bosluk: Int { (Gun.cal.component(.weekday, from: tarih(1)) + 5) % 7 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    etiket("Yıl")
                    HStack {
                        Button { yil -= 1 } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }
                        Spacer()
                        Text(verbatim: String(yil)).font(.title2.bold()).foregroundStyle(Tema.murekkep)
                        Spacer()
                        Button { yil += 1 } label: { Image(systemName: "chevron.right").frame(width: 44, height: 44) }
                    }
                    .tint(Tema.turkuaz)
                    .padding(.horizontal, 6)
                    .background(Tema.kagit, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    etiket("Ay")
                    LazyVGrid(columns: ucSutun, spacing: 6) {
                        ForEach(1...12, id: \.self) { m in
                            Button { ay = m } label: {
                                Text(aylarKisa[m - 1])
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(m == ay ? Color.white : Tema.murekkep)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 38)
                                    .background(m == ay ? Tema.turkuaz : Tema.zemin, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(8)
                    .background(Tema.kagit, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    etiket("Gün")
                    VStack(spacing: 6) {
                        LazyVGrid(columns: yediSutun, spacing: 4) {
                            ForEach(Gun.kisaGunler.indices, id: \.self) { i in
                                // kisaGunler Pazar ile başlar; Pazartesi'den başlat
                                Text(Gun.kisaGunler[(i + 1) % 7])
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                            ForEach(0..<bosluk, id: \.self) { _ in Color.clear.frame(height: 38) }
                            ForEach(1...gunSayisi, id: \.self) { g in gunHucresi(g) }
                        }
                        HStack(spacing: 16) {
                            aciklama(Tema.yesil, "Beş vakit tamam")
                            aciklama(Tema.kirmizi, "Eksik vakit")
                        }
                        .padding(.top, 4)
                    }
                    .padding(8)
                    .background(Tema.kagit, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            .background(Tema.zemin)
            .navigationTitle("Tarih Seç")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Vazgeç") { kapat() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Git") { secildi(tarih(min(gun, gunSayisi))); kapat() }.fontWeight(.semibold)
                }
            }
        }
    }

    private func etiket(_ s: String) -> some View {
        Text(s).font(.footnote.weight(.semibold)).foregroundStyle(.secondary).padding(.leading, 4).padding(.top, 6)
    }

    private func aciklama(_ renk: Color, _ yazi: String) -> some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 3).fill(renk).frame(width: 12, height: 12)
            Text(yazi).font(.caption).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private func gunHucresi(_ g: Int) -> some View {
        let d = tarih(g)
        let anahtar = Gun.anahtar(d)
        let sayi = kayitlar.first { $0.anahtar == anahtar }?.kilinanSayisi ?? 0
        let tam = sayi == 5
        let eksik = !tam && d < Gun.cal.startOfDay(for: .now) && d >= Gun.kurulum
        let seciliMi = g == gun
        let bugun = Gun.cal.isDateInToday(d)
        Button { gun = g; secildi(d); kapat() } label: {
            Text("\(g)")
                .font(.body.weight(tam || eksik || seciliMi || bugun ? .bold : .regular))
                .monospacedDigit()
                .foregroundStyle(tam || eksik ? Color.white : (bugun ? Tema.turkuaz : Tema.murekkep))
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(tam ? Tema.yesil : (eksik ? Tema.kirmizi : Color.clear))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(seciliMi ? Tema.turkuaz : Color.clear, lineWidth: 2.5)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: Şehir seçici

struct SehirSecici: View {
    @Environment(VakitServisi.self) private var servis
    @Environment(\.dismiss) private var kapat
    @AppStorage("bildirim") private var bildirimAcik = true
    @AppStorage("tema") private var tema = "koyu"
    @AppStorage("ses") private var ses = "tini"
    @AppStorage("ozelSesAd") private var ozelSesAd = ""
    @State private var dosyaSec = false
    @State private var sesHatasi = false
    @AppStorage("onceler") private var onceler = "15"
    /// true: Ayarlar (bildirim + renk modu), false: şehir seçimi
    var bildirimGoster = true
    /// true: Ayarlar içinden açıldı (kendi NavigationStack'i olmaz)
    var gomulu = false

    private var seciliSureler: [Int] {
        onceler.split(separator: ",").compactMap { Int($0) }.sorted()
    }
    private func sureDegistir(_ dk: Int) {
        var l = Set(seciliSureler)
        if l.contains(dk) { l.remove(dk) } else { l.insert(dk) }
        onceler = l.sorted().map(String.init).joined(separator: ",")
    }

    var body: some View {
        if gomulu {
            icerik
        } else {
            NavigationStack {
                icerik
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) { Button("Tamam") { kapat() } }
                    }
            }
        }
    }

    private var icerik: some View {
            List {
                if bildirimGoster {
                    Section {
                        NavigationLink {
                            SehirSecici(bildirimGoster: false, gomulu: true)
                        } label: {
                            HStack {
                                Label("Vakitler için konum", systemImage: "location.fill")
                                Spacer()
                                Text(servis.konumAdi).foregroundStyle(.secondary)
                            }
                        }
                    } header: {
                        Text("Konum")
                    } footer: {
                        Text("Konum otomatik bulunur. Gerekirse buradan şehir seçebilirsin.")
                    }
                    Section {
                        Toggle(isOn: $bildirimAcik) {
                            Label("Bildirimler", systemImage: "bell.badge")
                        }
                        .tint(Tema.turkuaz)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Ne kadar önce hatırlatılsın? (birden fazla seçebilirsin)")
                                .font(.footnote).foregroundStyle(.secondary)
                            HStack(spacing: 8) {
                                ForEach(Bildirimler.sureler, id: \.self) { dk in
                                    let secili = seciliSureler.contains(dk)
                                    Button { sureDegistir(dk) } label: {
                                        Text(dk == 60 ? "1 saat" : "\(dk) dk")
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(secili ? Color.white : Tema.murekkep)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 36)
                                            .background(secili ? Tema.turkuaz : Tema.zemin,
                                                        in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityAddTraits(secili ? .isSelected : [])
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    } header: {
                        Text("Bildirim")
                    } footer: {
                        Text(seciliSureler.isEmpty
                             ? "Sadece vakit girdiğinde bildirim gelir."
                             : "Her namaz vaktinden \(Bildirimler.sureListesi(seciliSureler)) önce ve vakit girdiğinde bildirim gelir.")
                    }
                    Section {
                        ForEach(Bildirimler.sesler, id: \.0) { s in
                            HStack(spacing: 12) {
                                Image(systemName: ses == s.0 ? "largecircle.fill.circle" : "circle")
                                    .foregroundStyle(ses == s.0 ? Tema.turkuaz : Color.secondary)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(s.1).foregroundStyle(Tema.murekkep)
                                    Text(s.2).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button { Bildirimler.dinlet(s.0) } label: {
                                    Image(systemName: "play.circle.fill").font(.title2).foregroundStyle(Tema.turkuaz)
                                }
                                .buttonStyle(.borderless)
                                .accessibilityLabel("\(s.1) dinle")
                            }
                            .contentShape(Rectangle())
                            .onTapGesture { ses = s.0; Bildirimler.dinlet(s.0) }
                        }
                        // Telefondan ses seç: dosya telefonda kalır
                        HStack(spacing: 12) {
                            Image(systemName: ses == "ozel" ? "largecircle.fill.circle" : "circle")
                                .foregroundStyle(ses == "ozel" ? Tema.turkuaz : Color.secondary)
                            VStack(alignment: .leading, spacing: 1) {
                                Text("Telefondan ses seç").foregroundStyle(Tema.murekkep)
                                Text(ozelSesAd.isEmpty ? "Telefonundaki bir ses dosyasını seç" : ozelSesAd)
                                    .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                            Spacer()
                            if !ozelSesAd.isEmpty {
                                Button { Bildirimler.dinlet("ozel") } label: {
                                    Image(systemName: "play.circle.fill").font(.title2).foregroundStyle(Tema.turkuaz)
                                }
                                .buttonStyle(.borderless)
                                .accessibilityLabel("Seçilen sesi dinle")
                            }
                            Button { dosyaSec = true } label: {
                                Image(systemName: "folder").font(.title3).foregroundStyle(Tema.turkuaz)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel("Dosya seç")
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if ozelSesAd.isEmpty || Bildirimler.ozelDosya == nil { dosyaSec = true }
                            else { ses = "ozel"; Bildirimler.dinlet("ozel") }
                        }
                    } header: {
                        Text("Bildirim sesi")
                    } footer: {
                        Text("Seçtiğin ses dosyası sadece telefonunda kalır. 30 saniyeden uzunsa ilk 29 saniyesi çalar.")
                    }
                    Section("Renk modu") {
                        Picker("Renk modu", selection: $tema) {
                            Label("Koyu", systemImage: "moon.stars").tag("koyu")
                            Label("Açık", systemImage: "sun.max").tag("acik")
                        }
                        .pickerStyle(.segmented)
                        .listRowBackground(Color.clear)
                    }
                } else {
                    Section {
                        Button { servis.sehirSec(nil); kapat() } label: {
                            HStack {
                                Label("Konumumu kullan", systemImage: "location.fill")
                                Spacer()
                                if servis.sehirAdi == nil { Image(systemName: "checkmark").foregroundStyle(Tema.turkuaz) }
                            }
                        }
                    } footer: {
                        Text("Vakitler internet varsa Diyanet yöntemiyle indirilir, yoksa telefonda hesaplanır.")
                    }
                    Section("Şehirler") {
                        ForEach(VakitServisi.sehirler) { s in
                            Button { servis.sehirSec(s.ad); kapat() } label: {
                                HStack {
                                    Text(s.ad).foregroundStyle(Tema.murekkep)
                                    Spacer()
                                    if servis.sehirAdi == s.ad { Image(systemName: "checkmark").foregroundStyle(Tema.turkuaz) }
                                }
                            }
                        }
                    }
                }
            }
            .fileImporter(isPresented: $dosyaSec, allowedContentTypes: [.audio]) { sonuc in
                guard case .success(let url) = sonuc else { return }
                do {
                    try Bildirimler.ozelSesKaydet(url)
                    ses = "ozel"
                    Bildirimler.dinlet("ozel")
                } catch {
                    sesHatasi = true
                }
            }
            .alert("Bu ses dosyası kullanılamadı", isPresented: $sesHatasi) {
                Button("Tamam", role: .cancel) {}
            } message: {
                Text("Başka bir ses dosyası dene (mp3, m4a, wav).")
            }
            .navigationTitle(bildirimGoster ? "Ayarlar" : "Şehir Seç")
            .navigationBarTitleDisplayMode(.inline)
    }
}
