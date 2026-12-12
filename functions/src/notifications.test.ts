import assert from 'node:assert/strict';
import { test } from 'node:test';

import { dueNotifications, OpenMatch } from './notifications';

const NOW = new Date(Date.UTC(2026, 11, 12, 18, 0, 0));
const at = (min: number) => new Date(NOW.getTime() + min * 60000);
const match = (over: Partial<OpenMatch>): OpenMatch => ({
  id: 'm1',
  game: 'valorant',
  opponent: 'Örnek Takım A',
  tournament: 'Örnek Lig',
  startTime: at(10),
  status: 'upcoming',
  ...over,
});

test('15 dk içindeki maç için "öncesi" bildirimi', () => {
  const [n, ...rest] = dueNotifications([match({ startTime: at(12) })], NOW);
  assert.equal(rest.length, 0);
  assert.equal(n.kind, 'pre');
  assert.equal(n.topic, 'mac-oncesi-valorant');
  assert.equal(n.title, 'Valorant: 12 dk sonra');
  assert.equal(n.body, 'FUT – Örnek Takım A · Örnek Lig');
  assert.deepEqual(n.markFields, { notifiedPre: true });
});

test('daha uzak maç için bildirim yok', () => {
  assert.equal(dueNotifications([match({ startTime: at(40) })], NOW).length, 0);
});

test('zaten gönderildiyse tekrar gönderilmez', () => {
  assert.equal(dueNotifications([match({ startTime: at(12), notifiedPre: true })], NOW).length, 0);
  assert.equal(dueNotifications([match({ startTime: at(-5), notifiedStart: true, notifiedPre: true })], NOW).length, 0);
});

test('başlama saati gelince "başladı" bildirimi; öncesi de işaretlenir', () => {
  const [n] = dueNotifications([match({ startTime: at(-3) })], NOW);
  assert.equal(n.kind, 'start');
  assert.equal(n.topic, 'mac-basladi-valorant');
  assert.equal(n.title, 'Valorant maçı başlıyor');
  assert.deepEqual(n.markFields, { notifiedStart: true, notifiedPre: true });
});

test('battle royale: oyunun konusuna, turnuva adıyla', () => {
  const [n] = dueNotifications(
    [match({ game: 'fortnite', battleRoyale: true, opponent: '', tournament: 'Örnek Kupa', startTime: at(-1) })],
    NOW,
  );
  assert.equal(n.topic, 'mac-basladi-fortnite');
  assert.equal(n.title, 'Fortnite turnuvası başlıyor');
  assert.equal(n.body, 'FUT Fortnite · Örnek Kupa');
});

test('Freezone kadrosu: kendi konusu ve "FUT Freezone" adı', () => {
  const [n] = dueNotifications([match({ game: 'brawl-stars-freezone', startTime: at(10) })], NOW);
  assert.equal(n.topic, 'mac-oncesi-brawl-stars-freezone');
  assert.equal(n.body, 'FUT Freezone – Örnek Takım A · Örnek Lig');
});

test('30 dk\'dan eski başlangıç ve bitmiş maç için bildirim yok', () => {
  assert.equal(dueNotifications([match({ startTime: at(-45), status: 'live' })], NOW).length, 0);
  assert.equal(dueNotifications([match({ startTime: at(-3), status: 'finished' })], NOW).length, 0);
});
