import SwiftUI
import SwiftData
import UserNotifications

@main
struct NamazTakvimiApp: App {
    @State private var servis = VakitServisi()
    private let bildirimTemsilcisi = BildirimTemsilcisi()
    @AppStorage("tema") private var tema = "koyu"

    init() {
        UNUserNotificationCenter.current().delegate = bildirimTemsilcisi
        // Kırmızı renklendirme uygulamanın ilk açıldığı günden itibaren başlar
        if UserDefaults.standard.string(forKey: "onceler") == nil {
            let eski = UserDefaults.standard.integer(forKey: "once")
            UserDefaults.standard.set(String([15, 30, 45, 60].contains(eski) ? eski : 15), forKey: "onceler")
        }
        if UserDefaults.standard.object(forKey: "kurulum") == nil {
            UserDefaults.standard.set(Gun.cal.startOfDay(for: .now), forKey: "kurulum")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(servis)
                .environment(\.locale, Locale(identifier: "tr_TR"))
                .preferredColorScheme(tema == "acik" ? .light : .dark)
        }
        .modelContainer(for: GunKaydi.self)
    }
}
