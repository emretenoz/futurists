import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/game.dart';
import '../models/match.dart';
import '../models/person.dart';
import 'fut_repository.dart';

/// Gerçek veri: Cloud Function'ın Firestore'a yazdığı belgeleri okur.
/// Şema: docs/FIRESTORE_SEMA.md
///
/// Firestore Android'de çevrimdışı önbelleği varsayılan olarak açık tutar:
/// internet yokken son görülen veri gösterilir.
class FirestoreFutRepository implements FutRepository {
  FirestoreFutRepository(this._db);

  final FirebaseFirestore _db;

  /// Oyun seçiliyse sadece o oyunun maçları (indeks: game + status + startTime).
  Query<Map<String, dynamic>> _matches(Game? game) {
    final all = _db.collection('matches');
    return game == null ? all : all.where('game', isEqualTo: game.id);
  }

  @override
  Stream<List<Match>> watchUpcomingMatches({Game? game}) => _matches(game)
      .where('status', isEqualTo: 'upcoming')
      .orderBy('startTime')
      .limit(60)
      .snapshots()
      .map(_toMatches);

  @override
  Stream<List<Match>> watchLiveAndRecentMatches({Game? game}) {
    final weekAgo = DateTime.now().toUtc().subtract(const Duration(days: 7));
    return _matches(game)
        .where('startTime', isGreaterThan: Timestamp.fromDate(weekAgo))
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snap) => _toMatches(snap).where((m) => m.status != MatchStatus.upcoming).toList());
  }

  @override
  Stream<List<Match>> watchMatchHistory({Game? game}) => _matches(game)
      .where('status', isEqualTo: 'finished')
      .orderBy('startTime', descending: true)
      .limit(game == null ? 400 : 200)
      .snapshots()
      .map(_toMatches);

  @override
  Stream<List<Person>> watchRoster({Game? game}) => _db
      .collection('people')
      .orderBy('order')
      .snapshots()
      // Kadro küçük (birkaç düzine kişi): hepsini alıp burada süzmek indeksten basit.
      .map((snap) => snap.docs
          .map((d) => _toPerson(d.id, d.data()))
          .where((p) => game == null || p.game == null || p.game == game)
          .toList());

  @override
  Stream<Person?> watchPerson(String id) => _db
      .collection('people')
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? _toPerson(d.id, d.data()!) : null);

  @override
  Stream<Match?> watchMatch(String id) => _db
      .collection('matches')
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? _toMatch(d.id, d.data()!) : null);

  // --- Belge → model dönüşümleri ---

  List<Match> _toMatches(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => _toMatch(d.id, d.data())).toList();

  static Match _toMatch(String id, Map<String, dynamic> d) {
    final maps = (d['maps'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((m) => MapResult(
              mapName: m['mapName'] as String? ?? '?',
              futScore: (m['futScore'] as num?)?.toInt() ?? 0,
              opponentScore: (m['opponentScore'] as num?)?.toInt() ?? 0,
              isFinished: m['isFinished'] as bool? ?? true,
            ))
        .toList();

    final game = Game.fromId(d['game'] as String?) ?? Game.valorant;
    final br = d['br'] as Map<String, dynamic>?;
    int? n(Object? v) => (v as num?)?.toInt();

    return Match(
      id: id,
      game: game,
      opponent: d['opponent'] as String? ?? (game.battleRoyale ? '' : 'TBD'),
      tournament: d['tournament'] as String? ?? '',
      startTime: (d['startTime'] as Timestamp?)?.toDate().toUtc() ?? DateTime.utc(1970),
      status: switch (d['status']) {
        'live' => MatchStatus.live,
        'finished' => MatchStatus.finished,
        _ => MatchStatus.upcoming,
      },
      bestOf: (d['bestOf'] as num?)?.toInt() ?? 1,
      maps: maps,
      br: br == null
          ? null
          : BattleRoyaleResult(placement: n(br['placement']), teamCount: n(br['teamCount']), points: n(br['points'])),
    );
  }

  static Person _toPerson(String id, Map<String, dynamic> d) => Person(
        id: id,
        nickname: d['nickname'] as String? ?? '?',
        game: Game.fromId(d['game'] as String?),
        role: switch (d['role']) {
          'coach' => PersonRole.coach,
          'talent' => PersonRole.talent,
          _ => PersonRole.player,
        },
        realName: d['realName'] as String?,
        position: d['position'] as String?,
        country: d['country'] as String?,
        bio: d['bio'] as String?,
        socials: (d['socials'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map((s) => SocialLink(platform: s['platform'] as String? ?? '', url: s['url'] as String? ?? ''))
            .where((s) => s.url.startsWith('https://'))
            .toList(),
      );
}
