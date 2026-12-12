import '../models/game.dart';
import '../models/match.dart';
import '../models/person.dart';
import 'fut_repository.dart';

/// Sahte (mock) veri. Takım ve kişi adları UYDURMADIR; gerçek veri
/// Liquipedia → Firestore üzerinden gelecek.
///
/// Tarihler "şimdi"ye göre hesaplanır, böylece uygulamayı ne zaman
/// açarsan aç takvimde yaklaşan maç, skorlarda canlı maç görürsün.
class MockFutRepository implements FutRepository {
  MockFutRepository() : _now = DateTime.now().toUtc();

  final DateTime _now;

  /// Gerçek bir ağ isteğini taklit etmek için küçük bir gecikme.
  Future<T> _delay<T>(T value) =>
      Future.delayed(const Duration(milliseconds: 400), () => value);

  DateTime _in(int hours) => _now.add(Duration(hours: hours));

  static const _valMaps = ['Ascent', 'Lotus', 'Bind', 'Haven', 'Sunset', 'Split', 'Icebox', 'Pearl', 'Abyss'];
  static const _csMaps = ['Mirage', 'Inferno', 'Nuke', 'Ancient', 'Anubis', 'Dust2', 'Train'];

  /// Bir oyunun sahte haritası/oyunu. Valorant ve CS2'de harita adı, diğerlerinde "Oyun N".
  static MapResult _map(Game g, int i, int fut, int opp, {bool finished = true}) => MapResult(
        mapName: switch (g) {
          Game.valorant => _valMaps[i % _valMaps.length],
          Game.cs2 => _csMaps[i % _csMaps.length],
          _ => 'Oyun ${i + 1}',
        },
        futScore: fut,
        opponentScore: opp,
        isFinished: finished,
      );

