# Firebase kurulumu (adım adım)

Bu adımları **sen** yapacaksın: Google hesabınla giriş ve faturalandırma gerektiriyor.
Her komutu PowerShell'de, proje klasöründe (`C:\Projeler\futurist app`) çalıştır.

## 1. Firebase projesi
1. https://console.firebase.google.com → **Proje ekle**.
2. Ad: ör. `futfan`. Google Analytics'i **kapat** (gerek yok, kullanıcı verisi toplamayalım).
3. Sol alttaki plan → **Blaze (kullandıkça öde)**'ye geç. Zamanlanmış fonksiyonlar bunu gerektiriyor.
4. **Bütçe uyarısı kur (önemli):** Google Cloud Console → Faturalandırma → **Bütçeler ve uyarılar** → küçük bir tutar (ör. 50 ₺) ve %50 / %90 / %100 uyarıları. Bu bir *uyarıdır*, harcamayı kendiliğinden durdurmaz; ama bu uygulamanın kullanımı büyük ihtimalle ücretsiz kotalar içinde kalır.

## 2. Firestore veritabanı
Konsol → **Firestore Database** → **Veritabanı oluştur**
- Konum: **europe-west1** (Belçika; fonksiyonla aynı bölge). Sonradan değiştirilemez.
- **Üretim modu** (kurallarımızı aşağıda yükleyeceğiz).

## 3. Firebase CLI
```powershell
npm install -g firebase-tools
```
```powershell
firebase login
```
```powershell
firebase use --add
```
Son komutta projeni seç, takma ad olarak `default` yaz. (`.firebaserc` dosyası oluşur.)

## 4. Uygulamayı Firebase'e bağla (FlutterFire)
```powershell
dart pub global activate flutterfire_cli
```
```powershell
flutterfire configure --platforms=android --android-package-name=com.futuristapp.app
```
Bu komut `lib/firebase_options.dart` dosyasının üzerine gerçek ayarları yazar ve `android/app/google-services.json` oluşturur.

> **Bu repoda:** `lib/firebase_options.dart` dosyasının git'teki hâli yer tutucudur; gerçek ayarlar sadece senin bilgisayarında durur (repo herkese açık olduğu için). Komutu çalıştırdıktan sonra git'in bu dosyadaki değişikliği görmezden gelmesi için bir kez şunu çalıştır:
> ```powershell
> git update-index --skip-worktree lib/firebase_options.dart
> ```
> `android/app/google-services.json` zaten `.gitignore`'da. Dosya yoksa Android derlemesi Firebase eklentisini atlar.

> **Bunlar gizli anahtar mı?** Hayır. Firebase'in istemci ayarları (içindeki `apiKey` dahil) her uygulamanın içinde zaten bulunur; Google bunları gizli saymaz. Veriyi koruyan şey `firestore.rules` (uygulama sadece okuyabilir). Gerçek gizli anahtar olan **Liquipedia API anahtarı** ise koda hiç girmez (adım 6).

## 5. Kuralları ve indeksleri yükle
```powershell
firebase deploy --only firestore
```

## 6. Liquipedia ayarları (API anahtarı gelince)
1. `functions\.env.example` dosyasını `functions\.env` olarak kopyala ve `LPDB_USER_AGENT` satırına kendi iletişim adresini yaz. (`.env` git'e eklenmez.)
2. **API anahtarını Secret Manager'a koy** (sorulunca anahtarı yapıştır; ekranda görünmez, koda/git'e girmez):
   ```powershell
   firebase functions:secrets:set LIQUIPEDIA_API_KEY
   ```
3. **Belgeyle karşılaştır:** LPDB panelindeki API belgesini aç ve `functions/src/liquipedia.ts` içinde **DOĞRULANMADI** yazan yerleri (adres, parametreler, yetkilendirme başlığı, koşul sözdizimi) kontrol et. Farklıysa bana belgeyi göster, düzelteyim.
4. **Kadroları kontrol et:** `functions/src/squads.ts` içinde her kadronun Liquipedia wiki adı, takım adı ve takım sayfası var. Liquipedia'da her oyunun FUT sayfasını açıp karşılaştır. Özellikle şunlar belirsiz:
   - EA FC wiki'sinin adı (`fifa` mı, başka mı),
   - Kadın MLBB takımının ve Brawl Stars'taki FUT Freezone'un Liquipedia'daki adı ve sayfası,
   - Fortnite / PUBG Mobile: sonuçlar `placement` tablosundan alınıyor; **yaklaşan** battle royale turnuvaları bu tabloda yok. Takvim'de görünmeleri için LPDB belgesinde uygun kaynağı birlikte buluruz.

## 7. Fonksiyonu yükle
```powershell
firebase deploy --only functions
```
Çalıştığını görmek için (1-2 dakika bekle):
```powershell
firebase functions:log --only syncLiquipedia
```
Firestore konsolunda `matches`, `people` ve `meta/sync` belgeleri oluşmalı. Hata olursa `meta/sync.lastError` alanında yazar.

## 8. Uygulamayı gerçek veriyle çalıştır
```powershell
flutter run --dart-define=USE_FIREBASE=true
```
Bayrak olmadan (`flutter run`) uygulama sahte veriyle çalışmaya devam eder.

## Talent'ları elle ekleme
Liquipedia kadro verisinde talent'lar olmayabilir. Firestore konsolunda `people` koleksiyonuna belge ekle:
`nickname`, `role: "talent"`, `position`, `order: 200`, `source: "manual"`, `socials: [{platform, url}]`.
Fonksiyon `source: "manual"` belgelere dokunmaz.
