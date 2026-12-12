/**
 * Zamanlanmış senkronizasyon: Liquipedia → Firestore.
 *
 * Her 5 dakikada bir uyanır ama Liquipedia'ya her seferinde gitmez:
 * - Maçlar: bir maç canlıysa / 30 dk içinde başlayacaksa her çalışmada,
 *   değilse en fazla saatte bir çekilir.
 * - Kadro: günde bir çekilir.
 * Bu, Liquipedia'nın "sonuçları önbelleğe al, aynı veriyi tekrar isteme"
 * kuralına uymak için.
 *
 * Her çalışmanın sonunda zamanı gelen maç bildirimleri (FCM) gönderilir.
 */
import { initializeApp } from 'firebase-admin/app';
import { FieldValue, getFirestore, Timestamp } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { logger } from 'firebase-functions';
import { defineSecret, defineString } from 'firebase-functions/params';
import { setGlobalOptions } from 'firebase-functions/v2';
import { onSchedule } from 'firebase-functions/v2/scheduler';

import { LpdbClient } from './liquipedia';
import { isMatchWindow, mapMatch, mapSquad } from './mapping';
import { dueNotifications, OpenMatch } from './notifications';

initializeApp();
setGlobalOptions({ region: 'europe-west1', maxInstances: 1 });

// Gizli anahtar Google Secret Manager'da durur, kodda ya da git'te değil.
// Ayarlamak için: firebase functions:secrets:set LIQUIPEDIA_API_KEY
const LIQUIPEDIA_API_KEY = defineSecret('LIQUIPEDIA_API_KEY');

// Gizli olmayan ayarlar: deploy sırasında sorulur, functions/.env dosyasına yazılır.
const TEAM_NAME = defineString('FUT_TEAM_NAME', {
  default: 'FUT Esports',
  description: "Liquipedia'da maç kayıtlarında geçen takım adı",
});
const TEAM_PAGE = defineString('FUT_TEAM_PAGE', {
  default: 'FUT_Esports',
  description: "Liquipedia Valorant wiki'sindeki takım sayfası adı",
});
const USER_AGENT = defineString('LPDB_USER_AGENT', {
  description: 'Ör. "FUTFanApp/1.0 (iletisim@ornek.com)" — Liquipedia iletişim bilgisi istiyor',
});

const HOUR = 60 * 60 * 1000;

export const syncLiquipedia = onSchedule(
  {
    schedule: 'every 5 minutes',
    timeZone: 'Europe/Istanbul',
    secrets: [LIQUIPEDIA_API_KEY],
    retryCount: 0, // Başarısız çalışmayı hemen tekrarlama; 5 dk sonra zaten yeniden çalışır.
    timeoutSeconds: 120,
  },
  async () => {
    const db = getFirestore();
    const metaRef = db.doc('meta/sync');
    const now = new Date();
    const meta = (await metaRef.get()).data() ?? {};

    const lastMatchFetch = (meta.lastMatchFetchAt as Timestamp | undefined)?.toDate();
    const lastSquadFetch = (meta.lastSquadFetchAt as Timestamp | undefined)?.toDate();

    // Bitmemiş maçların zamanları: canlı/yakın maç var mı?
    const openMatches = await db.collection('matches').where('status', 'in', ['upcoming', 'live']).get();
    const openStarts = openMatches.docs.map((d) => (d.get('startTime') as Timestamp).toDate());

    const fetchMatches =
      !lastMatchFetch || isMatchWindow(openStarts, now) || now.getTime() - lastMatchFetch.getTime() >= HOUR;
    const fetchSquad = !lastSquadFetch || now.getTime() - lastSquadFetch.getTime() >= 24 * HOUR;

    const update: Record<string, unknown> = {
      lastRunAt: FieldValue.serverTimestamp(),
      attribution: "Veri: Liquipedia (liquipedia.net), CC-BY-SA 3.0",
    };

    const client = new LpdbClient({ apiKey: LIQUIPEDIA_API_KEY.value(), userAgent: USER_AGENT.value() });

    try {
      if (fetchMatches) {
        // Son ~2 yılın maçları yeterli (Geçmiş ekranı için).
        const since = new Date(now.getTime() - 730 * 24 * HOUR).toISOString().slice(0, 10);
        const records = await client.fetchMatches(TEAM_NAME.value(), since);
        const batch = db.batch();
        let count = 0;
        for (const rec of records) {
          const m = mapMatch(rec as Record<string, unknown>, TEAM_NAME.value(), now);
          if (!m) continue;
          const { id, startTime, ...rest } = m;
          // merge: true → Aşama 4'ün notifiedPre/notifiedStart alanları korunur.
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
          count++;
        }
        await batch.commit();
        update.lastMatchFetchAt = Timestamp.fromDate(now);
        logger.info(`Maçlar güncellendi: ${count}/${records.length}`);
      }

      if (fetchSquad) {
        const people = mapSquad((await client.fetchSquad(TEAM_PAGE.value())) as Record<string, unknown>[]);
        const batch = db.batch();
        // Kadrodan ayrılanları sil (sadece Liquipedia kaynaklıları; elle eklenen talent'lar kalır).
        const existing = await db.collection('people').where('source', '==', 'liquipedia').get();
        const keep = new Set(people.map((p) => p.id));
        for (const doc of existing.docs) if (!keep.has(doc.id)) batch.delete(doc.ref);
        for (const { id, ...rest } of people) {
          batch.set(db.collection('people').doc(id), { ...rest, source: 'liquipedia' }, { merge: true });
        }
        await batch.commit();
        update.lastSquadFetchAt = Timestamp.fromDate(now);
        logger.info(`Kadro güncellendi: ${people.length} kişi`);
      }
      if (fetchMatches || fetchSquad) update.lastError = null;
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      logger.error('Senkronizasyon hatası', { message });
      update.lastError = message;
    }

    // Bildirimler: Liquipedia'ya gidilmese bile her çalışmada kontrol edilir.
    try {
      await sendDueNotifications(now);
    } catch (err) {
      logger.error('Bildirim hatası', { message: err instanceof Error ? err.message : String(err) });
    }

    await metaRef.set(update, { merge: true });
  },
);

/**
 * Zamanı gelen maç bildirimlerini FCM konularına gönderir ve maç belgesine
 * "gönderildi" işareti koyar. Gönderim başarısız olursa işaret konmaz,
 * 5 dk sonraki çalışmada tekrar denenir.
 */
async function sendDueNotifications(now: Date): Promise<void> {
  const db = getFirestore();
  const snap = await db.collection('matches').where('status', 'in', ['upcoming', 'live']).get();
  const open: OpenMatch[] = snap.docs.map((d) => ({
    id: d.id,
    opponent: d.get('opponent') ?? 'TBD',
    tournament: d.get('tournament') ?? '',
    startTime: (d.get('startTime') as Timestamp).toDate(),
    status: d.get('status'),
    notifiedPre: d.get('notifiedPre') === true,
    notifiedStart: d.get('notifiedStart') === true,
  }));

  for (const n of dueNotifications(open, now)) {
    await getMessaging().send({
      topic: n.topic,
      notification: { title: n.title, body: n.body },
      android: { priority: 'high' },
      data: { matchId: n.matchId, kind: n.kind },
    });
    await db.collection('matches').doc(n.matchId).set(n.markFields, { merge: true });
    logger.info(`Bildirim gönderildi: ${n.kind} ${n.matchId}`);
  }
}
