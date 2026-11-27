import Foundation

/// Günün ayeti / hadisi. Metinler kısa, sade meallerdir.
struct Soz {
    let ayet: Bool
    let metin: String
    let kaynak: String

    static func gunun(_ d: Date) -> Soz {
        let cal = Gun.cal
        let referans = cal.date(from: DateComponents(year: 2000, month: 1, day: 1)) ?? .distantPast
        let n = cal.dateComponents([.day], from: referans, to: cal.startOfDay(for: d)).day ?? 0
        let c = liste.count
        return liste[((n % c) + c) % c]
    }

    static let liste: [Soz] = [
        Soz(ayet: true, metin: "Şüphesiz zorlukla beraber bir kolaylık vardır.", kaynak: "İnşirah Suresi, 6"),
        Soz(ayet: false, metin: "Ameller ancak niyetlere göredir.", kaynak: "Buhârî, Bed'ü'l-vahy 1"),
        Soz(ayet: true, metin: "Kalpler ancak Allah'ı anmakla huzur bulur.", kaynak: "Ra'd Suresi, 28"),
        Soz(ayet: false, metin: "Kapınızın önünde bir nehir olsa ve her gün beş kez yıkansanız üzerinizde kir kalır mı? Beş vakit namaz da böyledir; Allah onlarla hataları siler.", kaynak: "Buhârî, Mevâkît 6"),
        Soz(ayet: true, metin: "Allah hiç kimseye gücünün yetmeyeceği bir yük yüklemez.", kaynak: "Bakara Suresi, 286"),
        Soz(ayet: false, metin: "Kolaylaştırın, zorlaştırmayın; müjdeleyin, nefret ettirmeyin.", kaynak: "Buhârî, İlim 11"),
        Soz(ayet: true, metin: "Siz beni anın, ben de sizi anayım. Bana şükredin, nankörlük etmeyin.", kaynak: "Bakara Suresi, 152"),
        Soz(ayet: false, metin: "Allah katında amellerin en sevimlisi, az da olsa devamlı olanıdır.", kaynak: "Buhârî, Rikak 18"),
        Soz(ayet: true, metin: "Ey iman edenler! Sabır ve namazla yardım dileyin. Şüphesiz Allah sabredenlerle beraberdir.", kaynak: "Bakara Suresi, 153"),
        Soz(ayet: false, metin: "Sizden biriniz kendisi için istediğini kardeşi için de istemedikçe gerçek anlamda iman etmiş olmaz.", kaynak: "Buhârî, Îmân 7"),
        Soz(ayet: true, metin: "Namaz, müminlere belirli vakitlerde farz kılınmıştır.", kaynak: "Nisâ Suresi, 103"),
        Soz(ayet: false, metin: "Müslüman, elinden ve dilinden Müslümanların emin olduğu kimsedir.", kaynak: "Buhârî, Îmân 4"),
        Soz(ayet: true, metin: "Rabbiniz şöyle buyurdu: Bana dua edin, size karşılık vereyim.", kaynak: "Mü'min Suresi, 60"),
        Soz(ayet: false, metin: "Temizlik imanın yarısıdır.", kaynak: "Müslim, Tahâret 1"),
        Soz(ayet: true, metin: "Namazlara ve orta namaza devam edin.", kaynak: "Bakara Suresi, 238"),
        Soz(ayet: false, metin: "Kardeşinin yüzüne gülümsemen senin için bir sadakadır.", kaynak: "Tirmizî, Birr 36"),
        Soz(ayet: true, metin: "Şüphesiz namaz, hayasızlıktan ve kötülükten alıkoyar.", kaynak: "Ankebût Suresi, 45"),
        Soz(ayet: false, metin: "Allah'a ve ahiret gününe iman eden, ya hayır söylesin ya da sussun.", kaynak: "Buhârî, Edeb 31"),
        Soz(ayet: true, metin: "Kullarım sana beni sorduklarında bilsinler ki ben onlara çok yakınım.", kaynak: "Bakara Suresi, 186"),
        Soz(ayet: false, metin: "Güçlü kimse güreşte rakibini yenen değil, öfkelendiğinde kendine hâkim olandır.", kaynak: "Buhârî, Edeb 76"),
        Soz(ayet: true, metin: "Allah'ın rahmetinden ümidinizi kesmeyin. Şüphesiz Allah bütün günahları bağışlar.", kaynak: "Zümer Suresi, 53"),
        Soz(ayet: false, metin: "Allah sizin dış görünüşünüze ve mallarınıza bakmaz; kalplerinize ve amellerinize bakar.", kaynak: "Müslim, Birr 34"),
        Soz(ayet: true, metin: "Kim Allah'a tevekkül ederse, Allah ona yeter.", kaynak: "Talâk Suresi, 3"),
        Soz(ayet: false, metin: "İnsanların çoğunun kıymetini bilmediği iki nimet vardır: sağlık ve boş vakit.", kaynak: "Buhârî, Rikak 1"),
        Soz(ayet: true, metin: "Şükrederseniz, elbette size nimetimi artırırım.", kaynak: "İbrâhim Suresi, 7"),
        Soz(ayet: false, metin: "Kulun Rabbine en yakın olduğu an secde hâlidir; öyleyse secdede duayı çoğaltın.", kaynak: "Müslim, Salât 215"),
        Soz(ayet: true, metin: "Kim zerre ağırlığınca bir iyilik yaparsa onun karşılığını görür.", kaynak: "Zilzâl Suresi, 7"),
        Soz(ayet: false, metin: "Merhamet etmeyene merhamet edilmez.", kaynak: "Buhârî, Edeb 18"),
        Soz(ayet: true, metin: "İyilikle kötülük bir olmaz. Sen kötülüğü en güzel şekilde karşıla.", kaynak: "Fussilet Suresi, 34"),
        Soz(ayet: false, metin: "Sabah namazını kılan kimse Allah'ın koruması altındadır.", kaynak: "Müslim, Mesâcid 261"),
        Soz(ayet: true, metin: "Rabbimiz! Bize dünyada da iyilik ver, ahirette de iyilik ver ve bizi ateş azabından koru.", kaynak: "Bakara Suresi, 201"),
        Soz(ayet: false, metin: "Sizin en hayırlınız Kur'an'ı öğrenen ve öğretendir.", kaynak: "Buhârî, Fezâilü'l-Kur'ân 21"),
        Soz(ayet: true, metin: "İnsan için ancak çalıştığının karşılığı vardır.", kaynak: "Necm Suresi, 39"),
        Soz(ayet: false, metin: "Kim bir hayra vesile olursa, onu yapan kadar sevap alır.", kaynak: "Müslim, İmâre 133"),
    ]
}
