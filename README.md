<p align="center"><img src="Icon/Uyanik-1024.png" width="160" alt="Uyanik simgesi"></p>

# ☕️ Uyanik

<p align="center"><a href="#english">English below ↓</a></p>

Mac'i uyutmayan, kopyaladıklarını hatırlayan, küçücük bir menü çubuğu uygulaması.
Amphetamine ile Maccy'nin işini tek bir minik uygulamada yapar.

- **Normal Mod:** Mac her zamanki gibi uyuyabilir.
- **Hiç Uyutma:** Mac, ekran ve disk sen kapatana kadar uyumaz.
- **Süreli:** 1, 2, 4 ya da 8 saat uyanık kalır, sonra normale döner. Menüde "Bitiş 14:30" gibi bitiş saati görünür.
- **Son Kopyalananlar:** Kopyaladığın son 20 metin menüde durur, tıklayınca yeniden kopyalanır. Parola yöneticilerinin gizli işaretlediği içerikler kaydedilmez.
- **Mac Açılınca Başlat:** Tek tıkla oturum açma öğelerine eklenir.

Dock'ta simge yok, pencere yok, reklam yok, internete bağlanmaz. Tek bir Swift dosyası, hiçbir bağımlılığı yok.
Uyku engeli için macOS'un kendi `caffeinate` aracını kullanır; Uyanik kapanınca engel de kendiliğinden kalkar.

## Kurulum

1. [Releases](../../releases) sayfasından `Uyanik.zip` dosyasını indir, aç ve `Uyanik.app`'i **Uygulamalar** klasörüne sürükle.
2. Uygulama Apple'a kayıtlı bir geliştirici imzası taşımadığı için ilk açılışta macOS uyarı verir. Uygulamaya **sağ tıklayıp → Aç** demen yeterli.
   Olmazsa Terminal'de:
   ```bash
   xattr -dr com.apple.quarantine /Applications/Uyanik.app
   ```

macOS 13 (Ventura) ve üstü; Apple Silicon ve Intel. Mac'in dili Türkçeyse menü Türkçe, değilse İngilizce açılır.

## Kendin derle

```bash
git clone https://github.com/yunusdemirbag/uyanik.git
cd uyanik
./build.sh
open "build/Uyanik.app"
```

Xcode Komut Satırı Araçları yeterli (`xcode-select --install`).

## Lisans

MIT. İstediğin gibi kullan, değiştir, dağıt.

---

## English

**Uyanik** (Turkish for *"awake"*) is a tiny menu bar app that keeps your Mac awake and remembers what you copied.
Think Amphetamine and Maccy in one small app.

- **Normal Mode:** your Mac sleeps as usual.
- **Never Sleep:** Mac, display and disk stay awake until you turn it off.
- **Timed:** stay awake for 1, 2, 4 or 8 hours, then go back to normal. The menu shows the end time.
- **Recently Copied:** your last 20 copied texts, one click to copy again. Items that password managers mark as concealed are never saved.
- **Launch at Login:** one click.

No Dock icon, no windows, no ads, no network access. One Swift file, no dependencies.
It uses macOS's built-in `caffeinate`, and the sleep block ends automatically when Uyanik quits.
The menu is in English, or in Turkish if your Mac's language is Turkish.

### Install

1. Download `Uyanik.zip` from [Releases](../../releases), unzip it and drag `Uyanik.app` to **Applications**.
2. The app isn't signed with an Apple Developer ID, so macOS warns you the first time. **Right-click the app → Open.**
   If that doesn't work, run:
   ```bash
   xattr -dr com.apple.quarantine /Applications/Uyanik.app
   ```

Requires macOS 13 (Ventura) or later, Apple Silicon or Intel.

### Build it yourself

```bash
git clone https://github.com/yunusdemirbag/uyanik.git
cd uyanik
./build.sh
open build/Uyanik.app
```

### License

MIT.
