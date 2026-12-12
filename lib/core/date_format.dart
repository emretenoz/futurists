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

/// Maça kalan süre: "2 gün 3 sa", "45 dk" gibi.
String formatCountdown(DateTime utc) {
  final diff = utc.difference(DateTime.now().toUtc());
  if (diff.isNegative) return 'Başladı';
  if (diff.inDays > 0) return '${diff.inDays} gün ${diff.inHours % 24} sa';
  if (diff.inHours > 0) return '${diff.inHours} sa ${diff.inMinutes % 60} dk';
  return '${diff.inMinutes} dk';
}
