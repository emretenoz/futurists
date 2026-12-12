/**
 * FUT'un kadroları ve Liquipedia'daki karşılıkları.
 *
 * `game` uygulamadaki Game.id ile AYNI olmalı (lib/data/models/game.dart);
 * Firestore'daki `game` alanına ve bildirim konularına yazılır.
 *
 * !!! DOĞRULANMADI !!!
 * - `wiki`: Liquipedia'nın oyun wiki'sinin adresteki adı (liquipedia.net/<wiki>).
 *   EA FC wiki'sinin adı özellikle belirsiz ("fifa" olabilir).
 * - `teamName`: maç kayıtlarında geçen takım adı; `teamPage`: takım sayfası.
 *   Kadın MLBB takımı Liquipedia'da ayrı bir adla geçiyor olabilir.
 * API anahtarı gelince her birini Liquipedia'daki gerçek sayfayla karşılaştır.
 * Bunlar gizli değil; kodda durmaları sorun değil.
 */
export interface Squad {
  game: string;
  label: string;
  wiki: string;
  teamName: string;
  teamPage: string;
  /** Bildirimde FUT tarafının adı (varsayılan "FUT"). */
  futName?: string;
  /** Fortnite / PUBG Mobile: rakip yok, turnuva sıralaması var. */
  battleRoyale?: boolean;
}

export const SQUADS: Squad[] = [
  { game: 'valorant', label: 'Valorant', wiki: 'valorant', teamName: 'FUT Esports', teamPage: 'FUT_Esports' },
  { game: 'cs2', label: 'CS2', wiki: 'counterstrike', teamName: 'FUT Esports', teamPage: 'FUT_Esports' },
  { game: 'mlbb', label: 'MLBB', wiki: 'mobilelegends', teamName: 'FUT Esports', teamPage: 'FUT_Esports' },
  {
    game: 'mlbb-kadin',
    label: 'MLBB Kadın',
    wiki: 'mobilelegends',
    teamName: 'FUT Esports Female',
    teamPage: 'FUT_Esports_Female',
  },
  { game: 'rocket-league', label: 'Rocket League', wiki: 'rocketleague', teamName: 'FUT Esports', teamPage: 'FUT_Esports' },
  {
    game: 'fortnite',
    label: 'Fortnite',
    wiki: 'fortnite',
    teamName: 'FUT Esports',
    teamPage: 'FUT_Esports',
    battleRoyale: true,
  },
  { game: 'brawl-stars', label: 'Brawl Stars', wiki: 'brawlstars', teamName: 'FUT Esports', teamPage: 'FUT_Esports' },
  {
    game: 'brawl-stars-freezone',
    label: 'Brawl Stars (FUT Freezone)',
    wiki: 'brawlstars',
    teamName: 'FUT Freezone',
    teamPage: 'FUT_Freezone',
    futName: 'FUT Freezone',
  },
  {
    game: 'pubg-mobile',
    label: 'PUBG Mobile',
    wiki: 'pubgmobile',
    teamName: 'FUT Esports',
    teamPage: 'FUT_Esports',
    battleRoyale: true,
  },
  { game: 'ea-fc', label: 'EA FC', wiki: 'fifa', teamName: 'FUT Esports', teamPage: 'FUT_Esports' },
];

export const squadLabel = (game: string): string => SQUADS.find((s) => s.game === game)?.label ?? game;
export const squadFutName = (game: string): string => SQUADS.find((s) => s.game === game)?.futName ?? 'FUT';