  late final List<Match> _matches = [
    // --- Valorant ---
    Match(id: 'val1', game: Game.valorant, opponent: 'Örnek Takım A', tournament: 'Örnek Lig 2027 — Aşama 1',
        startTime: _in(27), status: MatchStatus.upcoming),
    Match(id: 'val2', game: Game.valorant, opponent: 'Örnek Takım B', tournament: 'Örnek Lig 2027 — Aşama 1',
        startTime: _in(24 * 4 + 5), status: MatchStatus.upcoming),
    Match(id: 'val3', game: Game.valorant, opponent: 'Örnek Takım D', tournament: 'Örnek Lig 2027 — Aşama 1',
        startTime: _in(-1), status: MatchStatus.live, maps: [
          _map(Game.valorant, 0, 13, 10),
          _map(Game.valorant, 1, 7, 9, finished: false),
        ]),
    Match(id: 'val4', game: Game.valorant, opponent: 'Örnek Takım E', tournament: 'Örnek Lig 2027 — Aşama 1',
        startTime: _in(-48), status: MatchStatus.finished, maps: [
          _map(Game.valorant, 2, 13, 8),
          _map(Game.valorant, 3, 11, 13),
          _map(Game.valorant, 4, 13, 6),
        ]),
    Match(id: 'val5', game: Game.valorant, opponent: 'Örnek Takım B', tournament: 'Örnek Şampiyona 2026',
        startTime: DateTime.utc(2026, 9, 14, 16), status: MatchStatus.finished, maps: [
          _map(Game.valorant, 0, 13, 11),
          _map(Game.valorant, 7, 14, 12),
        ]),
    Match(id: 'val6', game: Game.valorant, opponent: 'Örnek Takım A', tournament: 'Örnek Kupa 2025',
        startTime: DateTime.utc(2025, 11, 2, 17), status: MatchStatus.finished, maps: [
          _map(Game.valorant, 1, 8, 13),
          _map(Game.valorant, 2, 13, 9),
          _map(Game.valorant, 3, 13, 11),
        ]),

    // --- CS2 ---
    Match(id: 'cs1', game: Game.cs2, opponent: 'Örnek Klan K', tournament: 'Örnek CS Ligi 2027',
        startTime: _in(30), status: MatchStatus.upcoming),
    Match(id: 'cs2', game: Game.cs2, opponent: 'Örnek Klan L', tournament: 'Örnek CS Ligi 2027',
        startTime: _in(-30), status: MatchStatus.finished, maps: [
          _map(Game.cs2, 0, 13, 7),
          _map(Game.cs2, 1, 13, 11),
        ]),
    Match(id: 'cs3', game: Game.cs2, opponent: 'Örnek Klan M', tournament: 'Örnek CS Kupası 2026',
        startTime: DateTime.utc(2026, 10, 3, 15), status: MatchStatus.finished, maps: [
          _map(Game.cs2, 2, 10, 13),
          _map(Game.cs2, 3, 13, 9),
          _map(Game.cs2, 4, 8, 13),
        ]),

    // --- MLBB erkek / kadın ---
    Match(id: 'ml1', game: Game.mlbbMen, opponent: 'Örnek Ekip P', tournament: 'Örnek MLBB Ligi 2027',
        startTime: _in(52), status: MatchStatus.upcoming),
    Match(id: 'ml2', game: Game.mlbbMen, opponent: 'Örnek Ekip R', tournament: 'Örnek MLBB Ligi 2027',
        startTime: _in(-72), status: MatchStatus.finished, maps: [
          _map(Game.mlbbMen, 0, 1, 0),
          _map(Game.mlbbMen, 1, 0, 1),
          _map(Game.mlbbMen, 2, 1, 0),
        ]),
    Match(id: 'mw1', game: Game.mlbbWomen, opponent: 'Örnek Ekip S', tournament: 'Örnek MLBB Kadın Ligi 2027',
        startTime: _in(28), status: MatchStatus.upcoming),
    Match(id: 'mw2', game: Game.mlbbWomen, opponent: 'Örnek Ekip T', tournament: 'Örnek MLBB Kadın Ligi 2027',
        startTime: _in(-100), status: MatchStatus.finished, maps: [
          _map(Game.mlbbWomen, 0, 1, 0),
          _map(Game.mlbbWomen, 1, 1, 0),
        ]),

    // --- Rocket League ---
    Match(id: 'rl1', game: Game.rocketLeague, opponent: 'Örnek Takım U', tournament: 'Örnek RL Serisi 2027',
        startTime: _in(24 * 6), status: MatchStatus.upcoming, bestOf: 5),
    Match(id: 'rl2', game: Game.rocketLeague, opponent: 'Örnek Takım V', tournament: 'Örnek RL Serisi 2027',
        startTime: _in(-120), status: MatchStatus.finished, bestOf: 5, maps: [
          _map(Game.rocketLeague, 0, 3, 1),
          _map(Game.rocketLeague, 1, 2, 4),
          _map(Game.rocketLeague, 2, 1, 0),
          _map(Game.rocketLeague, 3, 5, 2),
        ]),

    // --- Brawl Stars ---
    Match(id: 'bs1', game: Game.brawlStars, opponent: 'Örnek Takım Y', tournament: 'Örnek Brawl Kupası 2027',
        startTime: _in(-26), status: MatchStatus.finished, maps: [
          _map(Game.brawlStars, 0, 1, 0),
          _map(Game.brawlStars, 1, 0, 1),
          _map(Game.brawlStars, 2, 0, 1),
        ]),

    // --- Brawl Stars: FUT Freezone ---
    Match(id: 'fz1', game: Game.brawlStarsFreezone, opponent: 'Örnek Takım Z', tournament: 'Örnek Brawl Kupası 2027',
        startTime: _in(32), status: MatchStatus.upcoming),
    Match(id: 'fz2', game: Game.brawlStarsFreezone, opponent: 'Örnek Takım Y', tournament: 'Örnek Brawl Kupası 2027',
        startTime: _in(-75), status: MatchStatus.finished, maps: [
          _map(Game.brawlStarsFreezone, 0, 1, 0),
          _map(Game.brawlStarsFreezone, 1, 1, 0),
        ]),

    // --- EA FC (bire bir) ---
    Match(id: 'fc1', game: Game.eaFc, opponent: 'ÖrnekOyuncu9', tournament: 'Örnek FC Ligi 2027',
        startTime: _in(5), status: MatchStatus.upcoming, bestOf: 2),
    Match(id: 'fc2', game: Game.eaFc, opponent: 'ÖrnekOyuncu4', tournament: 'Örnek FC Ligi 2027',
        startTime: _in(-50), status: MatchStatus.finished, bestOf: 2, maps: [
          _map(Game.eaFc, 0, 2, 1),
          _map(Game.eaFc, 1, 3, 3),
        ]),

    // --- Battle royale: turnuva günleri ve sıralama ---
    Match(id: 'fn1', game: Game.fortnite, tournament: 'Örnek Fortnite Kupası — 2. Gün',
        startTime: _in(8), status: MatchStatus.upcoming,
        br: const BattleRoyaleResult(teamCount: 50)),
    Match(id: 'fn2', game: Game.fortnite, tournament: 'Örnek Fortnite Kupası — 1. Gün',
        startTime: _in(-16), status: MatchStatus.finished,
        br: const BattleRoyaleResult(placement: 3, teamCount: 50, points: 214)),
    Match(id: 'pb1', game: Game.pubgMobile, tournament: 'Örnek PUBG Mobile Ligi — 3. Hafta',
        startTime: _in(-2), status: MatchStatus.live,
        br: const BattleRoyaleResult(teamCount: 16, points: 47)),
    Match(id: 'pb2', game: Game.pubgMobile, tournament: 'Örnek PUBG Mobile Ligi — 2. Hafta',
        startTime: _in(-24 * 6), status: MatchStatus.finished,
        br: const BattleRoyaleResult(placement: 7, teamCount: 16, points: 88)),
  ];

