// Shared helpers for the visual checks. Browser: $CHROME_PATH (Chrome/Edge/Chromium) or the bundled @sparticuz/chromium.
import puppeteer from 'puppeteer-core';
export const sleep = ms => new Promise(r => setTimeout(r, ms));
const PORT = process.env.NTHX_PORT || 8899;
async function exe() {
  if (process.env.CHROME_PATH) return { path: process.env.CHROME_PATH, args: [] };
  const chromium = (await import('@sparticuz/chromium')).default;
  return { path: await chromium.executablePath(), args: chromium.args };
}
export async function launch(w = 1600, h = 1000) {
  const { path, args } = await exe();
  const browser = await puppeteer.launch({ executablePath: path, args: [...args, '--no-sandbox', '--font-render-hinting=none'],
    headless: 'shell', defaultViewport: { width: w, height: h, deviceScaleFactor: 1 } });
  const page = await browser.newPage();
  page.on('pageerror', e => console.log('PAGEERROR', e.message.slice(0, 200)));
  return { browser, page };
}
export async function openLab(page, path = '') {
  await page.goto(`http://localhost:${PORT}/lab${path ? '/tree/' + path : ''}?token=nthx&reset`, { waitUntil: 'domcontentloaded', timeout: 90000 });
  await page.waitForFunction(() => !!window.jupyterapp, { timeout: 90000, polling: 500 });
  await page.evaluate(() => window.jupyterapp.restored);
  await sleep(2500);
}
export const cmd = (page, id, args = {}) => page.evaluate((id, args) => window.jupyterapp.commands.execute(id, args), id, args);
