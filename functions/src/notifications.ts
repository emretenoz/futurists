/**
 * Hangi maç için hangi bildirimin gönderilmesi gerektiğine karar veren saf
 * fonksiyon. Gönderme işi index.ts'te (Firebase Cloud Messaging).
 *
 * Konu adları uygulamadaki NotificationTopics ile AYNI olmalı
 * (lib/features/settings/notifications.dart): "<tür>-<oyun>",
 * ör. "mac-oncesi-valorant".
 */
import { squadFutName, squadLabel } from './squads';

export const TOPICS = {
  pre: 'mac-oncesi',
  start: 'mac-basladi',
} as const;

export const topicFor = (kind: keyof typeof TOPICS, game: string): string => `${TOPICS[kind]}-${game}`;

export interface OpenMatch {
  id: string;
  game: string;
  /** Battle royale: rakip yok, bildirimde turnuva adı kullanılır. */
  battleRoyale?: boolean;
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
    const label = squadLabel(m.game);
    const fut = squadFutName(m.game);
    const what = m.battleRoyale ? `${fut} ${label} · ${m.tournament}` : `${fut} – ${m.opponent} · ${m.tournament}`;

    // Başlama saati geldi (ya da Liquipedia "canlı" diyor).
    if (!m.notifiedStart && minutesToStart <= 0 && minutesToStart >= -START_GRACE_MIN) {
      out.push({
        matchId: m.id,
        kind: 'start',
        topic: topicFor('start', m.game),
        title: m.battleRoyale ? `${label} turnuvası başlıyor` : `${label} maçı başlıyor`,
        body: what,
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
        topic: topicFor('pre', m.game),
        title: `${label}: ${mins} dk sonra`,
        body: what,
        markFields: { notifiedPre: true },
      });
    }
  }

  return out;
}
