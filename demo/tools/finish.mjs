// What `dwg mockup import` cannot know (MockupKitchen 0.12.1), as one small, readable script.
// On stage this stands for "open the JSON and add a few things". Each step says why.
// Works with both dwg states: on dwg-cli bb8d188 all six steps apply; from commit 303bbe3 on, the import sets the
// language and leaves the variance colours out itself, and this script says so instead of doing it again.
//
//   node finish.mjs <app-spec.json> [<out.json>]        (without <out> the file is changed in place)
//
// Model: "Budapest BI Forum" (PnL ChartkitchenDemoKit.SemanticModel). Pages: Revenue (ChartKitchen), Group P&L (P&L Statement).
import fs from "node:fs";
import path from "node:path";

const [, , inFile, outFile = inFile] = process.argv;
if (!inFile) { console.error("usage: node finish.mjs <app-spec.json> [<out.json>]"); process.exit(2); }
const spec = JSON.parse(fs.readFileSync(path.resolve(inFile), "utf8"));
const done = [], already = [];
const tiles = spec.pages.flatMap(p => p.tiles);
const pnlPage = spec.pages.find(p => p.tiles.some(t => t.visual === "pnl"));
const pnl = pnlPage?.tiles.find(t => t.visual === "pnl");
if (!pnl) { console.error("No P&L tile in the spec. Is this the export with the two demo pages?"); process.exit(1); }

// 1 Language: "en" switches the shell and the visuals to en-US. Older dwg does not read meta.lang of the mockup.
if (spec.lang === "en") { already.push("language"); }
else { spec.lang = "en"; done.push('"lang": "en"  (shell and numbers in en-US)'); }

// 2 Slicer label: the column is called Jahr in the model, the filter zone of the mockup has no field for a label.
const year = (spec.slicers ?? []).find(s => s.column === "'dim-datum'[Jahr]");
if (year && year.label !== "Year") { year.label = "Year"; done.push('slicer label "Jahr" → "Year"'); }
else if (year) { already.push("slicer label"); }

// 3 Fixed page filters: MockupKitchen knows slicers and saved filters, not fixed filters.
//   Period Status = Actual: otherwise plan and prior year run over twelve months against ten actual months.
//   Statement = Income statement: otherwise balance sheet and cash flow sit in the same table.
const ACTUAL = { column: "'dim-datum'[Period Status]", values: ["Actual"] };
for (const p of spec.pages) { p.filters = [ACTUAL]; }
pnlPage.filters = [{ column: "'dim-konten'[Statement]", values: ["Income statement"] }, ACTUAL];
done.push("page filters: Period Status = Actual (both pages), Statement = Income statement (P&L page)");

// 4 Account roles of the P&L: the mockup binds rows and scenarios, the visual also needs the logic columns of the
//   account dimension (sign trio, row type is already bound, formula, sort order, comment).
Object.assign(pnl.bindings, {
    account: "'dim-konten'[AccountID]", accountName: "'dim-konten'[Name EN]", sortOrder: "'dim-konten'[SortOrder]",
    formulaDef: "'dim-konten'[FormulaDef EN]", signConvention: "'dim-konten'[SignConvention]",
    displayInvert: "'dim-konten'[DisplayInvert]", varianceInvert: "'dim-konten'[VarianceInvert]", comment: "'dim-konten'[Comment EN]",
});
delete pnl.sortBy;   // the order comes from sortOrder
done.push("P&L tile: eight account roles (account, name, sort order, formula, sign trio, comment)");

// 5 Colours: older dwg passes the variance colours of the mockup as text, the visual then draws the variances black.
//   Without them the visual uses its own defaults (favourable teal, unfavourable red).
let colours = 0;
for (const t of tiles) {
    const c = t.objects?.colors;
    if (!c) { continue; }
    for (const k of ["goodColor", "badColor"]) { if (typeof c[k] === "string") { delete c[k]; colours++; } }
    if (!Object.keys(c).length) { delete t.objects.colors; }
}
if (colours) { done.push("ChartKitchen tiles: variance colours back to the default of the visual"); } else { already.push("variance colours"); }

// 6 Readable on a stream: units, title lines, and the P&L on level 1 so that it fills the tile.
spec.about = "Data Bash 2026 demo: two pages sketched in MockupKitchen, imported with dwg mockup import, on the semantic model \"Budapest BI Forum\".";
spec.footer = "Synthetic demo data. Presentation inspired by IBCS; IBCS® is a registered trademark of the IBCS Institute.";
spec.visualHeaders = true;
for (const t of tiles.filter(t => t.visual === "chartkitchen")) {
    t.objects = t.objects ?? {};
    t.objects.labels = { ...(t.objects.labels ?? {}), fontPreset: "fullhd", displayUnits: "m" };
    t.objects.ibcsTitle = { show: true, kpi: t.title, period: "January to October 2026" };
}
pnl.objects = pnl.objects ?? {};
pnl.objects.numbers = { ...(pnl.objects.numbers ?? {}), scaling: "m" };
Object.assign(pnl.objects, {
    titleBlock: { show: true, measureLine: "Income statement in million EUR", unitLine: "DWG Industries SE · nine companies · seven currencies", periodLine: "January to October 2026 · actual vs prior year and plan" },
    style: { fontPreset: "fullhd", density: "compact" },
    toolbar: { show: true, showLegend: true, foldable: true },
    hierarchy: { defaultLevel: 1 },
});
done.push("readable on a stream: million EUR, title lines in the visuals, P&L on level 1");

fs.writeFileSync(path.resolve(outFile), JSON.stringify(spec, null, 2) + "\n");
console.log(`${path.basename(outFile)}: ${spec.pages.length} pages, ${tiles.length} tiles`);
done.forEach((d, i) => console.log(`  ${i + 1}  ${d}`));
if (already.length) { console.log(`  already done by dwg mockup import: ${already.join(", ")}`); }
