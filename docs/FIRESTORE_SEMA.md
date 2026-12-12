# Firestore şeması

Uygulama sadece okur (bkz. `firestore.rules`). Yazan tek şey `functions/` içindeki zamanlanmış fonksiyondur.
Tüm zamanlar **UTC** `Timestamp` olarak saklanır; uygulama Türkiye saatine (UTC+3) çevirir.

## `matches/{matchId}`
`matchId` = `<oyun>_<match2id>` (Firestore'a uygun hale getirilmiş). Battle royale sonuçları için `<oyun>_pl_<turnuva sayfası>_<tarih>`.

| Alan | Tür | Açıklama |
|---|---|---|
| `game` | string | Kadro: `valorant`, `cs2`, `mlbb`, `mlbb-kadin`, `rocket-league`, `fortnite`, `brawl-stars`, `brawl-stars-freezone`, `pubg-mobile`, `ea-fc` (bkz. `functions/src/squads.ts`, `lib/data/models/game.dart`) |
| `opponent` | string | Rakip takımın / oyuncunun adı (battle royale'de boş) |
| `tournament` | string | Turnuva adı |
| `startTime` | timestamp | Başlama zamanı (UTC) |
| `status` | string | `upcoming` / `live` / `finished` |
| `bestOf` | number | Bo1, Bo3, Bo5 → 1, 3, 5 |
| `maps` | array\<map\> | `{ mapName, futScore, opponentScore, isFinished }` |
| `futMapWins`, `opponentMapWins` | number | Seri skoru |
| `br` | map? | Sadece Fortnite / PUBG Mobile: `{ placement, teamCount, points }` (sıra, takım sayısı, puan) |
| `source` | string | `liquipedia` |
| `updatedAt` | timestamp | Fonksiyonun son yazdığı an |
| `notifiedPre`, `notifiedStart` | bool | Bildirim gönderildi mi (senkronizasyon bunlara dokunmaz) |

İndeksler (`firestore.indexes.json`): `status + startTime` (Tümü) ve `game + status + startTime`, `game + startTime` (oyun seçiliyken), artan ve azalan.

**Bildirim konuları (FCM):** `mac-oncesi-<oyun>` ve `mac-basladi-<oyun>`, ör. `mac-oncesi-valorant`.

## `people/{personId}`

| Alan | Tür | Açıklama |
|---|---|---|
| `nickname` | string | Oyun içi ad |
| `game` | string? | Kadro (oyuncu ve koçlar); talent'larda yok |
| `realName` | string? | Gerçek ad |
| `role` | string | `player` / `coach` / `talent` |
| `position` | string? | Oyundaki rolü ya da görev |
| `country` | string? | Ülke |
| `bio` | string? | Kısa açıklama |
| `socials` | array\<map\> | `{ platform, url }` |
| `order` | number | Listede sıralama |
| `source` | string | `liquipedia` ya da `manual` |

**Talent'lar** Liquipedia kadro verisinde olmayabilir. Onları Firebase konsolundan elle ekle ve `source: "manual"` yaz; fonksiyon `manual` belgelere dokunmaz.

## `meta/sync`
Fonksiyonun durumu: `lastRunAt`, `lastMatchFetchAt` (oyun → zaman haritası), `lastSquadFetchAt`, `lastError`, `attribution` (CC-BY-SA kaynak metni).
