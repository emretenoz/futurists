import 'game.dart';

/// Bir maçın durumu.
enum MatchStatus { upcoming, live, finished }

/// Tek bir haritanın sonucu (ör. Ascent 13-9).
class MapResult {
  const MapResult({
    required this.mapName,
    required this.futScore,
    required this.opponentScore,
    this.isFinished = true,
  });

  final String mapName;
  final int futScore;
  final int opponentScore;

  /// Harita hâlâ oynanıyorsa false.
  final bool isFinished;

  bool get futWon => isFinished && futScore > opponentScore;
}

/// Battle royale (Fortnite, PUBG Mobile) turnuva sonucu: rakip yok, sıralama var.
class BattleRoyaleResult {
  const BattleRoyaleResult({this.placement, this.teamCount, this.points});

  /// Kaçıncı oldu (1 = birinci). Henüz bitmediyse null.
  final int? placement;

  /// Kaç takım katıldı.
  final int? teamCount;
  final int? points;
}

/// FUT'un oynadığı / oynayacağı bir maç. Battle royale oyunlarında
/// bir turnuva günü/aşaması ([br] dolu, [opponent] boş).
class Match {
  const Match({
    required this.id,
    required this.game,
    this.opponent = '',
    required this.tournament,
    required this.startTime,
    required this.status,
    this.bestOf = 3,
    this.maps = const [],
    this.br,
  });

  final String id;
  final Game game;
  final String opponent;
  final String tournament;

  /// Her zaman UTC olarak saklanır; ekranda Türkiye saatine çevrilir.
  final DateTime startTime;
  final MatchStatus status;

  /// Bo1, Bo3, Bo5...
  final int bestOf;
  final List<MapResult> maps;
  final BattleRoyaleResult? br;

  bool get isBattleRoyale => game.battleRoyale;

  /// Seri skoru: kazanılan harita sayıları (ör. 2-1).
  int get futMapWins => maps.where((m) => m.isFinished && m.futScore > m.opponentScore).length;
  int get opponentMapWins =>
      maps.where((m) => m.isFinished && m.opponentScore > m.futScore).length;

  bool get futWon => status == MatchStatus.finished && futMapWins > opponentMapWins;
}
