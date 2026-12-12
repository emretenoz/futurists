import '../models/match.dart';
import '../models/person.dart';

/// Uygulamanın veriye eriştiği tek kapı.
///
/// Ekranlar bu arayüzü kullanır, verinin nereden geldiğini bilmez.
/// Aşama 1'de [MockFutRepository], Aşama 3'te Firestore'dan okuyan
/// bir sınıf bu arayüzü uygulayacak; ekranlarda değişiklik gerekmeyecek.
abstract class FutRepository {
  /// Henüz başlamamış maçlar, en yakın önce.
  Future<List<Match>> getUpcomingMatches();

  /// Devam eden maçlar + son bitenler (en yeni önce).
  Future<List<Match>> getLiveAndRecentMatches();

  /// Bitmiş tüm maçlar, en yeni önce.
  Future<List<Match>> getMatchHistory();

  /// Oyuncular, koç(lar) ve talent'lar.
  Future<List<Person>> getRoster();

  Future<Person?> getPerson(String id);
}
