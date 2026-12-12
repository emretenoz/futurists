/**
 * Hangi maç için hangi bildirimin gönderilmesi gerektiğine karar veren saf
 * fonksiyon. Gönderme işi index.ts'te (Firebase Cloud Messaging).
 *
 * Konu adları uygulamadaki NotificationTopics ile AYNI olmalı
 * (lib/features/settings/notifications.dart).
 */

export const TOPICS = {
  pre: 'mac-oncesi',
  start: 'mac-basladi',
} as const;

export interface OpenMatch {
  id: string;
  opponent: string;
  tournament: string;
  startTime: Date;
  status: 'upcoming' | 'live' | 'finished';
  notifiedPre?: boolean;
  notifiedStart?: boolean;
}

export interface DueNotification {
  matchId: string;
  kind: 'pre' | 'start';
  topic: string;
  title: string;
  body: string;
  /** Gönderim başarılı olunca maç belgesine yazılacak alanlar. */
  markFields: Record<string, boolean>;
}

const PRE_WINDOW_MIN = 15; // maçtan en fazla bu kadar dakika önce hatırlat
const START_GRACE_MIN = 30; // bundan eski "başladı" bildirimini artık gönderme

export function dueNotifications(matches: OpenMatch[], now: Date): DueNotification[] {
  const out: DueNotification[] = [];

  for (const m of matches) {
    if (m.status === 'finished') continue;
    const minutesToStart = (m.startTime.getTime() - now.getTime()) / 60000;
    const vs = `FUT – ${m.opponent}`;

    // Başlama saati geldi (ya da Liquipedia "canlı" diyor).
    if (!m.notifiedStart && minutesToStart <= 0 && minutesToStart >= -START_GRACE_MIN) {
      out.push({
        matchId: m.id,
        kind: 'start',
        topic: TOPICS.start,
        title: 'Maç başlıyor',
        body: `${vs} · ${m.tournament}`,
        // Öncesi bildirimi kaçtıysa artık gönderilmesin.
        markFields: { notifiedStart: true, notifiedPre: true },
      });
      continue;
    }

    // Maçtan önce hatırlatma.
    if (!m.notifiedPre && m.status === 'upcoming' && minutesToStart > 0 && minutesToStart <= PRE_WINDOW_MIN) {
      const mins = Math.max(1, Math.round(minutesToStart));
      out.push({
        matchId: m.id,
        kind: 'pre',
        topic: TOPICS.pre,
        title: 'FUT maçı yaklaşıyor',
        body: `${vs} · ${mins} dk sonra · ${m.tournament}`,
        markFields: { notifiedPre: true },
      });
    }
  }

  return out;
}
