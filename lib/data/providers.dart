import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/config.dart';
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

final upcomingMatchesProvider = StreamProvider<List<Match>>(
  (ref) => ref.watch(futRepositoryProvider).watchUpcomingMatches(),
);

final liveAndRecentMatchesProvider = StreamProvider<List<Match>>(
  (ref) => ref.watch(futRepositoryProvider).watchLiveAndRecentMatches(),
);

final matchHistoryProvider = StreamProvider<List<Match>>(
  (ref) => ref.watch(futRepositoryProvider).watchMatchHistory(),
);

final rosterProvider = StreamProvider<List<Person>>(
  (ref) => ref.watch(futRepositoryProvider).watchRoster(),
);

/// `.family`: parametre alan sağlayıcı — her kişi id'si için ayrı sonuç.
final personProvider = StreamProvider.family<Person?, String>(
  (ref, id) => ref.watch(futRepositoryProvider).watchPerson(id),
);
