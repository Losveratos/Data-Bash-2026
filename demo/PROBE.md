> Befunde der lokalen Probe vom 1.12.2026 (Browser-Skript gegen MockupKitchen 0.12.1, dwg cli bb8d188, ohne Fabric).
> Der Arbeitsordner `<probe>` mit Skripten, Zwischenständen und allen Bildern liegt nur lokal (`demo\probe`, nicht im
> Repository). Was daraus ins Drehbuch ging: `DEMO.md`, `tools\finish.mjs`, `tools\preview.mjs`, `spec\`, `shots\`.

# Data Bash 5.12.2026 · Probe des Demo-Wegs MockupKitchen → dwg → App-Seite (lokal, ohne Fabric)

Stand 1.12.2026. MockupKitchen 0.12.1 (Kitchen `origin/main` 53386e4, Kopie im Scratchpad), dwg-Worktree
`%USERPROFILE%\Desktop\PnL Demo\dwg-cli-databash-1205` (bb8d188, danach `git status` leer), Node 22.16,
Python 3.13.5, Chromium aus Playwright 1.56.1. Nichts deployt, nichts committet, nichts gepusht.

Kennzeichen: **[gesehen]** = selbst ausgeführt und im Bild oder in der Ausgabe gesehen. **[Code]** = aus Code oder Doku
geschlossen. **[Schätzung]** = nicht gemessen.

## Kurzfassung

- Der Weg trägt: Export `mockup-spec.json` → `dwg mockup import` → Patch → `lint` → `check` → `dwg app page` →
  Browser-Test, 23 von 23 Prüfungen grün, beide Seiten hell und dunkel, englisch, en-US, keine Konsolenfehler. [gesehen]
- Ohne Handarbeit geht es nicht: die importierte Spec rendert deutsch, die P&L-Kachel bricht im Mini-DAX ab,
  die Abweichungen sind schwarz. Acht Patch-Schritte, davon sechs Pflicht (Abschnitt c).
- `visualTemplate`: kommt an. ChartKitchen über den mitgelieferten Konverter des Skills, P&L über `customVisualProps`.
  Die Notiz im README der MockupKitchen ist für bb8d188 überholt (Abschnitt d).
- MockupKitchen live: rund 85 Klicks, 22 Texteingaben, 2 Ziehvorgänge. Geübt etwa 6 bis 7 Minuten ohne Reden.
  [Schätzung]

## a) Geprüfter Weg mit Befehlen und Zeiten

Arbeitsordner der Probe: `<probe>` (unten `<probe>`).
Modell: `%USERPROFILE%\Desktop\PnL Demo\PnL ChartkitchenDemoKit.SemanticModel` (unten `<modell>`).
Alle dwg-Befehle im Worktree ausführen. Zeiten: Wanduhr mit Node-Start, je Befehl drei Läufe (`<probe>\timings.json`).

| Nr | Schritt | Befehl | Zeit [gesehen] |
|---|---|---|---|
| 1 | Export | Knopf „Export for Claude Code“ → Reiter „mockup-spec.json“ → „Download file“. Datei heißt `mockup-spec.json` | Klickweg, siehe b |
| 2 | Import | `node dwg.mjs mockup import --in "<probe>\export\mockup-spec.json" --out "<probe>\spec\app-spec.imported.json" --model "<modell>"` | 2,4 bis 3,2 s |
| 3 | Patch | `node "<probe>\scripts\02-patch-spec.mjs" --in "<probe>\spec\app-spec.imported.json" --out "<probe>\spec\app-spec.polish.json" --level polish` (ohne `--level`: nur Pflicht, nach `app-spec.json`) | 0,23 s |
| 4 | lint | `node dwg.mjs lint --spec "<probe>\spec\app-spec.polish.json"` | 0,5 s |
| 5 | check | `node dwg.mjs check --spec "<probe>\spec\app-spec.polish.json" --model "<modell>"` | 0,5 bis 0,8 s |
| 6 | App-Seite | `node dwg.mjs app page --app "<probe>\app\c-polish" --spec "<probe>\spec\app-spec.polish.json" --connector budapest --model "<modell>"` | 0,5 bis 1,4 s |
| 7 | Browser-Test | `node "<probe>\scripts\03-render.mjs" --spec ../spec/app-spec.polish.json --name c-polish --no 43` (aus `<probe>\scripts`; legt die Minimal-App an, ruft Schritt 6 selbst, bündelt, rendert, prüft) | 29 s gesamt |

Aufteilung von Schritt 7: Bundle mit esbuild 1,9 bis 5,4 s, je Seite 1,3 bis 2,4 s vom Aufruf bis gerendert (darin
1,0 s feste Wartezeit des Skripts), Rest Browserstart, Screenshots, Dark Mode.

Ausgaben wörtlich [gesehen]:

- Import: `app-spec.imported.json: 2 Seiten, 3 Kacheln, 2 Slicer`, `Hinweise (1): Mockup „Revenue“: “Revenue vs prior
  year by month”: scenario AC/PY, but “Revenue FC” (FC) is bound. Align the reference or the scenario.`,
  `dwg lint: 0 Fehler, 0 Warnungen, 0 Hinweise`, danach die Zeile `Weiter: node dwg.mjs app page --app <Rayfin-App> …`.
- lint (alle drei Fassungen): `0 Fehler, 0 Warnungen, 0 Hinweise.`
- check auf der importierten Spec: `2 Seiten, 3 Kacheln, 0 Fehler, 0 Warnungen, 0 Hinweise`.
- check nach dem Patch: `0 Fehler, 2 Warnungen`, beide `Warnung TIME_FILTER: Seite „…“, Filter 'dim-datum'[Period
  Status] = "Actual": fester Zeitraumwert. … Soll der Zeitraum wählbar sein: Slicer mit Vorgabe …`. Exit 0.
  Die Referenz `specs/budapest-demo.json` hat denselben festen Filter.
- app page: Liste der geschriebenen Dateien (`src/dwg/pages/revenue.ts`, `group-p-l.ts`,
  `src/dwg/apps/data-bash-demo.ts`, `fabscan.json`), dann der Einbindehinweis für `App.tsx`.
- Alle Ausgaben der dwg cli sind deutsch (Hinweise, lint, check, app page). Für einen englischen Stream einplanen.

Browser-Test, drei Fassungen [gesehen], Ergebnis je Lauf in `<probe>\render-<lauf>.json`:

| Lauf | Spec | Ergebnis |
|---|---|---|
| a-imported | Import ohne Patch | 12 von 23. Rahmen deutsch (`lang` fehlt), Zahlen 3,8 %, P&L-Kachel: „Mini-DAX: Spalte 'dim-konten'[L1 Sort] fehlt“, Abweichungen schwarz, Plan über zwölf Monate gegen Ist über zehn (alle ΔPL negativ) |
| b-minimal | Pflicht-Patch | 23 von 23. Fachlich richtig, P&L mit Ebene 2 sehr klein, keine Titelzeilen im Visual |
| c-polish | Pflicht plus Politur | 23 von 23. Titelzeilen, Schrift Full HD, P&L füllt die Kachel. Das ist die Fassung für die Bühne |
| ref | `specs/budapest-demo.json` | 35 von 35, drei Seiten, als Vergleich |

Geprüft je Seite: Kacheln mit SVG und ohne Fehlermeldung, eine DAX-Abfrage je Kachel, `lang="en"` am Rahmen, Filters,
Reset, Headers englisch, keine deutschen Wörter in Rahmen, Visuals, aria-label und title, Slicer Year = 2026 und
Region = All, Zahlen en-US, keine Konsolenfehler, Dark Mode. Kontrollwerte in der P&L wie im Test des Repos: Net revenue
PY 2 498.1, PL 2 782.1, AC 2 817.6, Gross profit 942.8, EBITDA 400.5, Net income 151.6.

Hinweis zu den Bildern: Untertitel „Browser test with the demo data set (Mini-DAX)“ und der Knopf „Light / Dark“
kommen aus dem Testrahmen des Repos (`app/test/harness/shell-main.tsx`), nicht aus der App.

## b) Klickweg MockupKitchen (englische Oberfläche)

Zählung aus dem Skript `01-mockupkitchen.mjs` (`<probe>\export\klicks.json`), Klicks in Titel- und Untertitelfelder
von Hand dazugezählt. Dauer für einen geübten Menschen ohne Reden [Schätzung]; die Maschine braucht 64 s.

**Start-Assistent: 15 Klicks, etwa 45 s**

1. Seite öffnen, Dialog „Neues Projekt“ steht. „English“ oben rechts (entfällt, wenn die Sprache schon gemerkt ist).
2. „Fabric App“ → „Next“.
3. „Full HD“ ist Vorgabe → „Next“.
4. „Own model (TMDL)“ → „Choose folder …“ → im Systemdialog den Ordner `definition` des Modells wählen. Kennzeichen
   danach: „definition: 12 tables, 92 measures“ → „Next“.
5. „Free grid“ → „Next“.
6. „1 page“ → „Next“. Der Assistent kennt nur 1 oder 3 Seiten.
7. „Left“ (Filter links, so steht das Panel auch in der dwg-Shell) → „Next“.
8. Vorschau → „Create“. Beim ersten Start das Tour-Angebot mit „Later“ schließen.

**Seite „Revenue“: 35 Klicks, 9 Texteingaben, etwa 2:30 bis 3:00 min**

9. Stift am Seitenreiter → im Browser-Dialog „Revenue“ → Enter.
10. Untere Reihe entfernen: Kachel unten rechts anklicken → „Remove tile“, dasselbe unten links. Die oberen Kacheln
    füllen die Höhe (774 × 894 px, dieselben Rechtecke wie Seite „Plan gap“ der Referenz).
11. Linke Kachel anklicken → „Templates“ → Schalter „IBCS-inspired Templates“ an (wird gemerkt) → „Selected tile only“
    → zur Gruppe „Rankings vs. plan“ rollen → Karte **C04**.
12. „Set up“ an der Kachel. Rolle Category ist markiert: Suche „short“ → „Short name“.
13. Rolle „AC · actual“ anklicken → Suche „revenue“ → „Revenue AC“ (ersetzt das vorbelegte „AC“).
14. Bei „Reference“ das × an „PL“ → Rolle anklicken → „Revenue PL“.
15. In das Titelfeld klicken, tippen, in das Untertitelfeld klicken, tippen → „Done“.
16. Rechte Kachel anklicken → „Templates“ → „Selected tile only“ → Karte **C03** (Gruppe „Time series“, oben).
17. „Set up“: Suche „month short“ → „Month Short“. Rolle AC → Suche „revenue“ → „Revenue AC“. × an „PY“ → Rolle
    „Reference“ → „Revenue PY“ → „Revenue FC“ (als zweiter Bezug, siehe c 9). Titel, Untertitel → „Done“.

**Seite „Group P&L“: 27 Klicks, 6 Texteingaben, etwa 2:00 min**

18. „+ Page“ → Stift → „Group P&L“ → Enter. Die neue Seite hat wieder 2 × 2 Kacheln.
19. Dreimal: leere Kachel anklicken → „Remove tile“. Eine Kachel über die ganze Seite bleibt (1566 × 894 px).
20. Kachel anklicken → „Templates“ → Filter „P&L Statement“ → „Selected tile only“ → Karte **T03A**.
21. „Set up“: Rolle Rows ist markiert. Suche „ EN“ (mit Leerzeichen) → „L1 EN“, „L2 EN“, „L3 EN“, „L4 EN“.
22. Vorschlag „+ AC“ anklicken. Rolle „Reference“ anklicken → Suche „PY“ → „PY“ → Suche „PL“ → „PL“.
    Vorschläge „+ FC“ und „+ RowType“ anklicken. Titel, Untertitel → „Done“.

**Slicer und Rahmen: 5 Klicks, 7 Texteingaben, 2 Ziehvorgänge, 1 Auswahl, etwa 1:00 min**

23. Im Modell links „Jahr“ suchen → `dim-datum` „Jahr“ in den Bereich FILTERS ziehen. „Region“ suchen →
    `dim-region` „Region“ hineinziehen. Suche leeren.
24. Reiter „Zones“: beim Slicer Jahr die Vorgabe „2026“ eintragen, beim Slicer Region die Art „List“ wählen
    (List ergibt Mehrfachauswahl in der App).
25. Bei „Saved filters“ beide Demo-Chips mit × entfernen (sonst vier Hinweise im Import).
26. Kopfband: Titel und Untertitel, oben links den Projektnamen (wird der App-Name; Titel und Name gleich halten,
    sonst ein Hinweis im Import).

**Export: 3 Klicks, etwa 10 s**

27. „Export for Claude Code“ → Reiter „mockup-spec.json“ → „Download file“.

Summe: rund 85 Klicks, 22 Texteingaben, 2 Ziehvorgänge. Kürzen lässt sich bei Titeln und Kopfband (Schritte 15, 17,
22, 26: minus 8 Klicks, minus 9 Eingaben); die Templates bringen englische Titel mit.

Kürzester gangbarer Weg für die P&L-Rollen: Die Konto-Rollen gibt es in der MockupKitchen nicht (siehe c 5). Sie
kommen nach dem Import per Patch in die Spec. `dwg tile add --template T03A --model …` ist kein Ersatz: der Probelauf
(`--dry-run`) schlägt die deutschen Spalten vor (`L1` bis `L6`, `Name`, `FormulaDef`) und findet AC, PY, PL nicht ohne
`--measure`. [gesehen]

## c) Was nicht ging oder Handarbeit braucht

**Patch nach dem Import** (`<probe>\scripts\02-patch-spec.mjs`, Nummern wie in dessen Ausgabe)

| Nr | Schritt | Art | Ursache |
|---|---|---|---|
| 1 | `"lang": "en"` | Pflicht [gesehen] | `mockup/lib/import.mjs` Zeile 88 ruft den Konverter fest mit `--lang de`, `buildSpec` setzt nie `spec.lang`. `meta.lang: "en"` steht im Export und wird nicht gelesen |
| 2 | Slicer-Label „Jahr“ → „Year“ | Pflicht [gesehen] | Die Spalte heißt deutsch, der Reiter Zones hat kein Feld für die Beschriftung. Import nimmt `s.alias \|\| s.name` |
| 3 | Seitenfilter `'dim-datum'[Period Status]` = Actual | Pflicht [gesehen] | Feste Seitenfilter gibt es in der MockupKitchen nicht. Ohne ihn: Plan über zwölf Monate gegen Ist über zehn |
| 4 | Seitenfilter `'dim-konten'[Statement]` = Income statement | Pflicht [Code] | Der Kontenplan trägt alle drei Abschlüsse. Nicht einzeln ohne Filter gerendert |
| 5 | Acht Konto-Rollen der P&L (account, accountName, sortOrder, formulaDef, signConvention, displayInvert, varianceInvert, comment) | Pflicht [Code] | `assets/mockup/catalog.js` Zeile 160: `pnlmega` kennt nur rows, period, ac, ref, fc, rowType. Die Template-Karte sagt es selbst. Nicht einzeln ohne die Rollen gerendert, nur im Paket mit richtigen Kontrollwerten |
| 6 | `sortBy` der P&L-Kachel entfernen | Pflicht für den lokalen Test [gesehen] | Import ergänzt `'L1 EN'` → `'L1 Sort'` aus dem Modell (import.mjs Zeile 279). `L1 Sort` ist eine berechnete Spalte und fehlt im Mini-DAX-Datensatz. Gegen Fabric nicht geprüft |
| 7 | `numbers.scaling: "m"` | Politur [Code] | Template setzt nur `decimals`. Laut AGENT-GUIDE schaltet `auto` ab 50 Mio. selbst auf m. Nicht einzeln geprüft |
| 8 | `objects.colors` der ChartKitchen-Kacheln löschen | Pflicht [gesehen] | Siehe unten |
| 9 | `about`, `footer`, `visualHeaders` | Politur | Kommen nicht aus dem Mockup |
| 10 | `labels.fontPreset: "fullhd"`, `displayUnits: "m"`, `ibcsTitle` (show, kpi, period) | Politur [gesehen] | Import schreibt `compact` und `auto`; `ibcsTitle.show` und `.kpi` wirft er bewusst weg (import.mjs Zeile 28, `CK_DROP`). Ohne `ibcsTitle` hat die Kachel keine Titelzeile. Der Untertitel aus dem Mockup kommt nirgends an |
| 11 | P&L: `hierarchy.defaultLevel: 1`, dazu `titleBlock`, `style`, `toolbar` | Politur, für die Bühne nötig [gesehen] | Siehe unten |

**Farben (zu 8):** Der Konverter schreibt `colors.goodColor` und `colors.badColor` als Hex-Text
(`mockup/vendor/skill/scripts/mockup_to_pbir.py` Zeilen 2652 und 2653). `import.mjs` reicht sie unverändert durch
(`nest()`, `CK_DROP` in Zeile 28 nennt sie nicht). Das Visual erwartet die Füllform `{ "solid": { "color": "#…" } }`
und zeichnet mit Text alle Abweichungen schwarz. Kleinster Workaround: `objects.colors` löschen, die Vorgaben des
Visuals sind dieselben Farben. [gesehen, Bild 41 gegen 42]

**P&L-Größe (zu 11):** Die App setzt `layout.maximize` selbst (`app/templates/dwg-page.ts` Zeile 601 bis 609,
`fitToTile`) und passt Schrift und Zeilen an die Kachelhöhe an. Mit Ebene 2 (Vorgabe des Visuals, auch in der
Referenz) sind es rund 55 Zeilen, die Schrift fällt auf die Untergrenze. Auch die Referenz ist im selben Rahmen so
klein (Bild 44-ref-2). **`hierarchy.defaultLevel: 1` allein reicht**: 18 Zeilen, die Tabelle füllt die Kachel, auch
ohne `fontPreset` (einzeln geprüft). Bild: `43-c-polish-2-group-p-l-light.png`. Wer live auf- und zuklappen will,
übernimmt den Block `options` (Rows L1, L2, L3, All) aus der Referenz; nicht geprüft.

**MockupKitchen**

- Templates mit eigenem Modell binden nach Namen und treffen daneben: C04 und C03 bekommen die GuV-Measures `AC`,
  `PL`, `PY`, die Vorschläge für die Kategorie sind Gesellschaft, Company, Region. Jede Rolle von Hand setzen. [gesehen]
- „Suggest fields“ bei der P&L füllt sechs Rollen, zwei davon falsch (Rows = Gesellschaft, Period = Monat). Der
  Weg oben ohne den Knopf ist gleich lang und zeigt nichts Falsches. [gesehen]
- Rolle „FC“ von C03 ist eine 1/0-Spalte (FC flag), keine Kennzahl. `Revenue FC` geht nur als zweiter Bezug hinein.
  Folge: Warnung `SCENARIO_REF_MISMATCH` im Export-Dialog und als einziger Hinweis im Import. Der Import ordnet
  trotzdem richtig zu (`forecast`). Mit dem Filter Period Status = Actual sieht man die FC-Monate ohnehin nicht. Wer
  die Warnung nicht zeigen will, lässt `Revenue FC` weg. [gesehen]
- Im Dialog „Set up visual“ nicht mit Tab vom Titel zum Untertitel: der Dialog baut nach dem Titel neu auf, der Fokus
  fällt auf die Seite, die Eingabe geht verloren. Mit Klick ins Feld geht es. (`studio.js` Zeile 330 ff.) [gesehen]
- Zwei Seiten gibt es im Assistenten nicht. „+ Page“ bringt wieder 2 × 2, das kostet drei Löschvorgänge. [gesehen]
- Das Ziel Fabric App legt zwei Demo-Chips an („Current year: Year = 2026“, „Top regions“). Bleiben sie, meldet der
  Import vier Hinweise („… ohne Feld oder Werte (Feld = Wert, Wert), weggelassen.“). [gesehen,
  `spec\import-output-keep-chips.txt`]
- Der Export-Dialog spricht auch beim Ziel Fabric App vom PBIP-Ordner und vom Skill mockup-to-powerbi; der Prompt
  für Claude Code beschreibt den Power-BI-Weg. Auf der Bühne nur den Reiter „mockup-spec.json“ zeigen. [gesehen, Bild 26]

**Vergleich importierte Spec gegen `specs/budapest-demo.json`** [gesehen]

- Gleich: alle drei Rechtecke, Bindungen der beiden ChartKitchen-Kacheln, `sortBy` (aus dem Modell), alle
  `chart`-Schalter der Templates C04 und C03, bei der P&L levels, ac, py, pl, fc, rowType, alle 28 `columns`-Schalter
  von T03A, `numbers.decimals`, `showItemsWithNoData`.
- Mehr als die Referenz: `chart.invert`, `smartStart`, `showTotal`, `labels.show`, `labels.roundedZero`,
  `scale.capOutliers`, `colors` (Fehler), bei der P&L `structureTotal`, `keepBlockOrder`, `reportMonth`,
  `numbers.pctDecimals`, `sortBy`.
- Fehlt: `lang`, `about`, `footer`, `visualHeaders`, je Seite `id` (wird aus dem Namen gebildet: `revenue`,
  `group-p-l`), `group`, `description`, `background`, `filters`; je ChartKitchen-Kachel `ibcsTitle`, `displayNames`;
  bei der P&L acht Rollen, `numbers.scaling`, `titleBlock`, `style`, `hierarchy`, `toolbar`, `options`.
  Slicer: zwei statt sechs (so gebaut), Region bekommt `sortBy` aus dem Modell.

## d) Stand zu `visualTemplate` im Import

- Der JavaScript-Teil von dwg liest `visualTemplate` nicht (kein Treffer in `mockup/lib`). [gesehen]
- Trotzdem kommen die Template-Einstellungen an, weil der Import den Konverter des Skills aufruft und der im
  Worktree mitgelieferte Stand `ck_template_settings` hat (`mockup/vendor/skill/scripts/mockup_to_pbir.py` Zeile 2514,
  benutzt in 2722 und 2744). Beleg in der importierten Spec: `chart.template` und `templateApplied` C04 bzw. C03,
  dazu `labels.roundedZero: "plain"` und `scale.capOutliers: "pins"`, die nur in `visualTemplate.objects` stehen.
  [gesehen]
- P&L: die MockupKitchen schreibt dieselben Werte flach nach `customVisualProps`, der Import übernimmt sie als
  `objects.columns` und `objects.numbers` (T03A vollständig). [gesehen]
- Praktisch heißt das: Die offene Notiz im README der MockupKitchen 0.11 („`dwg mockup import` liest `visualTemplate`
  noch nicht“) gilt für bb8d188 nicht mehr. Offen ist nur die Farbform aus Abschnitt c.
- Der mitgelieferte Konverter ist nicht der von Kitchen `origin/main` (Hash verschieden; `mockup/vendor/manifest.json`
  nennt Kitchen-Zweig `claude/pixelgrid-base`, Commit cddc677). `dwg mockup build` habe ich nicht ausgeführt.

## e) Dateien in `<probe>`

- `scripts\lib.mjs`, `01-mockupkitchen.mjs` (Klickweg, Export, Bilder 01 bis 27; `--keep-chips` für die Variante mit
  Demo-Chips), `02-patch-spec.mjs`, `03-render.mjs`, `04-timings.mjs`.
- `export\mockup-spec.json` (specHash a8cedac6), `export\export-dialog.txt`, `export\klicks.json`,
  `export\all\` (was „Download all files“ liefert: mockup-spec.json, AGENT-BRIEF.md, WORKSHOP-DOKU.md, zwei
  pbir-visuals-Dateien, zwei Seiten-PNG).
- `export-keep-chips\` (derselbe Weg mit den Demo-Chips).
- `spec\app-spec.imported.json`, `spec\app-spec.json` (Pflicht), `spec\app-spec.polish.json` (Bühne), dazu die
  Ausgaben `import-output.txt`, `import-output-keep-chips.txt`, `patch-*-output.txt`, `lint-*.txt`, `check-*.txt`.
- `timings.json`, `render-a-imported.json`, `render-b-minimal.json`, `render-c-polish.json`, `render-ref.json`,
  `render-b-keepcolors.json`.
- `app\<lauf>\` je Lauf die Minimal-App mit dem Code aus `dwg app page` und dem Bundle unter `_harness\`.
- `shots\`, alle 1920 × 1080:
  - 01 bis 08 Assistent, 09 bis 17 Seite Revenue (11 und 15 Template-Dialog, 13, 14, 16 Dialog „Set up visual“),
    18 bis 22 Seite Group P&L, 23 Zones, 24 und 25 fertige Seiten, 26 und 27 Export-Dialog.
  - 40 importiert ohne Patch, 41 Pflicht-Patch mit den Farben des Imports (schwarz; aus dem ersten Lauf),
    42 Pflicht-Patch, **43 Bühnenfassung** (Rückfallbilder: `43-c-polish-1-revenue-light.png`, `-dark.png`,
    `43-c-polish-2-group-p-l-light.png`, `-dark.png`), 44 Referenz mit drei Seiten.

## f) Nicht geprüft, nicht gemessen

- Kein echter Mensch am Browser: Dauer und Klickzahl sind gezählt bzw. geschätzt. Der Ordnerdialog des Systems und
  die Rückfrage des Browsers beim Hochladen eines Ordners laufen in Playwright nicht; ebenso der Download in den
  Ordner Downloads (zweiter Export heißt dort vermutlich `mockup-spec (1).json`).
- Nichts gegen Fabric: kein `rayfin up`, kein echter Konnektor, kein Vite-Build einer echten Rayfin-App. `sortBy`
  auf `L1 Sort` gegen das echte Modell ist offen.
- Bedienung in der gerenderten App nicht geklickt (Slicer Region, Querfilter, Filter-Panel einklappen, Kopfzeilen);
  das prüft `app/test/budapest-e2e.mjs` nur für die Referenz, den Test habe ich nicht laufen lassen. `npm test` nicht.
- Patch-Schritte 4, 5 und 7 nicht einzeln weggelassen. Idee ohne Prüfung: Period Status in der MockupKitchen als
  Slicer mit Vorgabe „Actual“ anlegen, dann entfällt Schritt 3 und die Warnung TIME_FILTER.
- Der Power-BI-Weg (`dwg pbip`), das Handy-Format und der Block `options` der Referenz sind nicht Teil der Probe.
- Die Ursache der schwarzen Abweichungen im Visual-Code selbst habe ich nicht gesucht, nur die beiden Formen
  gegeneinander gerendert.
