import '../models/game.dart';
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
///
/// [game] null ise tüm kadrolar, değilse sadece o oyun.
abstract class FutRepository {
  /// Henüz başlamamış maçlar, en yakın önce.
  Stream<List<Match>> watchUpcomingMatches({Game? game});

  /// Devam eden maçlar + son 7 günde bitenler (en yeni önce).
  Stream<List<Match>> watchLiveAndRecentMatches({Game? game});

  /// Bitmiş tüm maçlar, en yeni önce.
  Stream<List<Match>> watchMatchHistory({Game? game});

  /// Oyuncular ve koçlar (seçili oyunun ya da tümü) + kulübün talent'ları.
  Stream<List<Person>> watchRoster({Game? game});

  Stream<Person?> watchPerson(String id);

  /// Tek bir maç (detay sayfası, bildirimden açılış). Yoksa null.
  Stream<Match?> watchMatch(String id);
}
