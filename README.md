<p align="center"><img src="Icon/Uyanik-1024.png" width="160" alt="Uyanik simgesi"></p>

# ☕️ Uyanik

Mac'i uyutmayan, kopyaladıklarını hatırlayan, küçücük bir menü çubuğu uygulaması.
Amphetamine ile Maccy'nin işini tek bir minik uygulamada yapar.

- **Normal Mod:** Mac her zamanki gibi uyuyabilir.
- **Hiç Uyutma:** Mac, ekran ve disk sen kapatana kadar uyumaz.
- **Süreli:** 1, 2, 4 ya da 8 saat uyanık kalır, sonra normale döner. Menüde "Bitiş 14:30" gibi bitiş saati görünür.
- **Son kopyalananlar:** Kopyaladığın son 20 metin menüde durur, tıklayınca yeniden kopyalanır. Parola yöneticilerinin gizli işaretlediği içerikler kaydedilmez.
- **Mac açılınca başlat:** Tek tıkla oturum açma öğelerine eklenir.

Dock'ta simge yok, pencere yok, reklam yok, internete bağlanmaz. Tek bir Swift dosyası, hiçbir bağımlılığı yok.
Uyku engeli için macOS'un kendi `caffeinate` aracını kullanır; Uyanik kapanınca engel de kendiliğinden kalkar.

## Kurulum

1. [Releases](../../releases) sayfasından `Uyanik.zip` dosyasını indir, aç ve `Uyanik.app`'i **Uygulamalar** klasörüne sürükle.
2. Uygulama Apple'a kayıtlı bir geliştirici imzası taşımadığı için ilk açılışta macOS uyarı verir. Uygulamaya **sağ tıklayıp → Aç** demen yeterli.
   Olmazsa Terminal'de:
   ```bash
   xattr -dr com.apple.quarantine /Applications/Uyanik.app
   ```

macOS 13 (Ventura) ve üstü; Apple Silicon ve Intel.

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
