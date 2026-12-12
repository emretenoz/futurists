# FUT Fan

FUT Esports'un tüm kadroları (Valorant, CS2, MLBB, Rocket League, Fortnite, Brawl Stars (FUT Esports ve FUT Freezone), PUBG Mobile, EA FC) için **gayriresmi, ücretsiz ve açık kaynak** bir fan uygulaması.
Maç takvimi (Türkiye saatiyle), canlı ve son skorlar (harita bazında), maç geçmişi, kadro ve talent profilleri.

> *An unofficial, free and open-source fan app for the Turkish esports club FUT Esports. Not affiliated with FUT Esports. Match data from Liquipedia, licensed under CC-BY-SA 3.0.*

## Gayriresmi
Bu uygulama **FUT Esports ile bağlantılı değildir**, kulüp tarafından onaylanmamış ya da desteklenmemiştir. Resmi logo ve marka varlıkları kullanılmaz. Uygulamada adı geçen takım ve marka adları sahiplerine aittir.

## Veri kaynağı ve lisanslar
- Maç ve kadro verileri [Liquipedia](https://liquipedia.net/)'dan gelir ve **[CC-BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/)** ile lisanslıdır. Veriler, Liquipedia'nın [API kullanım koşullarına](https://liquipedia.net/api-terms-of-use) uygun şekilde, bir backend üzerinden önbelleğe alınarak çekilir.
- Kaynak kod: [MIT](LICENSE).
- Yazı tipi: [Archivo](https://github.com/Omnibus-Type/Archivo), SIL Open Font License ([assets/fonts/OFL.txt](assets/fonts/OFL.txt)).

## Mimari
```
Liquipedia (LPDB API) → Cloud Function (dakikada bir, functions/) → Firestore → Flutter uygulaması
```
Uygulama dış sitelere doğrudan istek atmaz, yalnızca Firestore'dan okur. Ayrıntılar: [docs/FIRESTORE_SEMA.md](docs/FIRESTORE_SEMA.md).

## Çalıştırma
Gereken: Flutter (stable), Android SDK.

```bash
flutter pub get
flutter run
```
Bu haliyle uygulama **sahte (örnek) veriyle** çalışır; Firebase gerekmez.

Gerçek veriyle çalıştırmak için kendi Firebase projeni kur ([docs/FIREBASE_KURULUM.md](docs/FIREBASE_KURULUM.md)), sonra:
```bash
flutter run --dart-define=USE_FIREBASE=true
```

Testler:
```bash
flutter test
cd functions && npm install && npm test
```

## Gizli bilgiler
Repoda hiçbir API anahtarı yoktur. Liquipedia API anahtarı Google Secret Manager'da tutulur (`firebase functions:secrets:set LIQUIPEDIA_API_KEY`); ayarlar `functions/.env` dosyasındadır ve git'e eklenmez (örnek: [functions/.env.example](functions/.env.example)).
