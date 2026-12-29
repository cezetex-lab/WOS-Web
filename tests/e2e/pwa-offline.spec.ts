import { test, expect } from '@playwright/test';

/**
 * PWA offline mode E2E — berjalan di build produksi (`vite preview`, port 4173)
 * karena service worker hanya bisa membuktikan app shell offline bila aset
 * sudah berupa bundle `/assets/*.js` yang di-cache.
 *
 * Config `playwright.config.ts` menjalankan preview port 4173 bersamaan dengan
 * dev server 5173 untuk spec lain. Bisa juga diarahkan ke deployment lain lewat
 * `PWA_BASE_URL`.
 */
test.use({ baseURL: process.env.PWA_BASE_URL || 'http://127.0.0.1:4173' });

test.describe('PWA offline mode', () => {
  test('service worker registers, caches app shell, and page loads offline', async ({ page, context }) => {
    await page.goto('/', { waitUntil: 'domcontentloaded' });
    await expect(page).toHaveTitle(/insightWOS/i);

    // 1. Tunggu service worker aktif (registrasi dari src/lib/register-sw.ts).
    await page.waitForFunction(async () => {
      if (!('serviceWorker' in navigator)) return false;
      const reg = await navigator.serviceWorker.ready;
      return Boolean(reg.active);
    }, null, { timeout: 30000 });

    // 2. Reload online sekali agar SW mengontrol halaman dan bundle hashed masuk cache.
    await page.reload({ waitUntil: 'load' });
    await page.waitForFunction(() => Boolean(navigator.serviceWorker.controller), null, { timeout: 20000 });

    const cacheInfo = await page.evaluate(async () => {
      const keys = await caches.keys();
      const cache = await caches.open('insightwos-static-v3');
      const requests = await cache.keys();
      return { keys, urls: requests.map((r) => r.url) };
    });
    expect(cacheInfo.keys).toContain('insightwos-static-v3');
    expect(cacheInfo.urls.some((u) => u.endsWith('/index.html'))).toBe(true);
    expect(cacheInfo.urls.some((u) => /\/assets\/.+\.js$/.test(u))).toBe(true);
    expect(cacheInfo.urls.some((u) => u.endsWith('/manifest.json'))).toBe(true);

    // 3. Offline total: reload harus disajikan dari cache (index.html + bundle).
    await context.setOffline(true);
    await page.reload({ waitUntil: 'domcontentloaded' });

    await expect(page.locator('#root')).not.toBeEmpty({ timeout: 20000 });
    await expect(page.getByText(/Anda sedang offline/i)).toBeVisible({ timeout: 10000 });

    // 4. Kembali online: banner berubah menjadi "Kembali online".
    await context.setOffline(false);
    await expect(page.getByText(/Kembali online/i)).toBeVisible({ timeout: 10000 });
  });

  test('manifest, icons, and sw.js are reachable', async ({ page, request }) => {
    await page.goto('/', { waitUntil: 'domcontentloaded' });
    await expect(page).toHaveTitle(/insightWOS/i);

    await expect(page.locator('link[rel="manifest"]')).toHaveCount(1);

    const manifest = await request.get('/manifest.json');
    expect(manifest.status()).toBe(200);
    const manifestBody = await manifest.json();
    expect(manifestBody.name).toMatch(/insightWOS/i);
    expect(Array.isArray(manifestBody.icons)).toBe(true);

    for (const path of ['/sw.js', '/icons/icon-192.png', '/icons/icon-512.png']) {
      const res = await request.get(path);
      expect(res.status(), `${path} harus 200`).toBe(200);
    }
  });
});