  /// Her kadro için sahte oyuncular. Pozisyon adları oyunun kendi terimleri.
  static const _positions = {
    Game.valorant: ['Düellocu', 'Kontrolcü', 'Öncü', 'Gözcü', 'Esnek'],
    Game.cs2: ['Kaptan', 'AWPer', 'Rifler', 'Rifler', 'Destek'],
    Game.mlbbMen: ['Gold Lane', 'EXP Lane', 'Jungle', 'Mid Lane', 'Roam'],
    Game.mlbbWomen: ['Gold Lane', 'EXP Lane', 'Jungle', 'Mid Lane', 'Roam'],
    Game.rocketLeague: ['Oyuncu', 'Oyuncu', 'Oyuncu'],
    Game.fortnite: ['Oyuncu', 'Oyuncu', 'Oyuncu'],
    Game.brawlStars: ['Oyuncu', 'Oyuncu', 'Oyuncu'],
    Game.brawlStarsFreezone: ['Oyuncu', 'Oyuncu', 'Oyuncu'],
    Game.pubgMobile: ['Kaptan', 'Hücum', 'Keskin Nişancı', 'Destek'],
    Game.eaFc: ['Oyuncu', 'Oyuncu'],
  };

  /// Sahte takma adlar için oyun kısaltması (VAL-Oyuncu1 gibi).
  static const _prefix = {
    Game.valorant: 'VAL', Game.cs2: 'CS', Game.mlbbMen: 'ML', Game.mlbbWomen: 'MLK',
    Game.rocketLeague: 'RL', Game.fortnite: 'FN', Game.brawlStars: 'BS', Game.brawlStarsFreezone: 'FZ', Game.pubgMobile: 'PM', Game.eaFc: 'FC',
  };

  static final List<Person> _roster = [
    for (final g in Game.values) ...[
      for (final (i, pos) in _positions[g]!.indexed)
        Person(
          id: '${g.id}-p${i + 1}',
          game: g,
          nickname: '${_prefix[g]}-Oyuncu${i + 1}',
          realName: 'Örnek İsim ${i + 1}',
          role: PersonRole.player,
          position: pos,
          country: 'Türkiye',
          bio: g == Game.valorant && i == 0 ? 'Sahte profil. Gerçek bilgiler Liquipedia\'dan gelecek.' : null,
          socials: i == 0
              ? const [
                  SocialLink(platform: 'X', url: 'https://x.com/'),
                  SocialLink(platform: 'Twitch', url: 'https://twitch.tv/'),
                ]
              : const [],
        ),
      if (_positions[g]!.length >= 4)
        Person(
          id: '${g.id}-c1',
          game: g,
          nickname: '${_prefix[g]}-Koç',
          realName: 'Örnek Koç',
          role: PersonRole.coach,
          position: 'Baş Koç',
          country: 'Türkiye',
        ),
    ],
    const Person(
      id: 't1',
      nickname: 'Talent1',
      realName: 'Örnek Yayıncı',
      role: PersonRole.talent,
      position: 'İçerik Üreticisi',
      socials: [
        SocialLink(platform: 'YouTube', url: 'https://youtube.com/'),
        SocialLink(platform: 'Instagram', url: 'https://instagram.com/'),
      ],
    ),
  ];

  bool _of(Game? game, Game? g) => game == null || g == game;

  @override
  Stream<List<Match>> watchUpcomingMatches({Game? game}) => Stream.fromFuture(_delay(
        _matches.where((m) => _of(game, m.game) && m.status == MatchStatus.upcoming).toList()
          ..sort((a, b) => a.startTime.compareTo(b.startTime)),
      ));

  @override
  Stream<List<Match>> watchLiveAndRecentMatches({Game? game}) {
    final weekAgo = _now.subtract(const Duration(days: 7));
    final result = _matches
        .where((m) =>
            _of(game, m.game) &&
            (m.status == MatchStatus.live ||
                (m.status == MatchStatus.finished && m.startTime.isAfter(weekAgo))))
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
    return Stream.fromFuture(_delay(result));
  }

  @override
  Stream<List<Match>> watchMatchHistory({Game? game}) => Stream.fromFuture(_delay(
        _matches.where((m) => _of(game, m.game) && m.status == MatchStatus.finished).toList()
          ..sort((a, b) => b.startTime.compareTo(a.startTime)),
      ));

  @override
  Stream<List<Person>> watchRoster({Game? game}) =>
      Stream.fromFuture(_delay(_roster.where((p) => p.game == null || _of(game, p.game)).toList()));

  @override
  Stream<Match?> watchMatch(String id) =>
      Stream.fromFuture(_delay(_matches.where((m) => m.id == id).firstOrNull));

  @override
  Stream<Person?> watchPerson(String id) =>
      Stream.fromFuture(_delay(_roster.where((p) => p.id == id).firstOrNull));
}
