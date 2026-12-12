/**
 * Liquipedia kayıtlarını Firestore belgelerine çeviren saf fonksiyonlar.
 * Ağ ya da Firestore'a dokunmazlar; bu yüzden birim testle denenebilirler.
 *
 * Alan adları Liquipedia/Lua-Modules deposundaki
 * lua/definitions/liquipedia_db.lua tanımlarından alındı (match2,
 * match2opponent, match2game, squadplayer). REST yanıtı farklıysa
 * burada düzelt; mapping.test.ts hangi biçimin beklendiğini gösterir.
 */

export type MatchStatus = 'upcoming' | 'live' | 'finished';

export interface MapDoc {
  mapName: string;
  futScore: number;
  opponentScore: number;
  isFinished: boolean;
}

export interface MatchDoc {
  id: string;
  opponent: string;
  tournament: string;
  startTime: Date;
  status: MatchStatus;
  bestOf: number;
  maps: MapDoc[];
  futMapWins: number;
  opponentMapWins: number;
}

export interface PersonDoc {
  id: string;
  nickname: string;
  realName: string | null;
  role: 'player' | 'coach';
  position: string | null;
  country: string | null;
  order: number;
}

type Rec = Record<string, unknown>;

const str = (v: unknown): string => (typeof v === 'string' ? v : v == null ? '' : String(v));
const num = (v: unknown): number => {
  const n = typeof v === 'number' ? v : Number(v);
  return Number.isFinite(n) ? n : 0;
};
const arr = (v: unknown): Rec[] => (Array.isArray(v) ? (v as Rec[]) : []);

/** Firestore belge kimliği "/" içeremez. */
export const safeId = (raw: string): string => raw.replace(/[/\\#?[\]]/g, '_');

/**
 * LPDB tarihi "2026-12-13 18:00:00" biçiminde. Liquipedia tarihleri UTC
 * olarak tutar (DOĞRULANMADI: REST yanıtında da UTC olduğu varsayılıyor).
 */
export function parseLpdbDate(value: unknown): Date | null {
  const s = str(value).trim();
  const m = s.match(/^(\d{4})-(\d{2})-(\d{2})[ T](\d{2}):(\d{2})(?::(\d{2}))?/);
  if (!m) return null;
  const [, y, mo, d, h, mi, se] = m;
  return new Date(Date.UTC(+y, +mo - 1, +d, +h, +mi, se ? +se : 0));
}

const sameTeam = (a: string, b: string) => a.trim().toLowerCase() === b.trim().toLowerCase();

/** Bir match2 kaydını MatchDoc'a çevirir. FUT bu maçta yoksa null. */
export function mapMatch(rec: Rec, teamName: string, now: Date): MatchDoc | null {
  const opponents = arr(rec.match2opponents);
  const futIndex = opponents.findIndex(
    (o) => sameTeam(str(o.name), teamName) || sameTeam(str(o.template), teamName),
  );
  if (futIndex < 0 || opponents.length < 2) return null;
  const oppIndex = futIndex === 0 ? 1 : 0;

  const startTime = parseLpdbDate(rec.date);
  if (!startTime) return null;

  // Haritalar: oynanmamış (haritası boş) oyunları atla.
  const maps: MapDoc[] = arr(rec.match2games)
    .filter((g) => str(g.map).length > 0)
    .map((g) => {
      // REST yanıtında skorlar "scores" dizisi ya da "opponents[].score" olabilir.
      const scores = Array.isArray(g.scores)
        ? (g.scores as unknown[]).map(num)
        : arr(g.opponents).map((o) => num(o.score));
      const winner = num(g.winner);
      return {
        mapName: str(g.map),
        futScore: scores[futIndex] ?? 0,
        opponentScore: scores[oppIndex] ?? 0,
        isFinished: winner > 0 || str(g.status) === 'finished',
      };
    })
    // Hiç oynanmamış (0-0 ve bitmemiş) haritaları gösterme.
    .filter((m) => m.isFinished || m.futScore + m.opponentScore > 0);

  const finished = num(rec.finished) === 1;
  let status: MatchStatus;
  if (finished) status = 'finished';
  else if (startTime.getTime() <= now.getTime()) status = 'live';
  else status = 'upcoming';

  // Seri skoru: Liquipedia'nın opponent.score değeri (yoksa haritalardan say).
  const countWins = (forFut: boolean) =>
    maps.filter((m) => m.isFinished && (forFut ? m.futScore > m.opponentScore : m.opponentScore > m.futScore)).length;
  const futScore = opponents[futIndex].score;
  const oppScore = opponents[oppIndex].score;
  const futMapWins = futScore != null && num(futScore) >= 0 ? num(futScore) : countWins(true);
  const opponentMapWins = oppScore != null && num(oppScore) >= 0 ? num(oppScore) : countWins(false);

  return {
    id: safeId(str(rec.match2id) || `${str(rec.pagename)}_${startTime.toISOString()}`),
    opponent: str(opponents[oppIndex].name) || 'TBD',
    tournament: str(rec.tournament) || str(rec.tickername) || str(rec.parent),
    startTime,
    status,
    bestOf: num(rec.bestof) || 1,
    maps,
    futMapWins: status === 'upcoming' ? 0 : futMapWins,
    opponentMapWins: status === 'upcoming' ? 0 : opponentMapWins,
  };
}

/** squadplayer kayıtlarını PersonDoc listesine çevirir. */
export function mapSquad(records: Rec[]): PersonDoc[] {
  return records
    .filter((r) => str(r.id).length > 0)
    .map((r, i) => {
      const isStaff = str(r.type) === 'staff';
      return {
        id: safeId(`lp_${str(r.link) || str(r.id)}`),
        nickname: str(r.id),
        realName: str(r.name) || null,
        role: isStaff ? ('coach' as const) : ('player' as const),
        position: str(r.role) || str(r.position) || null,
        country: str(r.nationality) || null,
        order: (isStaff ? 100 : 0) + i,
      };
    });
}

/**
 * Maçları sık mı çekelim? Maç canlıysa ya da 30 dk içinde başlayacaksa evet.
 * Böylece Liquipedia'ya gereksiz istek atmayız (önbellek kuralı).
 */
export function isMatchWindow(knownStartTimes: Date[], now: Date): boolean {
  const t = now.getTime();
  return knownStartTimes.some((s) => {
    const diffMin = (s.getTime() - t) / 60000;
    return diffMin <= 30 && diffMin >= -300; // 30 dk önce → 5 saat sonra
  });
}
