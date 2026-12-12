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

/// FUT'un oynadığı / oynayacağı bir maç.
class Match {
  const Match({
    required this.id,
    required this.opponent,
    required this.tournament,
    required this.startTime,
    required this.status,
    this.bestOf = 3,
    this.maps = const [],
  });

  final String id;
  final String opponent;
  final String tournament;

  /// Her zaman UTC olarak saklanır; ekranda Türkiye saatine çevrilir.
  final DateTime startTime;
  final MatchStatus status;

  /// Bo1, Bo3, Bo5...
  final int bestOf;
  final List<MapResult> maps;

  /// Seri skoru: kazanılan harita sayıları (ör. 2-1).
  int get futMapWins => maps.where((m) => m.isFinished && m.futScore > m.opponentScore).length;
  int get opponentMapWins =>
      maps.where((m) => m.isFinished && m.opponentScore > m.futScore).length;

  bool get futWon => status == MatchStatus.finished && futMapWins > opponentMapWins;
}
