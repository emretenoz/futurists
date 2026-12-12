/// FUT'un kadro çıkardığı oyunlar. MLBB'de erkek ve kadın takımı ayrı.
///
/// [id] Firestore'da `game` alanına ve bildirim konularına yazılır;
/// backend'deki functions/src/squads.ts ile AYNI olmalı.
enum Game {
  valorant('valorant', 'Valorant', 'VALORANT'),
  cs2('cs2', 'Counter-Strike 2', 'CS2'),
  mlbbMen('mlbb', 'MLBB Erkek', 'MLBB'),
  mlbbWomen('mlbb-kadin', 'MLBB Kadın', 'MLBB KADIN'),
  rocketLeague('rocket-league', 'Rocket League', 'ROCKET LEAGUE'),
  fortnite('fortnite', 'Fortnite', 'FORTNITE', battleRoyale: true),
  brawlStars('brawl-stars', 'Brawl Stars', 'BRAWL STARS', perGameScore: false),
  pubgMobile('pubg-mobile', 'PUBG Mobile', 'PUBG MOBILE', battleRoyale: true),
  eaFc('ea-fc', 'EA FC', 'EA FC');

  const Game(this.id, this.label, this.tag, {this.battleRoyale = false, this.perGameScore = true});

  final String id;

  /// Ekranda tam ad (ör. Ayarlar).
  final String label;

  /// Şeritte ve maç satırında kısa, büyük harfli etiket.
  final String tag;

  /// Battle royale: rakip yok; turnuvada sıralama ve puan var.
  final bool battleRoyale;

  /// Haritanın/oyunun kendi skoru anlamlı mı (13–9, 3–1)? Değilse sadece
  /// kazanıldı/kaybedildi gösterilir.
  final bool perGameScore;

  /// Harita/oyun için birim adı: Valorant ve CS2'de "harita".
  bool get hasMaps => this == valorant || this == cs2;

  static Game? fromId(String? id) {
    for (final g in values) {
      if (g.id == id) return g;
    }
    return null;
  }
}
