/**
 * Talent'lar (yayıncı, içerik üreticisi...) Liquipedia kadro verisinde yok.
 * Onları functions/src/talents.json dosyasına yazıp fonksiyonu yeniden
 * yüklemen yeterli: fonksiyon dosya değiştiğinde Firestore'u günceller,
 * dosyadan çıkarılanları siler. (Konsoldan elle eklenen `source: "manual"`
 * belgelere dokunulmaz.) Örnek ve alanlar: docs/FIRESTORE_SEMA.md
 */
import { createHash } from 'node:crypto';

import { safeId } from './mapping';

export interface TalentInput {
  nickname: string;
  realName?: string;
  position?: string;
  bio?: string;
  socials?: { platform: string; url: string }[];
}

export interface TalentDoc {
  id: string;
  nickname: string;
  realName: string | null;
  role: 'talent';
  position: string | null;
  bio: string | null;
  socials: { platform: string; url: string }[];
  order: number;
}

/** Dosya içeriğinin özeti: değişmediyse Firestore'a yazılmaz. */
export const talentsHash = (list: unknown): string =>
  createHash('sha256').update(JSON.stringify(list)).digest('hex').slice(0, 16);

const text = (v: unknown): string | null => (typeof v === 'string' && v.trim() ? v.trim() : null);

/** Dosyadaki listeyi doğrular ve belgeye çevirir. Hatalı kaydı atlar, sebebini döner. */
export function mapTalents(list: unknown): { docs: TalentDoc[]; problems: string[] } {
  const docs: TalentDoc[] = [];
  const problems: string[] = [];
  if (!Array.isArray(list)) return { docs, problems: ['talents.json bir liste ([...]) olmalı'] };

  list.forEach((raw, i) => {
    const t = (raw ?? {}) as Record<string, unknown>;
    const nickname = text(t.nickname);
    if (!nickname) {
      problems.push(`${i + 1}. kayıtta "nickname" yok`);
      return;
    }
    const socials = (Array.isArray(t.socials) ? t.socials : [])
      .map((s) => s as Record<string, unknown>)
      .filter((s) => {
        const ok = typeof s.url === 'string' && s.url.startsWith('https://') && text(s.platform) != null;
        if (!ok) problems.push(`${nickname}: geçersiz sosyal bağlantı atlandı (https:// ile başlamalı)`);
        return ok;
      })
      .map((s) => ({ platform: text(s.platform)!, url: s.url as string }));

    docs.push({
      id: safeId(`talent_${nickname.toLowerCase().replace(/\s+/g, '-')}`),
      nickname,
      realName: text(t.realName),
      role: 'talent',
      position: text(t.position),
      bio: text(t.bio),
      socials,
      order: 1000 + i,
    });
  });
  return { docs, problems };
}
