// Lokale Vorschau ohne Fabric: App-Spec → `dwg app page` in eine Minimal-App → gebündelt mit Mini-DAX statt des
// Semantikmodells (Datensatz budapest aus dem dwg-Repo) → Screenshots je Seite, auf Wunsch live im Browser.
//
//   node preview.mjs --spec <app-spec.json> --dwg <dwg-cli> --model <X.SemanticModel> --out <ordner> [--open] [--dark]
//
// --open  lässt den lokalen Server laufen und öffnet die App im Standardbrowser (Ende mit Enter im Terminal)
// --dark  zusätzlich ein Bild je Seite im Dunkelmodus
// Es wird nichts nach Fabric geschickt. Echter erzeugter Code, echte Visuals, Zahlen aus dem synthetischen Datensatz.
import { spawn, spawnSync } from "node:child_process";
import fs from "node:fs";
import http from "node:http";
import { createRequire } from "node:module";
import path from "node:path";

const arg = (k, d) => { const i = process.argv.indexOf(`--${k}`); return i > 0 ? process.argv[i + 1] : d; };
const has = k => process.argv.includes(`--${k}`);
const need = k => { const v = arg(k); if (!v) { console.error(`--${k} fehlt`); process.exit(2); } return path.resolve(v); };
const SPEC = need("spec"), DWG = need("dwg"), MODEL = need("model"), OUT = need("out");
const APP = path.join(OUT, "app"), HARNESS = path.join(OUT, "harness"), TEST = path.join(DWG, "app", "test");
const req = createRequire(path.join(DWG, "node_modules", "x.js"));
const esbuild = req("esbuild");
const { chromium } = req("playwright");
const t0 = Date.now();
const secs = () => ((Date.now() - t0) / 1000).toFixed(1) + " s";

// 1 Minimal-App: gerade so viel Rayfin-Gerüst, wie `dwg app page` verlangt (Konnektor in rayfin.yml, Hook-Datei)
fs.rmSync(OUT, { recursive: true, force: true });
const SRC = path.join(APP, "packages", "frontend", "src");
fs.mkdirSync(path.join(APP, "rayfin"), { recursive: true });
fs.mkdirSync(path.join(SRC, "hooks"), { recursive: true });
fs.writeFileSync(path.join(SRC, "hooks", "use-semantic-model-query.ts"), "");
fs.writeFileSync(path.join(APP, "rayfin", "rayfin.yml"), "connectors:\n  - name: budapest\n    type: fabric-semanticmodel\n");

// 2 die echte CLI
const cli = spawnSync("node", ["dwg.mjs", "app", "page", "--app", APP, "--spec", SPEC, "--connector", "budapest", "--model", MODEL], { cwd: DWG, encoding: "utf8" });
if (cli.status !== 0) { console.error(`${cli.stdout}${cli.stderr}`); process.exit(1); }
const apps = fs.readdirSync(path.join(SRC, "dwg", "apps")).filter(f => /\.tsx?$/.test(f));
console.log(`dwg app page ok (${secs()}), app module ${apps[0]}`);

