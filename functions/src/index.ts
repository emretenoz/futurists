/**
 * Zamanlanmış senkronizasyon: Liquipedia → Firestore, FUT'un tüm kadroları için.
 *
 * Her dakika uyanır (bildirimler dakikasında gitsin diye) ama Liquipedia'ya
 * her seferinde gitmez:
 * - Maçlar (her kadro ayrı): o kadronun maçı canlıysa / 30 dk içinde
 *   başlayacaksa en fazla 5 dakikada bir, değilse saatte bir çekilir.
 * - Kadrolar: günde bir çekilir.
 * - İstekler arasında 2 sn beklenir (liquipedia.ts).
 * Bu, Liquipedia'nın "sonuçları önbelleğe al, aynı veriyi tekrar isteme"
 * kuralına uymak için. Kadroların listesi: squads.ts.
 *
 * Her çalışmanın sonunda zamanı gelen maç bildirimleri (FCM) gönderilir.
 */
import { initializeApp } from 'firebase-admin/app';
import { FieldValue, Firestore, getFirestore, Timestamp } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { logger } from 'firebase-functions';
import { defineSecret, defineString } from 'firebase-functions/params';
import { setGlobalOptions } from 'firebase-functions/v2';
import { onSchedule } from 'firebase-functions/v2/scheduler';

import { LpdbClient } from './liquipedia';
import { isMatchWindow, mapMatch, mapPlacement, mapSquad, MatchDoc } from './mapping';
import { dueNotifications, OpenMatch } from './notifications';
import { Squad, SQUADS } from './squads';
import talentsFile from './talents.json';
import { mapTalents, talentsHash } from './talents';

initializeApp();
setGlobalOptions({ region: 'europe-west1', maxInstances: 1 });

// Gizli anahtar Google Secret Manager'da durur, kodda ya da git'te değil.
// Ayarlamak için: firebase functions:secrets:set LIQUIPEDIA_API_KEY
const LIQUIPEDIA_API_KEY = defineSecret('LIQUIPEDIA_API_KEY');

// Gizli olmayan ayar: deploy sırasında sorulur, functions/.env dosyasına yazılır.
const USER_AGENT = defineString('LPDB_USER_AGENT', {
  description: 'Ör. "FUTFanApp/1.0 (iletisim@ornek.com)" — Liquipedia iletişim bilgisi istiyor',
});

const MINUTE = 60 * 1000;
const HOUR = 60 * MINUTE;

