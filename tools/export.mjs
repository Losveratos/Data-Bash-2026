// Prüft das Deck und exportiert PDF und Folienbilder.
// Aufruf: node tools/export.mjs [de|en|both] [--theme light|dark|both] [--shots]
// Ohne --theme: hell (Kitchen hell). Dunkle PDFs und Bilder bekommen den Zusatz -dark.
// Playwright: global installiert (%APPDATA%\npm\node_modules\playwright) oder per PW_PATH.
import path from 'node:path';
import fs from 'node:fs';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);
const pw = process.env.PW_PATH || path.join(process.env.APPDATA || '', 'npm/node_modules/playwright');
const { chromium } = require(pw);

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const arg = process.argv[2] && !process.argv[2].startsWith('--') ? process.argv[2] : 'both';
const shots = process.argv.includes('--shots');
const langs = arg === 'both' ? ['en', 'de'] : [arg];
const ti = process.argv.indexOf('--theme');
const targ = ti > 0 ? process.argv[ti + 1] : 'light';
const themes = targ === 'both' ? ['light', 'dark'] : [targ];
const url = (l, t) => pathToFileURL(path.join(root, 'index.html')).href + '?lang=' + l + '&theme=' + t;

const browser = await chromium.launch();
let problems = 0;
for (const lang of langs) for (const theme of themes) {
  const sfx = theme === 'dark' ? '-dark' : '';
  const ctx = await browser.newContext({ viewport: { width: 1920, height: 1080 }, deviceScaleFactor: 1 });
  const page = await ctx.newPage();
  const errs = [];
  page.on('console', m => { if (m.type() === 'error' || m.type() === 'warning') errs.push(m.type() + ': ' + m.text()); });
  page.on('pageerror', e => errs.push('pageerror: ' + e));
  page.on('requestfailed', r => errs.push('requestfailed: ' + r.url()));
  page.on('request', r => { if (!r.url().startsWith('file:') && !r.url().startsWith('data:')) errs.push('external request: ' + r.url()); });
  await page.goto(url(lang, theme), { waitUntil: 'load' });
  await page.evaluate(() => document.fonts.ready);
  const n = await page.evaluate(() => window.deckState().count);
  // overflow check: content wider/taller than the slide, images not loaded
  const issues = await page.evaluate(() => {
    const out = [];
    document.querySelectorAll('#stage>.slide').forEach((s, i) => {
      s.classList.add('on'); s.style.display = 'flex';
      s.querySelectorAll('img').forEach(im => { if (!im.complete || im.naturalWidth === 0) out.push(`slide ${i + 1}: image missing ${im.getAttribute('src')}`); });
      const sr = s.getBoundingClientRect();
      // content must not run into the footer line
      const ft = s.querySelector(':scope>.foot');
      if (ft) {
        const fr = ft.getBoundingClientRect();
        s.querySelectorAll('.card,.fig,table,pre,svg,.num').forEach(e => {
          if (e.offsetParent === null || ft.contains(e)) return;
          const r = e.getBoundingClientRect();
          if (r.bottom > fr.top + 1 && r.top < fr.bottom && r.right > fr.left && r.left < fr.right) out.push(`slide ${i + 1}: runs into footer ${e.tagName}.${e.className.baseVal ?? e.className} (${Math.round(r.bottom - fr.top)}px)`);
        });
      }
      s.querySelectorAll('h1,h2,p,li,.card,.fig,table,pre,.cmd,.wave,.num,.chain,.tl').forEach(e => {
        if (e.offsetParent === null) return;
        const r = e.getBoundingClientRect();
        if (r.bottom > sr.bottom + 1 || r.right > sr.right + 1) out.push(`slide ${i + 1}: overflow ${e.tagName}.${e.className} "${(e.textContent || '').trim().slice(0, 40)}"`);
        if (e.scrollHeight > e.clientHeight + 2 && getComputedStyle(e).overflow === 'hidden') out.push(`slide ${i + 1}: clipped ${e.tagName}.${e.className}`);
      });
      s.style.display = ''; if (i) s.classList.remove('on');
    });
    return out;
  });
  if (shots) {
    const dir = path.join(root, 'export', 'shots-' + lang + sfx); fs.mkdirSync(dir, { recursive: true });
    for (let i = 0; i < n; i++) {
      await page.evaluate(i => window.deckShow(i), i); await page.waitForTimeout(120);
      await page.screenshot({ path: path.join(dir, String(i + 1).padStart(2, '0') + '.png') });
    }
  }
  await page.emulateMedia({ media: 'print' });
  const pdf = path.join(root, 'export', `Data-Bash-2026-IBCS-Fabric-Apps-${lang.toUpperCase()}${sfx}.pdf`);
  await page.pdf({ path: pdf, width: '1920px', height: '1080px', printBackground: true, preferCSSPageSize: true });
  console.log(`[${lang} ${theme}] ${n} Folien · PDF ${path.basename(pdf)} · Konsole ${errs.length} · Layout ${issues.length}`);
  [...errs, ...issues].forEach(x => console.log('   ' + x));
  problems += errs.length + issues.length;
  await ctx.close();
}
await browser.close();
process.exit(problems ? 1 : 0);
