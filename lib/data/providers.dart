import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/match.dart';
import 'models/person.dart';
import 'repositories/fut_repository.dart';
import 'repositories/mock_fut_repository.dart';

/// Hangi veri kaynağının kullanılacağını belirleyen tek yer.
/// Aşama 3'te burada MockFutRepository yerine Firestore sürümü gelecek.
final futRepositoryProvider = Provider<FutRepository>((ref) => MockFutRepository());

// Ekranların izlediği (watch) veri sağlayıcıları.
// FutureProvider: veri yüklenirken / hata olunca / gelince ekranı otomatik günceller.

final upcomingMatchesProvider = FutureProvider<List<Match>>(
  (ref) => ref.watch(futRepositoryProvider).getUpcomingMatches(),
);

final liveAndRecentMatchesProvider = FutureProvider<List<Match>>(
  (ref) => ref.watch(futRepositoryProvider).getLiveAndRecentMatches(),
);

final matchHistoryProvider = FutureProvider<List<Match>>(
  (ref) => ref.watch(futRepositoryProvider).getMatchHistory(),
);

final rosterProvider = FutureProvider<List<Person>>(
  (ref) => ref.watch(futRepositoryProvider).getRoster(),
);

/// `.family`: parametre alan sağlayıcı — her kişi id'si için ayrı sonuç.
final personProvider = FutureProvider.family<Person?, String>(
  (ref, id) => ref.watch(futRepositoryProvider).getPerson(id),
);