export const syncLiquipedia = onSchedule(
  {
    schedule: 'every 1 minutes',
    timeZone: 'Europe/Istanbul',
    secrets: [LIQUIPEDIA_API_KEY],
    retryCount: 0, // Başarısız çalışmayı tekrarlama; 1 dk sonra zaten yeniden çalışır.
    // Aynı anda tek kopya: uzun süren bir çalışma (ör. günlük kadro
    // güncellemesi) bitmeden yenisi başlamaz; o dakikanın çalışması atlanır.
    concurrency: 1,
    timeoutSeconds: 300, // 10 kadro × 2 sn aralıklı istekler
  },
  async () => {
    const db = getFirestore();
    const metaRef = db.doc('meta/sync');
    const now = new Date();
    const meta = (await metaRef.get()).data() ?? {};

    const lastMatchFetch = (meta.lastMatchFetchAt ?? {}) as Record<string, Timestamp>;
    const lastSquadFetch = (meta.lastSquadFetchAt as Timestamp | undefined)?.toDate();

    // Bitmemiş maçlar, oyuna göre: hangi kadronun maçı canlı/yakın?
    const openMatches = await db.collection('matches').where('status', 'in', ['upcoming', 'live']).get();
    const openStarts = new Map<string, Date[]>();
    for (const d of openMatches.docs) {
      const game = (d.get('game') as string | undefined) ?? 'valorant';
      openStarts.set(game, [...(openStarts.get(game) ?? []), (d.get('startTime') as Timestamp).toDate()]);
    }

    const dueSquads = SQUADS.filter((s) => {
      const last = lastMatchFetch[s.game]?.toDate?.();
      if (!last) return true;
      const sinceLast = now.getTime() - last.getTime();
      // Maç sırasında en fazla 5 dk'da bir, diğer zamanlarda saatte bir.
      // (Fonksiyon her dakika çalışsa da Liquipedia'ya giden istek artmaz.)
      return sinceLast >= HOUR || (isMatchWindow(openStarts.get(s.game) ?? [], now) && sinceLast >= 5 * MINUTE);
    });
    const fetchSquads = !lastSquadFetch || now.getTime() - lastSquadFetch.getTime() >= 24 * HOUR;

    const update: Record<string, unknown> = {
      lastRunAt: FieldValue.serverTimestamp(),
      attribution: 'Veri: Liquipedia (liquipedia.net), CC-BY-SA 3.0',
    };
    const errors: string[] = [];

    // Liquipedia anahtarı henüz yoksa (secret "YOK") veri çekmeyi atla;
    // bildirimler yine çalışır. Böylece Firebase anahtar gelmeden kurulabilir.
    const apiKey = LIQUIPEDIA_API_KEY.value().trim();
    const hasKey = apiKey.length > 0 && apiKey.toUpperCase() !== 'YOK';
    if (!hasKey) update.lastError = 'Liquipedia API anahtarı henüz ayarlanmadı (veri çekilmiyor)';

    if (hasKey && (dueSquads.length > 0 || fetchSquads)) {
      const client = new LpdbClient({ apiKey, userAgent: USER_AGENT.value() });

      // Bir kadronun hatası diğerlerini durdurmasın.
      for (const squad of dueSquads) {
        try {
          const count = await syncMatches(db, client, squad, now);
          update[`lastMatchFetchAt.${squad.game}`] = Timestamp.fromDate(now);
          logger.info(`Maçlar güncellendi (${squad.game}): ${count}`);
        } catch (err) {
          errors.push(`${squad.game}: ${errMessage(err)}`);
        }
      }

      if (fetchSquads) {
        let ok = true;
        for (const squad of SQUADS) {
          try {
            const count = await syncSquad(db, client, squad);
            logger.info(`Kadro güncellendi (${squad.game}): ${count} kişi`);
          } catch (err) {
            ok = false;
            errors.push(`kadro ${squad.game}: ${errMessage(err)}`);
          }
        }
        if (ok) update.lastSquadFetchAt = Timestamp.fromDate(now);
      }

      update.lastError = errors.length > 0 ? errors.join(' | ') : null;
      if (errors.length > 0) logger.error('Senkronizasyon hataları', { errors });
    }

    // Talent'lar: talents.json değiştiyse (yeni deploy) Firestore'u güncelle.
    const hash = talentsHash(talentsFile);
    if (meta.talentsHash !== hash) {
      try {
        await syncTalents(db);
        update.talentsHash = hash;
      } catch (err) {
        logger.error('Talent güncelleme hatası', { message: errMessage(err) });
      }
    }

    // Bildirimler: Liquipedia'ya gidilmese bile her çalışmada kontrol edilir.
    try {
      await sendDueNotifications(now);
    } catch (err) {
      logger.error('Bildirim hatası', { message: errMessage(err) });
    }

    // update() noktalı alan adlarını (lastMatchFetchAt.valorant) iç içe alan
    // olarak yazar; belge yoksa hata verdiği için önce boş merge ile oluştur.
    await metaRef.set({}, { merge: true });
    await metaRef.update(update);
  },
);

const errMessage = (err: unknown) => (err instanceof Error ? err.message : String(err));

/** Bir kadronun maçlarını (ya da battle royale sonuçlarını) çekip yazar. */
async function syncMatches(db: Firestore, client: LpdbClient, squad: Squad, now: Date): Promise<number> {
  // Son ~2 yıl yeterli (Geçmiş ekranı için).
  const since = new Date(now.getTime() - 730 * 24 * HOUR).toISOString().slice(0, 10);
  const docs: MatchDoc[] = [];
  if (squad.battleRoyale) {
    for (const rec of await client.fetchPlacements(squad.wiki, squad.teamName, since)) {
      const m = mapPlacement(rec as Record<string, unknown>, squad.game, now);
      if (m) docs.push(m);
    }
  } else {
    for (const rec of await client.fetchMatches(squad.wiki, squad.teamName, since)) {
      const m = mapMatch(rec as Record<string, unknown>, squad.game, squad.teamName, now);
      if (m) docs.push(m);
    }
  }

  // Bir batch en fazla 500 yazma alır.
  for (let i = 0; i < docs.length; i += 400) {
    const batch = db.batch();
    for (const { id, startTime, ...rest } of docs.slice(i, i + 400)) {
      // merge: true → bildirim işaretleri (notifiedPre/notifiedStart) korunur.
      batch.set(
        db.collection('matches').doc(id),
        {
          ...rest,
          startTime: Timestamp.fromDate(startTime),
          source: 'liquipedia',
          updatedAt: FieldValue.serverTimestamp(),
        },
        { merge: true },
      );
    }
    await batch.commit();
  }
  return docs.length;
}

