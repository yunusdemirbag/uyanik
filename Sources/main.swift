// Uyanık — Mac'i uyutmayan, kopyaladıklarını hatırlayan küçük bir menü çubuğu uygulaması.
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
        statusItem.button?.toolTip = "Uyanık: Mac uyumuyor"

        // İlk açılışta kendini oturum açma öğelerine ekler.
        if !defaults.bool(forKey: "kuruldu") {
            defaults.set(true, forKey: "kuruldu")
            defaults.set(true, forKey: "suresiz")
            try? SMAppService.mainApp.register()
        }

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
        // -w: Uyanık kapanırsa caffeinate de kendiliğinden biter.
        var args = ["-dims", "-w", String(ProcessInfo.processInfo.processIdentifier)]
        if let saniye { args += ["-t", String(saniye)] }
        p.arguments = args
        p.terminationHandler = { [weak self] biten in
            DispatchQueue.main.async {
                guard let self, self.caffeinate === biten else { return }
                self.caffeinate = nil
                self.bitis = nil
                self.simgeyiGuncelle()
            }
        }
        do {
            try p.run()
            caffeinate = p
            bitis = saniye.map { Date().addingTimeInterval(TimeInterval($0)) }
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
        eski?.terminate()
        defaults.set(false, forKey: "suresiz")
        simgeyiGuncelle()
    }

    private var uyanik: Bool { caffeinate?.isRunning == true }

    private func simgeyiGuncelle() {
        guard let button = statusItem.button else { return }
        let ad = uyanik ? "cup.and.saucer.fill" : "cup.and.saucer"
        let simge = NSImage(systemSymbolName: ad, accessibilityDescription: "Uyanık")
        simge?.isTemplate = true
        button.image = simge
        button.appearsDisabled = !uyanik
        button.toolTip = uyanik ? "Uyanık: Mac uyumuyor" : "Uyanık: Mac uyuyabilir"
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
            durum = "☕️ Uyanık — \(f.string(from: bitis))'e kadar"
        } else if uyanik {
            durum = "☕️ Uyanık — süresiz"
        } else {
            durum = "💤 Normal — Mac uyuyabilir"
        }
        let baslik = NSMenuItem(title: durum, action: nil, keyEquivalent: "")
        baslik.isEnabled = false
        menu.addItem(baslik)

        let hic = NSMenuItem(title: "Hiç uyutma", action: #selector(hicUyutma), keyEquivalent: "")
        hic.target = self
        hic.state = (uyanik && bitis == nil) ? .on : .off
        menu.addItem(hic)

        for saat in saatler {
            let item = NSMenuItem(title: "\(saat) saat uyutma", action: #selector(sureliUyanik(_:)), keyEquivalent: "")
            item.target = self
            item.tag = saat
            menu.addItem(item)
        }

        let kapat = NSMenuItem(title: "Uyku engelini kapat", action: #selector(uykuEngeliniKapat), keyEquivalent: "")
        kapat.target = self
        kapat.isEnabled = uyanik
        menu.addItem(kapat)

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

    @objc private func hicUyutma() { uyanikTut(saniye: nil) }

    @objc private func sureliUyanik(_ sender: NSMenuItem) { uyanikTut(saniye: sender.tag * 3600) }

    @objc private func uykuEngeliniKapat() { engeliKaldir() }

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
            uyari.informativeText = "Sistem Ayarları > Genel > Oturum Açma Öğeleri bölümünden Uyanık'ı ekleyebilirsin."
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
