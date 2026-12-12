import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/config.dart';
import 'models/game.dart';
import 'models/match.dart';
import 'models/person.dart';
import 'repositories/firestore_fut_repository.dart';
import 'repositories/fut_repository.dart';
import 'repositories/mock_fut_repository.dart';

/// Hangi veri kaynağının kullanılacağını belirleyen tek yer.
/// `--dart-define=USE_FIREBASE=true` ile çalıştırınca Firestore, yoksa sahte veri.
final futRepositoryProvider = Provider<FutRepository>(
  (ref) => kUseFirebase ? FirestoreFutRepository(FirebaseFirestore.instance) : MockFutRepository(),
);

// Ekranların izlediği (watch) veri sağlayıcıları.
// StreamProvider: veri yüklenirken / hata olunca / gelince / Firestore'da
// değişince ekranı otomatik günceller.

// `.family`: parametre alan sağlayıcı. Parametre seçili oyun (null = tümü);
// her oyun için ayrı sonuç tutulur, şeritte geri dönünce tekrar yüklenmez.

final upcomingMatchesProvider = StreamProvider.family<List<Match>, Game?>(
  (ref, game) => ref.watch(futRepositoryProvider).watchUpcomingMatches(game: game),
);

final liveAndRecentMatchesProvider = StreamProvider.family<List<Match>, Game?>(
  (ref, game) => ref.watch(futRepositoryProvider).watchLiveAndRecentMatches(game: game),
);

final matchHistoryProvider = StreamProvider.family<List<Match>, Game?>(
  (ref, game) => ref.watch(futRepositoryProvider).watchMatchHistory(game: game),
);

final rosterProvider = StreamProvider.family<List<Person>, Game?>(
  (ref, game) => ref.watch(futRepositoryProvider).watchRoster(game: game),
);

final matchProvider = StreamProvider.family<Match?, String>(
  (ref, id) => ref.watch(futRepositoryProvider).watchMatch(id),
);

/// Her kişi id'si için ayrı sonuç.
final personProvider = StreamProvider.family<Person?, String>(
  (ref, id) => ref.watch(futRepositoryProvider).watchPerson(id),
);