/** talents.json'daki kişileri yazar; dosyadan çıkarılanları siler. */
async function syncTalents(db: Firestore): Promise<void> {
  const { docs, problems } = mapTalents(talentsFile);
  for (const p of problems) logger.warn(`talents.json: ${p}`);
  const batch = db.batch();
  const existing = await db.collection('people').where('source', '==', 'talents-file').get();
  const keep = new Set(docs.map((d) => d.id));
  for (const doc of existing.docs) if (!keep.has(doc.id)) batch.delete(doc.ref);
  for (const { id, ...rest } of docs) {
    batch.set(db.collection('people').doc(id), { ...rest, source: 'talents-file' });
  }
  await batch.commit();
  logger.info(`Talent'lar güncellendi: ${docs.length}`);
}

/** Bir kadronun aktif oyuncu/koçlarını yazar, ayrılanları siler. */
async function syncSquad(db: Firestore, client: LpdbClient, squad: Squad): Promise<number> {
  const records = (await client.fetchSquad(squad.wiki, squad.teamPage)) as Record<string, unknown>[];
  const people = mapSquad(records, squad.game);
  const batch = db.batch();
  // Sadece bu kadronun Liquipedia kaynaklı kişileri; elle eklenen talent'lar kalır.
  const existing = await db
    .collection('people')
    .where('source', '==', 'liquipedia')
    .where('game', '==', squad.game)
    .get();
  const keep = new Set(people.map((p) => p.id));
  for (const doc of existing.docs) if (!keep.has(doc.id)) batch.delete(doc.ref);
  for (const { id, ...rest } of people) {
    batch.set(db.collection('people').doc(id), { ...rest, source: 'liquipedia' }, { merge: true });
  }
  await batch.commit();
  return people.length;
}

/**
 * Zamanı gelen maç bildirimlerini oyunun FCM konusuna gönderir.
 *
 * Çift bildirime karşı: göndermeden ÖNCE maç belgesi bir transaction içinde
 * "gönderildi" diye işaretlenir (başka bir çalışma işaretlediyse atlanır).
 * Gönderim başarısız olursa işaret eski hâline döner ve bir sonraki
 * çalışmada tekrar denenir.
 */
async function sendDueNotifications(now: Date): Promise<void> {
  const db = getFirestore();
  const snap = await db.collection('matches').where('status', 'in', ['upcoming', 'live']).get();
  const open: OpenMatch[] = snap.docs.map((d) => {
    const game = (d.get('game') as string | undefined) ?? 'valorant';
    return {
      id: d.id,
      game,
      battleRoyale: SQUADS.find((s) => s.game === game)?.battleRoyale === true,
      opponent: d.get('opponent') || 'TBD',
      tournament: d.get('tournament') ?? '',
      startTime: (d.get('startTime') as Timestamp).toDate(),
      status: d.get('status'),
      notifiedPre: d.get('notifiedPre') === true,
      notifiedStart: d.get('notifiedStart') === true,
    };
  });

  for (const n of dueNotifications(open, now)) {
    const ref = db.collection('matches').doc(n.matchId);
    const flag = n.kind === 'pre' ? 'notifiedPre' : 'notifiedStart';

    // İşaretle; önceki değerleri sakla (geri almak için).
    const previous = await db.runTransaction(async (tx) => {
      const doc = await tx.get(ref);
      if (doc.get(flag) === true) return null; // başka çalışma zaten gönderdi
      const before: Record<string, boolean> = {};
      for (const k of Object.keys(n.markFields)) before[k] = doc.get(k) === true;
      tx.set(ref, n.markFields, { merge: true });
      return before;
    });
    if (!previous) continue;

    try {
      await getMessaging().send({
        topic: n.topic,
        notification: { title: n.title, body: n.body },
        android: { priority: 'high' },
        data: { matchId: n.matchId, kind: n.kind },
      });
      logger.info(`Bildirim gönderildi: ${n.kind} ${n.matchId}`);
    } catch (err) {
      await ref.set(previous, { merge: true });
      throw err;
    }
  }
}
