# Design: "Forma sırtı"

Koyu, tek temalı Material 3 arayüz. Fikir: maç saati ve skorlar forma sırtındaki numaralar gibi basılır. Kod kaynağı: `lib/app/theme.dart`, `lib/core/widgets/match_widgets.dart`.

## Renkler (`AppColors`)

| Token | Hex | Görev |
|---|---|---|
| ink | #0C0C0D | Ana zemin (forma kumaşı) |
| panel | #17171A | Alt menü, input zemini |
| panelHigh | #222226 | Yer tutucu avatar, snackbar |
| hairline | #2E2E33 | Satır ayırıcı çizgiler |
| chalk | #F2F0EB | Ana yazı |
| chalkDim | #A8A5A0 | İkincil yazı |
| red | #D9222B | FUT kırmızısı: başlık maç paneli, CANLI, G etiketi, seçili sekme, switch |
| redDeep | #8E1219 | Kırmızı panel içindeki ayırıcılar |
| onRedDim | #FFD9D6 | Kırmızı panel üstündeki ikincil yazı |

Strateji: siyah zemin + kırmızı bölge sahibi. Kırmızı noktasal vurgu değil, tam genişlik panel olarak kullanılır (ekran başına en fazla bir panel). Gradyan, mor/mavi, parlama yok.

## Tipografi

Tek aile: **Archivo** değişken font (`assets/fonts`, OFL). `archivo(size, width, weight)` yardımcısı; rakamlar her yerde tabular.

- `jerseyNumeral(size)`: wdth 62, wght 900, altında `size*0.035` kaydırılmış baskı katmanı (koyu zeminde kırmızı, kırmızı panelde siyah). Sadece saat, skor, isim başlığı ve baş harf için.
- `condensedCaps(size)`: wdth 70, wght 800, büyük harf. App bar başlıkları (30), rakip adları (20-24), bölüm başlıkları (15, chalkDim).
- Gövde: wdth 100, 12-16.
- Büyük harf her zaman `trUpper()` ile (Türkçe i/İ); harita adları gibi İngilizce özel isimler `toUpperCase()`.

## Bileşenler

- **HeadlineMatchPanel**: tam genişlik kırmızı panel. Yaklaşan maç: 104'lük başlama saati + gün + geri sayım. Canlı/bitmiş: 104'lük skorlar, altında harita satırları.
- **MatchRow**: kart değil, alt çizgili satır. Solda tarih / "VS RAKİP" / turnuva, sağda 36'lık saat ya da skor + G/M ya da CANLI etiketi. İsteğe bağlı harita satırı ("BIND 13–8"; FUT'un kazandığı parlak).
- **SectionHeader**: büyük harf, soluk, alt çizgi.
- **LiveBadge**: uygulamadaki tek animasyon (nokta nabzı, easeOutExpo); sistemde animasyon kapalıysa sabit.
- **ResultBadge**: 26×26, G dolu kırmızı / M çerçeveli.
- **StateMessage**: boş ve hata durumları; yenile butonu.

## Düzen

- Yatay kenar boşluğu 20; satır dikey boşluğu 12-14; dokunma alanı ≥ 48dp.
- Köşe yarıçapı: etiketler 3, input 4. Kart ve gölge kullanılmaz; ayrım çizgiyle yapılır.
- Navigasyon: Material NavigationBar (5 sekme), kırmızı gösterge.
