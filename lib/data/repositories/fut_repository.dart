import '../models/match.dart';
import '../models/person.dart';

/// Uygulamanın veriye eriştiği tek kapı.
///
/// Ekranlar bu arayüzü kullanır, verinin nereden geldiğini bilmez.
/// İki uygulaması var: [MockFutRepository] (sahte veri) ve
/// [FirestoreFutRepository] (gerçek veri). Hangisinin kullanılacağına
/// `data/providers.dart` karar verir.
///
/// Metotlar Stream döndürür: Firestore'da veri değişince (ör. canlı skor)
/// ekran kendiliğinden güncellenir.
abstract class FutRepository {
  /// Henüz başlamamış maçlar, en yakın önce.
  Stream<List<Match>> watchUpcomingMatches();

  /// Devam eden maçlar + son 7 günde bitenler (en yeni önce).
  Stream<List<Match>> watchLiveAndRecentMatches();

  /// Bitmiş tüm maçlar, en yeni önce.
  Stream<List<Match>> watchMatchHistory();

  /// Oyuncular, koç(lar) ve talent'lar.
  Stream<List<Person>> watchRoster();

  Stream<Person?> watchPerson(String id);
}
