/**
 * mapping.ts birim testleri. Çalıştırmak için: cd functions && npm test
 *
 * Örnek kayıtlar SENTETİKTİR: Lua-Modules'daki alan tanımlarına göre elle
 * yazıldı, gerçek bir API yanıtı değildir. API anahtarı gelince gerçek bir
 * yanıtı buraya koyup testleri ona göre güncelle.
 */
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { isMatchWindow, mapMatch, mapPlacement, mapSquad, parseLpdbDate } from './mapping';

const NOW = new Date(Date.UTC(2026, 11, 12, 18, 0, 0));

const finishedMatch = {
  match2id: 'ABC123_R01-M001',
  date: '2026-12-10 17:00:00',
  finished: 1,
  bestof: 3,
  tournament: 'Örnek Lig 2027',
  match2opponents: [
    { name: 'Örnek Takım E', score: 1 },
    { name: 'FUT Esports', score: 2 },
  ],
  match2games: [
    { map: 'Bind', winner: 2, scores: [8, 13] },
    { map: 'Haven', winner: 1, scores: [13, 11] },
    { map: 'Sunset', winner: 2, opponents: [{ score: 6 }, { score: 13 }] },
    { map: '', winner: 0, scores: [] }, // oynanmamış
  ],
};

test('tarih UTC olarak okunur', () => {
  assert.equal(parseLpdbDate('2026-12-10 17:00:00')?.toISOString(), '2026-12-10T17:00:00.000Z');
  assert.equal(parseLpdbDate('geçersiz'), null);
});

test('bitmiş maç FUT tarafından çevrilir (FUT ikinci sırada olsa da)', () => {
  const m = mapMatch(finishedMatch, 'valorant', 'FUT Esports', NOW)!;
  assert.equal(m.status, 'finished');
  assert.equal(m.opponent, 'Örnek Takım E');
  assert.equal(m.futMapWins, 2);
  assert.equal(m.opponentMapWins, 1);
  assert.equal(m.maps.length, 3);
  assert.deepEqual(m.maps[0], { mapName: 'Bind', futScore: 13, opponentScore: 8, isFinished: true });
  assert.equal(m.maps[2].futScore, 13); // "opponents[].score" biçimi de okunur
  assert.equal(m.id, 'valorant_ABC123_R01-M001');
  assert.equal(m.game, 'valorant');
});

test('başlamamış maç upcoming, başlamış ama bitmemiş maç live olur', () => {
  const base = { ...finishedMatch, finished: 0, match2games: [] };
  assert.equal(mapMatch({ ...base, date: '2026-12-13 18:00:00' }, 'valorant', 'FUT Esports', NOW)!.status, 'upcoming');
  assert.equal(mapMatch({ ...base, date: '2026-12-12 17:30:00' }, 'valorant', 'FUT Esports', NOW)!.status, 'live');
});

test('FUT olmayan maç atlanır', () => {
  assert.equal(mapMatch(finishedMatch, 'valorant', 'Başka Takım', NOW), null);
});

test('kadro: oyuncular önce, staff koç olarak', () => {
  const people = mapSquad([
    { id: 'Koc', type: 'staff', role: 'Head Coach', link: 'Koc' },
    { id: 'Oyuncu1', type: 'player', name: 'Örnek İsim', nationality: 'Turkey', link: 'Oyuncu1' },
  ], 'cs2');
  assert.ok(people.every((p) => p.game === 'cs2' && p.id.startsWith('lp_cs2_')));
  const sorted = [...people].sort((a, b) => a.order - b.order);
  assert.equal(sorted[0].nickname, 'Oyuncu1');
  assert.equal(sorted[1].role, 'coach');
  assert.equal(sorted[1].position, 'Head Coach');
});

test('iki taraflı olmayan (çok takımlı) maç kaydı atlanır', () => {
  const ffa = {
    ...finishedMatch,
    match2opponents: [{ name: 'FUT Esports' }, { name: 'A' }, { name: 'B' }],
  };
  assert.equal(mapMatch(ffa, 'fortnite', 'FUT Esports', NOW), null);
});

test('battle royale sonucu: "3-4" sıralamasından 3 alınır', () => {
  const m = mapPlacement(
    { pagename: 'Ornek_Kupa/Gun_1', tournament: 'Örnek Kupa', date: '2026-12-10', placement: '3-4',
      lastscore: '214', extradata: { participantsnumber: '50' } },
    'fortnite', NOW,
  )!;
  assert.equal(m.status, 'finished');
  assert.deepEqual(m.br, { placement: 3, teamCount: 50, points: 214 });
  assert.equal(m.game, 'fortnite');
  assert.equal(m.opponent, '');
});

test('maç penceresi: 30 dk önce ile 5 saat sonra arası', () => {
  const at = (min: number) => new Date(NOW.getTime() + min * 60000);
  assert.equal(isMatchWindow([at(20)], NOW), true);
  assert.equal(isMatchWindow([at(-120)], NOW), true);
  assert.equal(isMatchWindow([at(90)], NOW), false);
  assert.equal(isMatchWindow([], NOW), false);
});
