import assert from 'node:assert/strict';
import { test } from 'node:test';

import { mapTalents, talentsHash } from './talents';

test('talent listesi belgeye çevrilir, sıra korunur', () => {
  const { docs, problems } = mapTalents([
    { nickname: 'Örnek Yayıncı', position: 'Yayıncı', socials: [{ platform: 'Twitch', url: 'https://twitch.tv/x' }] },
    { nickname: 'İkinci' },
  ]);
  assert.equal(problems.length, 0);
  assert.equal(docs.length, 2);
  assert.equal(docs[0].id, 'talent_örnek-yayıncı');
  assert.equal(docs[0].role, 'talent');
  assert.equal(docs[0].socials.length, 1);
  assert.ok(docs[0].order < docs[1].order);
});

test('hatalı kayıtlar atlanır ve sebebi söylenir', () => {
  const { docs, problems } = mapTalents([
    { realName: 'adı yok' },
    { nickname: 'X', socials: [{ platform: 'Site', url: 'http://guvensiz.com' }] },
  ]);
  assert.equal(docs.length, 1);
  assert.equal(docs[0].socials.length, 0);
  assert.equal(problems.length, 2);
  assert.deepEqual(mapTalents({}).docs, []);
});

test('içerik değişince özet değişir', () => {
  assert.notEqual(talentsHash([{ nickname: 'A' }]), talentsHash([{ nickname: 'B' }]));
  assert.equal(talentsHash([]), talentsHash([]));
});
