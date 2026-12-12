/**
 * LiquipediaDB (LPDB) REST istemcisi.
 *
 * !!! DOĞRULANMADI !!!
 * Liquipedia'nın API belgesi yalnızca LPDB paneline giriş yapınca açılıyor;
 * bu dosya yazılırken belgeye erişilemedi. Aşağıdaki adres, parametre adları,
 * koşul sözdizimi ve yetkilendirme başlığı BİLİNEN ama DOĞRULANMAMIŞ bilgilerdir.
 * API anahtarını aldığında paneldeki belgeyle karşılaştır ve gerekirse
 * sadece bu dosyayı düzelt. (Alan adları mapping.ts'te; onlar Liquipedia'nın
 * açık kaynak Lua-Modules deposundaki tanımlardan alındı.)
 *
 * Liquipedia API kuralları (api-terms-of-use, okundu):
 * - Projeyi tanıtan ve iletişim bilgisi içeren User-Agent zorunlu.
 * - gzip desteklenmeli (Node'un fetch'i otomatik yapar).
 * - Sonuçlar mümkün olduğunca önbelleğe alınmalı; aynı veri tekrar tekrar istenmemeli.
 * - İstekler planın verdiği sınırın altında tutulmalı.
 */

// DOĞRULANMADI: temel adres ve sürüm.
const BASE_URL = 'https://api.liquipedia.net/api/v3';

/** İstekler arası bekleme: Liquipedia'yı art arda isteklerle yormamak için. */
const REQUEST_GAP_MS = 2000;

export interface LpdbClientOptions {
  apiKey: string;
  userAgent: string;
}

export class LpdbClient {
  constructor(private readonly opts: LpdbClientOptions) {}

  private lastRequestAt = 0;

  /** Bir oyunun wiki'sindeki LPDB tablosundan kayıt çeker. */
  private async get(wiki: string, table: string, params: Record<string, string>): Promise<unknown[]> {
    const wait = this.lastRequestAt + REQUEST_GAP_MS - Date.now();
    if (wait > 0) await new Promise((r) => setTimeout(r, wait));
    this.lastRequestAt = Date.now();

    // DOĞRULANMADI: parametre adları (wiki, conditions, query, order, limit).
    const url = new URL(`${BASE_URL}/${table}`);
    url.searchParams.set('wiki', wiki);
    for (const [k, v] of Object.entries(params)) url.searchParams.set(k, v);

    const res = await fetch(url, {
      headers: {
        // DOĞRULANMADI: başlık biçimi "Apikey <anahtar>".
        Authorization: `Apikey ${this.opts.apiKey}`,
        'User-Agent': this.opts.userAgent,
        'Accept-Encoding': 'gzip',
        Accept: 'application/json',
      },
    });
    if (!res.ok) {
      // Anahtarı asla log'a yazma; sadece durum kodu ve tablo.
      throw new Error(`LPDB ${wiki}/${table} isteği başarısız: HTTP ${res.status}`);
    }
    const body = (await res.json()) as { result?: unknown[]; error?: unknown };
    // DOĞRULANMADI: yanıtın { result: [...] } biçiminde olduğu.
    if (!Array.isArray(body.result)) {
      throw new Error(`LPDB ${wiki}/${table} beklenmeyen yanıt biçimi`);
    }
    return body.result;
  }

  /** Takımın belirli bir tarihten sonraki maçları (match2). */
  fetchMatches(wiki: string, teamName: string, sinceIsoDate: string): Promise<unknown[]> {
    return this.get(wiki, 'match', {
      // DOĞRULANMADI: koşul sözdizimi ve "opponent" alanıyla filtre.
      conditions: `[[opponent::${teamName}]] AND [[date::>${sinceIsoDate}]]`,
      order: 'date DESC',
      limit: '200',
    });
  }

  /** Takımın aktif kadrosu (squadplayer). */
  fetchSquad(wiki: string, teamPage: string): Promise<unknown[]> {
    return this.get(wiki, 'squadplayer', {
      // DOĞRULANMADI: takıma göre filtre alanı (pagename mi teamtemplate mi).
      conditions: `[[pagename::${teamPage}]] AND [[status::active]]`,
      limit: '50',
    });
  }

  /**
   * Battle royale turnuva sonuçları (placement tablosu): Fortnite, PUBG Mobile.
   * DOĞRULANMADI: tablo adı ve "opponentname" filtresi. Yaklaşan BR turnuvaları
   * bu tabloda yok; onlar için ayrı bir kaynak gerekebilir (belgeye bak).
   */
  fetchPlacements(wiki: string, teamName: string, sinceIsoDate: string): Promise<unknown[]> {
    return this.get(wiki, 'placement', {
      conditions: `[[opponentname::${teamName}]] AND [[date::>${sinceIsoDate}]]`,
      order: 'date DESC',
      limit: '100',
    });
  }
}
