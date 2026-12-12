import 'package:intl/intl.dart';

/// Türkiye 2016'dan beri yaz/kış saati uygulamıyor: her zaman UTC+3.
/// Bu yüzden ayrı bir saat dilimi paketine gerek yok.
const _turkeyOffset = Duration(hours: 3);

/// UTC zamanı Türkiye saatine çevirir.
DateTime toTurkeyTime(DateTime utc) => utc.toUtc().add(_turkeyOffset);

/// "13 Aralık Cumartesi"
String formatDay(DateTime utc) =>
    DateFormat('d MMMM EEEE', 'tr_TR').format(toTurkeyTime(utc));

/// "21:00"
String formatTime(DateTime utc) => DateFormat('HH:mm', 'tr_TR').format(toTurkeyTime(utc));

/// "14 Eyl 2026"
String formatShortDate(DateTime utc) =>
    DateFormat('d MMM y', 'tr_TR').format(toTurkeyTime(utc));

/// "Bugün", "Yarın" ya da "13 Aralık Cumartesi" (Türkiye saatine göre).
String formatRelativeDay(DateTime utc) {
  final day = toTurkeyTime(utc);
  final today = toTurkeyTime(DateTime.now().toUtc());
  final diffDays = DateTime(day.year, day.month, day.day)
      .difference(DateTime(today.year, today.month, today.day))
      .inDays;
  if (diffDays == 0) return 'Bugün · ${formatDay(utc)}';
  if (diffDays == 1) return 'Yarın · ${formatDay(utc)}';
  return formatDay(utc);
}

/// "13 Ara Cmt" — liste satırları için kısa gün.
String formatCompactDay(DateTime utc) =>
    DateFormat('d MMM EEE', 'tr_TR').format(toTurkeyTime(utc));

/// Maça kalan süre: "2 gün 3 sa", "45 dk" gibi.
String formatCountdown(DateTime utc) {
  final diff = utc.difference(DateTime.now().toUtc());
  if (diff.isNegative) return 'Başladı';
  if (diff.inDays > 0) return '${diff.inDays} gün ${diff.inHours % 24} sa';
  if (diff.inHours > 0) return '${diff.inHours} sa ${diff.inMinutes % 60} dk';
  return '${diff.inMinutes} dk';
}

/// Panelde kullanılan cümle: "45 dk kaldı" ya da saat geçtiyse
/// "Başlaması bekleniyor" (veri henüz "canlı"ya dönmemiş olabilir).
String formatTimeLeft(DateTime utc) => utc.isAfter(DateTime.now().toUtc())
    ? '${formatCountdown(utc)} kaldı'
    : 'Başlaması bekleniyor';

/// Türkçe'ye uygun büyük harf: "i" → "İ", "ı" → "I".
/// (Dart'ın toUpperCase() metodu "Bildirimler"i "BILDIRIMLER" yapar.)
String trUpper(String s) => s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Dışarıdan gelen adlar (takım, turnuva, oyuncu) için büyük harf.
///
/// Sorun: Türkçe kural "Fortnite"ı "FORTNİTE" yapar, İngilizce kural da
/// "Lig"i "LIG". Bu adların çoğu İngilizce olduğu için kelime kelime karar
/// verilir: içinde Türkçe harf (ç ğ ı ö ş ü) olan ya da aşağıdaki listedeki
/// kelimeler Türkçe kuralla, diğerleri İngilizce kuralla büyütülür.
/// Ör. "Örnek Fortnite Kupası" → "ÖRNEK FORTNITE KUPASI", "Örnek Lig" → "ÖRNEK LİG".
String nameUpper(String s) => s.splitMapJoin(
      RegExp(r'[^\s\-–/()·.,:]+'),
      onMatch: (m) {
        final w = m[0]!;
        return _looksTurkish(w) ? trUpper(w) : w.toUpperCase();
      },
    );

/// Türkçe harf içermeyip "i" barındıran sık Türkçe kelimeler.
const _turkishWords = {
  'lig', 'ligi', 'birinci', 'ikinci', 'finali', 'elemeleri', 'eleme', 'bildirim', 'testi',
  'kis', 'sezonu', 'yildiz', 'efsane', 'gibi', 'ile', 'bir',
};

bool _looksTurkish(String word) =>
    RegExp('[çğıöşüÇĞİÖŞÜ]').hasMatch(word) || _turkishWords.contains(word.toLowerCase());
