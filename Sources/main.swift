// Uyanik — Mac'i uyutmayan, kopyaladıklarını hatırlayan küçük bir menü çubuğu uygulaması.
// Tek dosya, bağımlılık yok. Uyku engeli için macOS'un kendi `caffeinate` aracını kullanır.

import AppKit
import ServiceManagement

final class Uyanik: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let menu = NSMenu()
    private let defaults = UserDefaults.standard

    // Uyku engeli
    private var caffeinate: Process?
    private var bitis: Date?          // süreli modda bitiş saati
    private var seciliSaat: Int?      // süreli modda seçilen saat
    private var bitisZamanlayici: Timer?
    private let saatler = [1, 2, 4, 8]

    // Pano geçmişi
    private var gecmis: [String] = []
    private let gecmisSiniri = 20
    private var sonPanoSayaci = NSPasteboard.general.changeCount

    // MARK: Açılış

    func applicationDidFinishLaunching(_ notification: Notification) {
        gecmis = defaults.stringArray(forKey: "gecmis") ?? []

        menu.delegate = self
        statusItem.menu = menu
        statusItem.button?.toolTip = "Uyanik: Mac uyumuyor"

        // İlk açılışta kendini oturum açma öğelerine ekler.
        if !defaults.bool(forKey: "kuruldu") {
            defaults.set(true, forKey: "kuruldu")
            defaults.set(true, forKey: "suresiz")
            try? SMAppService.mainApp.register()
        }

        // Uygulama taşındıysa (ya da adı değiştiyse) açılış kaydı eski yeri gösterir; yenile.
        let yol = Bundle.main.bundlePath
        if SMAppService.mainApp.status == .enabled, defaults.string(forKey: "acilisYolu") != yol {
            try? SMAppService.mainApp.unregister()
            try? SMAppService.mainApp.register()
        }
        defaults.set(yol, forKey: "acilisYolu")

        if defaults.bool(forKey: "suresiz") {
            uyanikTut(saniye: nil)
        } else {
            simgeyiGuncelle()
        }

        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.panoyuKontrolEt()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        caffeinate?.terminate()
    }

    // MARK: Uyku engeli

    /// `saniye` nil ise süresiz uyanık tutar.
    private func uyanikTut(saniye: Int?) {
        engeliKaldir()

        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        // -d ekran, -i sistem, -m disk, -s (prize takılıyken) sistem uykusunu engeller.
        // -w: Uyanik kapanırsa caffeinate de kendiliğinden biter.
        var args = ["-dims", "-w", String(ProcessInfo.processInfo.processIdentifier)]
        if let saniye { args += ["-t", String(saniye)] }
        p.arguments = args
        p.terminationHandler = { [weak self] biten in
            DispatchQueue.main.async {
                guard let self, self.caffeinate === biten else { return }
                self.caffeinate = nil
                self.bitis = nil
                self.seciliSaat = nil
                self.simgeyiGuncelle()
            }
        }
        do {
            try p.run()
            caffeinate = p
            bitis = saniye.map { Date().addingTimeInterval(TimeInterval($0)) }
            seciliSaat = saniye.map { $0 / 3600 }
            defaults.set(saniye == nil, forKey: "suresiz")
        } catch {
            caffeinate = nil
        }
        simgeyiGuncelle()
    }

    private func engeliKaldir() {
        let eski = caffeinate
        caffeinate = nil
        bitis = nil
        seciliSaat = nil
        eski?.terminate()
        defaults.set(false, forKey: "suresiz")
        simgeyiGuncelle()
    }

    private var uyanik: Bool { caffeinate?.isRunning == true }

    private func simgeyiGuncelle() {
        guard let button = statusItem.button else { return }
        button.image = Self.menuSimgesi(dolu: uyanik)
        button.appearsDisabled = !uyanik
        button.toolTip = uyanik ? "Uyanik: Mac uyumuyor" : "Uyanik: Mac uyuyabilir"
    }

    /// Uygulama simgesinin sade hâli: fincan ve arkasında kayık kopyası.
    /// Uyanıkken öndeki fincan dolu ve buharlı, normalde yalnız çerçeve.
    private static func menuSimgesi(dolu: Bool) -> NSImage {
        let simge = NSImage(size: NSSize(width: 20, height: 18), flipped: true) { _ in
            NSColor.black.set()

            func fincan(_ x: CGFloat, _ y: CGFloat) -> NSBezierPath {
                let w: CGFloat = 10, h: CGFloat = 8, r: CGFloat = 3.6
                let p = NSBezierPath()
                p.move(to: NSPoint(x: x, y: y))
                p.line(to: NSPoint(x: x + w, y: y))
                p.line(to: NSPoint(x: x + w, y: y + h - r))
                p.appendArc(from: NSPoint(x: x + w, y: y + h), to: NSPoint(x: x + w - r, y: y + h), radius: r)
                p.line(to: NSPoint(x: x + r, y: y + h))
                p.appendArc(from: NSPoint(x: x, y: y + h), to: NSPoint(x: x, y: y + h - r), radius: r)
                p.close()
                return p
            }

            // Arkadaki kopya
            let kopya = fincan(2.5, 7)
            kopya.lineWidth = 1.2
            kopya.stroke()

            // Öndeki fincan, kopyanın üstünü temizleyerek
            let on = fincan(5.5, 5)
            NSGraphicsContext.current?.compositingOperation = .clear
            on.fill()
            NSGraphicsContext.current?.compositingOperation = .sourceOver
            if dolu {
                on.fill()
            } else {
                on.lineWidth = 1.4
                on.stroke()
            }

            // Kulp
            let kulp = NSBezierPath()
            kulp.appendArc(withCenter: NSPoint(x: 16, y: 8.2), radius: 2,
                           startAngle: -90, endAngle: 90, clockwise: false)
            kulp.lineWidth = 1.4
            kulp.stroke()

            // Buhar
            if dolu {
                for x in [9.0, 12.0] as [CGFloat] {
                    let b = NSBezierPath()
                    b.move(to: NSPoint(x: x, y: 3.6))
                    b.curve(to: NSPoint(x: x, y: 0.4),
                            controlPoint1: NSPoint(x: x - 1.2, y: 2.5),
                            controlPoint2: NSPoint(x: x + 1.2, y: 1.5))
                    b.lineWidth = 1.1
                    b.lineCapStyle = .round
                    b.stroke()
                }
            }

            // Tabak
            let tabak = NSBezierPath()
            tabak.move(to: NSPoint(x: 2, y: 16.6))
            tabak.line(to: NSPoint(x: 18, y: 16.6))
            tabak.lineWidth = 1.4
            tabak.lineCapStyle = .round
            tabak.stroke()
            return true
        }
        simge.isTemplate = true
        simge.accessibilityDescription = "Uyanik"
        return simge
    }

    // MARK: Pano geçmişi

    private func panoyuKontrolEt() {
        let pano = NSPasteboard.general
        guard pano.changeCount != sonPanoSayaci else { return }
        sonPanoSayaci = pano.changeCount

        // Parola yöneticilerinin "gizli" ya da "geçici" işaretlediği içerikleri kaydetme.
        let gizli = ["org.nspasteboard.ConcealedType", "org.nspasteboard.TransientType"]
            .map { NSPasteboard.PasteboardType($0) }
        if let turler = pano.types, turler.contains(where: gizli.contains) { return }

        guard let metin = pano.string(forType: .string),
              !metin.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        gecmis.removeAll { $0 == metin }
        gecmis.insert(metin, at: 0)
        if gecmis.count > gecmisSiniri { gecmis.removeLast(gecmis.count - gecmisSiniri) }
        defaults.set(gecmis, forKey: "gecmis")
    }

    @objc private func gecmistenKopyala(_ sender: NSMenuItem) {
        guard let metin = sender.representedObject as? String else { return }
        let pano = NSPasteboard.general
        pano.clearContents()
        pano.setString(metin, forType: .string)
    }

    @objc private func gecmisiTemizle() {
        gecmis.removeAll()
        defaults.set(gecmis, forKey: "gecmis")
    }

    // MARK: Menü

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        let durum: String
        if uyanik, let bitis {
            let f = DateFormatter()
            f.dateFormat = "HH:mm"
            durum = "☕️ Uyanik — \(f.string(from: bitis))'e kadar"
        } else if uyanik {
            durum = "☕️ Uyanik — süresiz"
        } else {
            durum = "💤 Normal — Mac uyuyabilir"
        }
        let baslik = NSMenuItem(title: durum, action: nil, keyEquivalent: "")
        baslik.isEnabled = false
        menu.addItem(baslik)

        let hic = NSMenuItem(title: "Hiç uyutma", action: #selector(hicUyutma(_:)), keyEquivalent: "")
        hic.target = self
        hic.state = (uyanik && bitis == nil) ? .on : .off
        ipucuEkle(hic)
        menu.addItem(hic)

        for saat in saatler {
            let item = NSMenuItem(title: "\(saat) saat uyutma", action: #selector(sureliUyanik(_:)), keyEquivalent: "")
            item.target = self
            item.tag = saat
            item.state = (uyanik && seciliSaat == saat) ? .on : .off
            ipucuEkle(item)
            menu.addItem(item)
        }

        menu.addItem(.separator())

        let gecmisItem = NSMenuItem(title: "Son kopyalananlar", action: nil, keyEquivalent: "")
        let alt = NSMenu()
        if gecmis.isEmpty {
            let bos = NSMenuItem(title: "Henüz bir şey kopyalanmadı", action: nil, keyEquivalent: "")
            bos.isEnabled = false
            alt.addItem(bos)
        } else {
            for metin in gecmis {
                let tek = metin.replacingOccurrences(of: "\n", with: " ")
                    .trimmingCharacters(in: .whitespaces)
                let kisa = tek.count > 50 ? String(tek.prefix(50)) + "…" : tek
                let item = NSMenuItem(title: kisa, action: #selector(gecmistenKopyala(_:)), keyEquivalent: "")
                item.target = self
                item.representedObject = metin
                item.toolTip = String(metin.prefix(500))
                alt.addItem(item)
            }
            alt.addItem(.separator())
            let temizle = NSMenuItem(title: "Listeyi temizle", action: #selector(gecmisiTemizle), keyEquivalent: "")
            temizle.target = self
            alt.addItem(temizle)
        }
        gecmisItem.submenu = alt
        menu.addItem(gecmisItem)

        menu.addItem(.separator())

        let acilis = NSMenuItem(title: "Mac açılınca başlat", action: #selector(acilistaBaslat), keyEquivalent: "")
        acilis.target = self
        acilis.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(acilis)

        let cik = NSMenuItem(title: "Çıkış", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(cik)
    }

    /// İşaretli seçeneğin altına "tıklayınca kapanır" açıklaması koyar.
    private func ipucuEkle(_ item: NSMenuItem) {
        guard item.state == .on else { return }
        let ipucu = "Kapatmak için tıkla, Mac normale döner"
        if #available(macOS 14.4, *) {
            item.subtitle = ipucu
        } else {
            item.toolTip = ipucu
        }
    }

    // Tik kutusu gibi: işaretli olana yeniden basınca tik kalkar, Mac uyuyabilir.
    @objc private func hicUyutma(_ sender: NSMenuItem) {
        if sender.state == .on { engeliKaldir() } else { uyanikTut(saniye: nil) }
    }

    @objc private func sureliUyanik(_ sender: NSMenuItem) {
        if sender.state == .on { engeliKaldir() } else { uyanikTut(saniye: sender.tag * 3600) }
    }

    @objc private func acilistaBaslat() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            let uyari = NSAlert()
            uyari.messageText = "Açılışta başlatma ayarlanamadı"
            uyari.informativeText = "Sistem Ayarları > Genel > Oturum Açma Öğeleri bölümünden Uyanik'i ekleyebilirsin."
            NSApp.activate(ignoringOtherApps: true)
            uyari.runModal()
        }
    }
}

let app = NSApplication.shared
let delegate = Uyanik()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
