# Android yayın hazırlığı (Play Store)

Bu adımların çoğunu **sen** yapacaksın: şifreler, Google hesabı ve ödeme senin.
Şifreleri kimseyle (bu sohbet dahil) paylaşma.

## 1. Yükleme anahtarı (upload keystore) oluştur — bir kez
Keystore'u **repo dışında** bir klasörde tut ve **yedekle** (kaybedersen Play Console'dan anahtar sıfırlama istemen gerekir).

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\keystores"
```
```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore "$env:USERPROFILE\keystores\futfan-upload.jks" -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Komut şifre ve birkaç bilgi (ad, şehir…) sorar; şifreyi bir şifre yöneticisine kaydet.

## 2. key.properties
`android\key.properties.example` dosyasını `android\key.properties` olarak kopyala, şifreleri ve keystore yolunu yaz.
Bu dosya `.gitignore`'da; **commit etme**. Dosya yoksa release derlemesi debug anahtarıyla imzalanır (Play Store kabul etmez).

**"Keystore file ... not found" hatası** alırsan ve dosya yerindeyse, arka planda eski bir Gradle süreci çalışıyordur. Durdurup tekrar derle:
```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'; cd android; .\gradlew.bat --stop; cd ..
```

**İmzayı kontrol:** Derlenen APK'nın yükleme anahtarıyla imzalandığını görmek için (`DN:` satırında keystore'a yazdığın ad çıkmalı):
```powershell
& "$env:LOCALAPPDATA\Android\sdk\build-tools\36.0.0\apksigner.bat" verify --print-certs build\app\outputs\flutter-apk\app-release.apk
```

## 3. Sürüm numarası
`pubspec.yaml` → `version: 1.0.0+1`. `+` sonrası (versionCode) her yüklemede **artmalı**: `1.0.1+2` gibi.

## 4. Derle
Play Store için App Bundle:
```powershell
flutter build appbundle --release --dart-define=USE_FIREBASE=true
```
Çıktı: `build\app\outputs\bundle\release\app-release.aab`

Telefonda denemek için APK:
```powershell
flutter build apk --release --dart-define=USE_FIREBASE=true
```

## 5. Play Console
1. https://play.google.com/console → geliştirici hesabı (tek seferlik kayıt ücreti; kimlik doğrulaması ister).
2. **Uygulama oluştur** → ad: ör. *FUT Fan (Gayriresmi)*, ücretsiz.
3. **Play Uygulama İmzalama**'yı kabul et (Google uygulama anahtarını saklar; senin keystore'un "yükleme anahtarı" olur).
4. Önce **Dahili test** kanalına `.aab` yükle, kendi telefonunda dene.

### Mağaza kaydında dikkat
- **Kimliğe bürünme politikası:** Açıklamanın başında açıkça yaz: *"FUT Esports'un resmi uygulaması değildir; kulüple bağlantısı yoktur."* Resmi logo, oyuncu fotoğrafı ya da kulübün görsellerini **kullanma**.
- **Kaynak gösterme:** "Veriler Liquipedia'dan alınır (CC-BY-SA 3.0)."
- **Gizlilik politikası (zorunlu):** Metni `docs/gizlilik.md`. Yayınlamak için GitHub'da repo → **Settings → Pages → Build and deployment: Deploy from a branch → Branch: `main`, klasör: `/docs`** → Save. Birkaç dakika sonra adres: `https://emretenoz.github.io/futurists/gizlilik/` (Play Console'a bu adresi yaz; uygulamanın Ayarlar ekranında da bu bağlantı var).
- **Veri güvenliği formu:** Kişisel veri toplanmıyor / paylaşılmıyor; FCM belirteci "Uygulama işlevselliği" amaçlı.
- **İçerik derecelendirmesi** anketi ve **hedef kitle** (13+ önerilir).
- **Görseller:** 512×512 ikon (`assets/icon/icon.png`'den), 1024×500 öne çıkan görsel, en az 2 telefon ekran görüntüsü.

## Kontrol listesi
- [ ] Firebase kuruldu, gerçek veri geliyor (docs/FIREBASE_KURULUM.md)
- [x] Bildirimler gerçek cihazda denendi
- [x] Keystore oluşturuldu (`C:\Users\emret\keystores\futfan-upload.jks`)
- [ ] Keystore bilgisayar dışına yedeklendi
- [x] key.properties dolduruldu (commit edilmedi)
- [ ] versionCode artırıldı
- [x] GitHub Pages açıldı, gizlilik politikası adresi açılıyor
- [ ] Mağaza açıklamasında "gayriresmi" ve Liquipedia kaynak notu var