// 3 Bündel wie app/test/budapest-e2e.mjs: der Konnektor-Hook wird durch Mini-DAX ersetzt
const withExt = p => [".tsx", ".ts", ""].map(e => p + e).find(f => fs.existsSync(f)) ?? p;
const resolve = {
    name: "harness-resolve",
    setup(build) {
        build.onResolve({ filter: /^@\/hooks\/use-semantic-model-query$/ }, () => ({ path: path.join(TEST, "harness", "mock-minidax.ts") }));
        build.onResolve({ filter: /^@app\// }, a => ({ path: withExt(path.join(SRC, a.path.slice(5))) }));
        build.onResolve({ filter: /^@shell$/ }, () => ({ path: path.join(SRC, "dwg", "apps", apps[0]) }));
        build.onResolve({ filter: /^@dataset$/ }, () => ({ path: path.join(TEST, "datasets", "budapest.mjs") }));
    },
};
const singleReact = { name: "single-react", setup(build) { build.onResolve({ filter: /^react(-dom)?(\/.*)?$/ }, a => ({ path: req.resolve(a.path) })); } };
fs.mkdirSync(HARNESS, { recursive: true });
await esbuild.build({
    entryPoints: [path.join(TEST, "harness", "shell-main.tsx")], bundle: true, format: "esm", splitting: true, outdir: HARNESS,
    jsx: "automatic", plugins: [singleReact, resolve], define: { "process.env.NODE_ENV": '"production"' }, logLevel: "warning",
});
fs.writeFileSync(path.join(HARNESS, "index.html"),
    '<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Data Bash demo · local preview</title>' +
    '<style>html,body,#root{margin:0;height:100%}body{font-family:Geist,"Segoe UI",system-ui,sans-serif}</style></head>' +
    '<body><div id="root"></div><script type="module" src="shell-main.js"></script></body></html>');
console.log(`bundle ok (${secs()})`);

// 4 lokaler Server und Screenshots
const server = http.createServer((q, res) => {
    const p = path.join(HARNESS, decodeURIComponent(new URL(q.url, "http://x").pathname));
    if (!p.startsWith(HARNESS) || !fs.existsSync(p) || fs.statSync(p).isDirectory()) { res.writeHead(404).end(); return; }
    res.writeHead(200, { "content-type": p.endsWith(".js") ? "text/javascript" : "text/html" });
    fs.createReadStream(p).pipe(res);
});
await new Promise(r => server.listen(has("open") ? 8765 : 0, "127.0.0.1", r));
const base = `http://127.0.0.1:${server.address().port}/index.html`;
const browser = await chromium.launch();
const context = await browser.newContext({ viewport: { width: 1920, height: 1080 }, locale: "en-US" });
const page = await context.newPage();
const errors = [];
page.on("pageerror", e => errors.push(e.message));
page.on("console", m => { if (m.type() === "error") { errors.push(m.text()); } });
const settle = async () => {
    await page.waitForTimeout(400);
    await page.waitForFunction(() => [...document.querySelectorAll("[data-dwg-tile]")].length > 0
        && [...document.querySelectorAll("[data-dwg-tile]")].every(t => t.querySelector("svg") || t.querySelector("[role=alert]")), null, { timeout: 30000 }).catch(() => {});
    await page.waitForTimeout(600);
};
await page.goto(base); await settle();
await page.click("[data-dwg-menu-toggle]").catch(() => {});
await page.waitForSelector("[data-dwg-menu]", { timeout: 5000 }).catch(() => {});
const pages = await page.$$eval("[data-dwg-menu] a[href]", els => els.map(e => ({ id: e.getAttribute("href").replace(/^.*#/, ""), name: e.textContent.trim() })));
let bad = 0;
for (const [i, pg] of pages.entries()) {
    await page.goto(`${base}#${pg.id}`); await page.reload(); await settle();
    const tiles = await page.$$eval("[data-dwg-tile]", els => els.map(e => ({ id: e.dataset.dwgTile, svg: e.querySelectorAll("svg *").length, alert: e.querySelector("[role=alert]")?.textContent ?? "" })));
    const ok = tiles.length > 0 && tiles.every(t => t.svg > 20 && !t.alert);
    if (!ok) { bad++; }
    const file = path.join(OUT, `${String(i + 1).padStart(2, "0")}-${pg.id}.png`);
    await page.screenshot({ path: file });
    console.log(`${ok ? "ok  " : "FAIL"} ${pg.name} · ${tiles.length} tiles · ${file}${tiles.filter(t => t.alert).map(t => " · " + t.alert.slice(0, 200)).join("")}`);
    if (has("dark")) { await page.click("#theme"); await settle(); await page.screenshot({ path: file.replace(/\.png$/, "-dark.png") }); await page.click("#theme"); await settle(); }
}
if (errors.length) { bad++; console.log("console errors:", errors.slice(0, 5).join(" | ")); }
await browser.close();
console.log(`${pages.length - Math.min(bad, pages.length)}/${pages.length} pages without findings (${secs()})`);

if (has("open")) {
    console.log(`\nLocal preview: ${base}\nPress Enter to stop the server.`);
    spawn("cmd", ["/c", "start", "", base], { detached: true, stdio: "ignore" }).unref();
    await new Promise(r => process.stdin.once("data", r));
}
server.close();
process.exit(bad ? 1 : 0);
