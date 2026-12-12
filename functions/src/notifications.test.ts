import assert from 'node:assert/strict';
import { test } from 'node:test';

import { dueNotifications, OpenMatch, TOPICS } from './notifications';

const NOW = new Date(Date.UTC(2026, 11, 12, 18, 0, 0));
const at = (min: number) => new Date(NOW.getTime() + min * 60000);
const match = (over: Partial<OpenMatch>): OpenMatch => ({
  id: 'm1',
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
  assert.equal(n.topic, TOPICS.pre);
  assert.match(n.body, /FUT – Örnek Takım A · 12 dk sonra/);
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
  assert.equal(n.topic, TOPICS.start);
  assert.deepEqual(n.markFields, { notifiedStart: true, notifiedPre: true });
});

test('30 dk\'dan eski başlangıç ve bitmiş maç için bildirim yok', () => {
  assert.equal(dueNotifications([match({ startTime: at(-45), status: 'live' })], NOW).length, 0);
  assert.equal(dueNotifications([match({ startTime: at(-3), status: 'finished' })], NOW).length, 0);
});
