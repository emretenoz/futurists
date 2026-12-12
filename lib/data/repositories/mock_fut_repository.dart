import '../models/match.dart';
import '../models/person.dart';
import 'fut_repository.dart';

/// Sahte (mock) veri. Takım ve kişi adları UYDURMADIR; gerçek veri
/// Aşama 3'te Liquipedia → Firestore üzerinden gelecek.
///
/// Tarihler "şimdi"ye göre hesaplanır, böylece uygulamayı ne zaman
/// açarsan aç takvimde yaklaşan maç, skorlarda canlı maç görürsün.
class MockFutRepository implements FutRepository {
  MockFutRepository() : _now = DateTime.now().toUtc();

  final DateTime _now;

  /// Gerçek bir ağ isteğini taklit etmek için küçük bir gecikme.
  Future<T> _delay<T>(T value) =>
      Future.delayed(const Duration(milliseconds: 400), () => value);

  late final List<Match> _matches = [
    // --- Yaklaşan ---
    Match(
      id: 'm1',
      opponent: 'Örnek Takım A',
      tournament: 'Örnek Lig 2027 — Aşama 1',
      startTime: _now.add(const Duration(days: 1, hours: 3)),
      status: MatchStatus.upcoming,
    ),
    Match(
      id: 'm2',
      opponent: 'Örnek Takım B',
      tournament: 'Örnek Lig 2027 — Aşama 1',
      startTime: _now.add(const Duration(days: 3, hours: 5)),
      status: MatchStatus.upcoming,
    ),
    Match(
      id: 'm3',
      opponent: 'Örnek Takım C',
      tournament: 'Örnek Kupa 2027',
      startTime: _now.add(const Duration(days: 8)),
      status: MatchStatus.upcoming,
      bestOf: 5,
    ),
    // --- Canlı ---
    Match(
      id: 'm4',
      opponent: 'Örnek Takım D',
      tournament: 'Örnek Lig 2027 — Aşama 1',
      startTime: _now.subtract(const Duration(minutes: 70)),
      status: MatchStatus.live,
      maps: const [
        MapResult(mapName: 'Ascent', futScore: 13, opponentScore: 10),
        MapResult(mapName: 'Lotus', futScore: 7, opponentScore: 9, isFinished: false),
      ],
    ),
    // --- Bitmiş ---
    Match(
      id: 'm5',
      opponent: 'Örnek Takım E',
      tournament: 'Örnek Lig 2027 — Aşama 1',
      startTime: _now.subtract(const Duration(days: 2)),
      status: MatchStatus.finished,
      maps: const [
        MapResult(mapName: 'Bind', futScore: 13, opponentScore: 8),
        MapResult(mapName: 'Haven', futScore: 11, opponentScore: 13),
        MapResult(mapName: 'Sunset', futScore: 13, opponentScore: 6),
      ],
    ),
    Match(
      id: 'm6',
      opponent: 'Örnek Takım F',
      tournament: 'Örnek Lig 2027 — Aşama 1',
      startTime: _now.subtract(const Duration(days: 6)),
      status: MatchStatus.finished,
      maps: const [
        MapResult(mapName: 'Split', futScore: 9, opponentScore: 13),
        MapResult(mapName: 'Icebox', futScore: 10, opponentScore: 13),
      ],
    ),
    Match(
      id: 'm7',
      opponent: 'Örnek Takım B',
      tournament: 'Örnek Şampiyona 2026',
      startTime: DateTime.utc(2026, 9, 14, 16),
      status: MatchStatus.finished,
      maps: const [
        MapResult(mapName: 'Ascent', futScore: 13, opponentScore: 11),
        MapResult(mapName: 'Pearl', futScore: 14, opponentScore: 12),
      ],
    ),
    Match(
      id: 'm8',
      opponent: 'Örnek Takım G',
      tournament: 'Örnek Şampiyona 2026',
      startTime: DateTime.utc(2026, 9, 10, 18),
      status: MatchStatus.finished,
      bestOf: 1,
      maps: const [
        MapResult(mapName: 'Abyss', futScore: 13, opponentScore: 5),
      ],
    ),
    Match(
      id: 'm9',
      opponent: 'Örnek Takım A',
      tournament: 'Örnek Kupa 2025',
      startTime: DateTime.utc(2025, 11, 2, 17),
      status: MatchStatus.finished,
      maps: const [
        MapResult(mapName: 'Lotus', futScore: 8, opponentScore: 13),
        MapResult(mapName: 'Bind', futScore: 13, opponentScore: 9),
        MapResult(mapName: 'Haven', futScore: 13, opponentScore: 11),
      ],
    ),
  ];

  static const _roster = [
    Person(
      id: 'p1',
      nickname: 'Oyuncu1',
      realName: 'Örnek İsim 1',
      role: PersonRole.player,
      position: 'Düellocu',
      country: 'Türkiye',
      bio: 'Sahte profil. Gerçek bilgiler Aşama 3\'te gelecek.',
      socials: [
        SocialLink(platform: 'X', url: 'https://x.com/'),
        SocialLink(platform: 'Twitch', url: 'https://twitch.tv/'),
      ],
    ),
    Person(
      id: 'p2',
      nickname: 'Oyuncu2',
      realName: 'Örnek İsim 2',
      role: PersonRole.player,
      position: 'Kontrolcü',
      country: 'Türkiye',
      socials: [SocialLink(platform: 'X', url: 'https://x.com/')],
    ),
    Person(
      id: 'p3',
      nickname: 'Oyuncu3',
      realName: 'Örnek İsim 3',
      role: PersonRole.player,
      position: 'Öncü',
      country: 'Türkiye',
    ),
    Person(
      id: 'p4',
      nickname: 'Oyuncu4',
      realName: 'Örnek İsim 4',
      role: PersonRole.player,
      position: 'Gözcü',
      country: 'Türkiye',
    ),
    Person(
      id: 'p5',
      nickname: 'Oyuncu5',
      realName: 'Örnek İsim 5',
      role: PersonRole.player,
      position: 'Esnek',
      country: 'Türkiye',
    ),
    Person(
      id: 'c1',
      nickname: 'Koç1',
      realName: 'Örnek Koç',
      role: PersonRole.coach,
      position: 'Baş Koç',
      country: 'Türkiye',
    ),
    Person(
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

  @override
  Stream<List<Match>> watchUpcomingMatches() => Stream.fromFuture(_delay(
        _matches.where((m) => m.status == MatchStatus.upcoming).toList()
          ..sort((a, b) => a.startTime.compareTo(b.startTime)),
      ));

  @override
  Stream<List<Match>> watchLiveAndRecentMatches() {
    final weekAgo = _now.subtract(const Duration(days: 7));
    final result = _matches
        .where((m) =>
            m.status == MatchStatus.live ||
            (m.status == MatchStatus.finished && m.startTime.isAfter(weekAgo)))
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
    return Stream.fromFuture(_delay(result));
  }

  @override
  Stream<List<Match>> watchMatchHistory() => Stream.fromFuture(_delay(
        _matches.where((m) => m.status == MatchStatus.finished).toList()
          ..sort((a, b) => b.startTime.compareTo(a.startTime)),
      ));

  @override
  Stream<List<Person>> watchRoster() => Stream.fromFuture(_delay(_roster));

  @override
  Stream<Person?> watchPerson(String id) =>
      Stream.fromFuture(_delay(_roster.where((p) => p.id == id).firstOrNull));
}
