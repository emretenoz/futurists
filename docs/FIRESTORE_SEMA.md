# Firestore şeması

Uygulama sadece okur (bkz. `firestore.rules`). Yazan tek şey `functions/` içindeki zamanlanmış fonksiyondur.
Tüm zamanlar **UTC** `Timestamp` olarak saklanır; uygulama Türkiye saatine (UTC+3) çevirir.

## `matches/{matchId}`
`matchId` = Liquipedia'daki `match2id` (Firestore'a uygun hale getirilmiş).

| Alan | Tür | Açıklama |
|---|---|---|
| `opponent` | string | Rakip takımın adı |
| `tournament` | string | Turnuva adı |
| `startTime` | timestamp | Başlama zamanı (UTC) |
| `status` | string | `upcoming` / `live` / `finished` |
| `bestOf` | number | Bo1, Bo3, Bo5 → 1, 3, 5 |
| `maps` | array\<map\> | `{ mapName, futScore, opponentScore, isFinished }` |
| `futMapWins`, `opponentMapWins` | number | Seri skoru |
| `source` | string | `liquipedia` |
| `updatedAt` | timestamp | Fonksiyonun son yazdığı an |
| `notifiedPre`, `notifiedStart` | bool | Aşama 4'te bildirim gönderildi mi (fonksiyon bunlara dokunmaz) |

İndeksler (`firestore.indexes.json`): `status + startTime` artan (Takvim) ve azalan (Geçmiş).

## `people/{personId}`

| Alan | Tür | Açıklama |
|---|---|---|
| `nickname` | string | Oyun içi ad |
| `realName` | string? | Gerçek ad |
| `role` | string | `player` / `coach` / `talent` |
| `position` | string? | Ajan rolü ya da görev |
| `country` | string? | Ülke |
| `bio` | string? | Kısa açıklama |
| `socials` | array\<map\> | `{ platform, url }` |
| `order` | number | Listede sıralama |
| `source` | string | `liquipedia` ya da `manual` |

**Talent'lar** Liquipedia kadro verisinde olmayabilir. Onları Firebase konsolundan elle ekle ve `source: "manual"` yaz; fonksiyon `manual` belgelere dokunmaz.

## `meta/sync`
Fonksiyonun durumu: `lastRunAt`, `lastMatchFetchAt`, `lastSquadFetchAt`, `lastError`, `attribution` (CC-BY-SA kaynak metni).
