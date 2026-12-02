# Live-Demo · Data Bash 2026 (5.12.2026, online, englisch)

**Aussage:** Das Semantikmodell liegt schon in Fabric. Alles andere entsteht in 30 Minuten vor Publikum: zwei Seiten in
der MockupKitchen skizziert, als Spec exportiert, mit der dwg cli zur Fabric App gemacht, mit der Rayfin CLI deployt,
mit fabscan geprüft. Vorher gibt es keine App, keine Spec und keine Seite.

Stand dieses Drehbuchs: 1.12.2026. Alles Lokale ist geprobt und gemessen. **Der Deploy dieser Demo nach Fabric ist
noch nicht geprobt** (dafür braucht es Michaels Freigabe); die Deploy-Zeiten stammen vom 17.11.2026 mit demselben
Modell und einer App mit drei Seiten. Was gemessen ist und was nicht, steht unten in einer eigenen Tabelle.

Die Darstellung ist an IBCS angelehnt, nicht zertifiziert. Alle Daten sind synthetisch.

## Der ganze Slot: 60 Minuten

Michaels Angabe vom 1.12.2026. Die Demo ist der halbe Slot, die Baustein-Folien davor sind bewusst kurz: je Folie
erst der Satz (Statement), dann aufdecken, dann weiter.

| Zeit | Teil | Folien | Dauer |
| --- | --- | --- | --- |
| 0:00 | Intro | 1 bis 2 | 2 min |
| 0:02 | Why standards | 3 bis 5 | 5 min |
| 0:07 | The components: die Kette, dann acht Bausteine | 6 bis 14 | 12 min, gut eine Minute je Folie |
| 0:19 | Demo live | 15, dann Browser und Terminal | 30 min |
| 0:49 | One run: ein Durchlauf, protokolliert (ZLATY LEV, 1.12.2026) | 16 bis 18 | 3 min |
| 0:52 | What remains | 19 bis 22 | 4 min |
| 0:56 | Fragen | 22 bleibt stehen | 4 min |

Die Zeitmarken im Abschnitt „Ablauf mit Zeitmarken“ zählen ab Beginn der Demo, also ab Minute 20 des Slots.

- **Die Folien 16 bis 18 sind zugleich der stärkste Rückfall:** ein vollständiger Durchlauf von den Rohdaten bis
  zum Deploy, mit Zeiten (49:15 min bis zum ersten Deploy) und einer Änderung nach Feedback (17 min bis zum Deploy).
  Scheitert der Deploy live, mit diesen drei Folien weitermachen; die Belege stehen im Anhang R1 bis R6.
- **Reserve, wenn der erste Teil überzieht:** Folie 5 (IBCS auf einer Seite) nur als Satz zeigen, Baustein 7
  (Power BI) in einem Satz. Das holt zwei bis drei Minuten.
- **Reserve, wenn die Demo überzieht:** fabscan nicht live, sondern Folie F5 (spart eine Minute); „What remains“ auf
  die Folie „Four things you can do on Monday“ kürzen.
- **Das Gerüst früher starten:** Wer mag, startet `.\demo.ps1 -Step scaffold` schon bei Baustein 6 (Fabric App,
  etwa Minute 15 des Slots) und sagt es dort an. Dann ist das Projekt fertig, bevor die Demo beginnt, und der Puffer
  in Schritt 3 wächst von sechs auf elf Minuten. Die Demo beginnt dann trotzdem bei null: Es gibt noch keine Spec,
  keine Seite, keinen Konnektor.

## Vorschlag: Modell und Seiten

**Modell: „Budapest BI Forum“** (lokal als TMDL: `%USERPROFILE%\Desktop\PnL Demo\PnL ChartkitchenDemoKit.SemanticModel`).

- Englische Feldnamen und englische Inhalte (DWG Industries SE, neun Gesellschaften, sieben Währungen), 12 Tabellen,
  92 Measures. Die Bedienung der App schaltet `"lang": "en"` um, die Zahlen kommen in en-US.
- Es liegt schon in Fabric und war am 17.11.2026 schon einmal Quelle einer mit dwg erzeugten App.
- Im dwg-Repo gibt es dazu einen Mini-DAX-Datensatz (`app/test/datasets/budapest.mjs`). Darum lässt sich die Demo
  lokal ohne Fabric proben, und Schritt 3 zeigt die Seiten schon vor dem Deploy.
- Nicht ideal: einzelne Spalten heißen deutsch (`Jahr`, `Währung`, `Sortierung`). Sichtbar wird davon nur das Etikett
  des Jahres-Slicers, das der Feinschliff auf „Year“ setzt.

Nicht genommen: „ZlatyLev Showcase“ (deutsche Feldnamen und Texte), die Demo-Modelle der MockupKitchen (liegen nicht
in Fabric).

**Zwei Seiten, drei Kacheln, drei Templates:**

| Seite | Kachel | Template | Felder |
| --- | --- | --- | --- |
| Revenue | Revenue vs plan by company | C04 (Balken, ΔPL absolut und in Prozent) | `dim-gesellschaft.Short name`, `Revenue AC`, `Revenue PL` |
| Revenue | Revenue vs prior year by month | C03 (Säulen, ΔPY absolut und in Prozent) | `dim-datum.Month Short`, `Revenue AC`, `Revenue PY`, `Revenue FC` |
| Group P&L | Group P&L | T03A (GuV, AC gegen PY und PL) | `dim-konten.L1 EN` bis `L4 EN`, `AC`, `PY`, `PL`, `FC`, `RowType` |

Dazu zwei Slicer: Jahr (Vorgabe 2026) und Region. Eine dritte Seite (zum Beispiel „Plan gap“ aus der Referenz
`specs/budapest-demo.json` oder eine Handy-Seite) passt nur, wenn die Zeit reicht; geprobt sind die zwei Seiten.

## Vorbedingungen

Am Vorabend und noch einmal 30 Minuten vor dem Slot. `.\demo.ps1` ohne Argumente prüft die lokalen Punkte und ändert
nichts.

| Was | Wie | Erwartet |
| --- | --- | --- |
| Node, npm, Python | `node --version`, `python --version` | Node 22, Python 3 (gemessen mit Node 22.16, npm 10.9, Python 3.13) |
| dwg cli | Worktree `%USERPROFILE%\Desktop\PnL Demo\dwg-cli-databash-1205` auf `origin/main` **e8ef4ba** (seit 1.12. mit dwg-cli#10: Import setzt Sprache und Farben selbst), `npm ci` gelaufen, `node dwg.mjs doctor` ohne Fehler | ChartKitchen 1.61.0.0, P&L 1.11.0.0. Nicht löschen. Anderer Ort: `$env:DWG_CLI`. Die Demo läuft mit beiden Ständen (geprüft 1.12.) |
| Modell als TMDL | Ordner `…\PnL ChartkitchenDemoKit.SemanticModel\definition` griffbereit (für die MockupKitchen) | 12 Tabellen, 92 Measures |
| MockupKitchen | datenwgknowledgekitchen.com/mockup-kitchen.html offen, Sprache English, Schalter „IBCS-inspired Templates“ schon einmal eingeschaltet | Version 0.12.1 oben links |
| Arbeitsordner | `%USERPROFILE%\Desktop\fabric-apps\databash-live` leer, vor allem kein Unterordner `databash-demo` | Anderer Ort: `$env:DATABASH_WORK` |
| Ziel-Workspace | **„DEMO DATA BASH 2026“** (angelegt am 1.12.2026, Trial-Kapazität, North Europe). Die App vom Samstag liegt auf der obersten Ebene, alles aus der Generalprobe im Ordner „Probe“ | Das Modell „Budapest BI Forum“ liegt seit 1.12. ebenfalls hier, mit Daten (siehe `GENERALPROBE.md`, Abschnitt „Das Modell im Demo-Workspace“) |
| IDs | `$env:DATABASH_WS_ID` (Ziel-Workspace) und `$env:DATABASH_MODEL_ID` (Semantikmodell) in beiden Terminals gesetzt: `. .\local.env.ps1` (schreibt `generalprobe.ps1 -Phase preflight`), danach `$env:DATABASH_ITEM = 'Data Bash 2026 demo'` und `Remove-Item Env:DATABASH_WORK` | Die IDs gehören nicht ins Repo |
| Rayfin-Anmeldung | `npx rayfin login` kurz vor dem Slot, `npx rayfin login status` | `login status` zeigt „Signed in“ und die Ablaufzeit („Expires“). Am 17.11. und am 1.12. waren es jeweils rund anderthalb Stunden Restlaufzeit: neu anmelden, wenn weniger als 30 Minuten bleiben |
| Fabric im Browser | Workspace „DEMO DATA BASH 2026“ offen, angemeldet mit dem Konto, das auch `rayfin login` nutzt | Semantikmodell „Budapest BI Forum“ und Ordner „Probe“ sichtbar, sonst nichts |
| Tenant und Kapazität | Schalter „Fabric Apps (preview)“ und „Semantic Model Execute Queries REST API“, Region mit Fabric Apps, Kapazität nicht gedrosselt | Am 17.11. lief es in North Europe. F2 drosselt schnell (429, „capacity exhausted“) |
| fabscan | `pip install "git+https://github.com/Losveratos/PowerBI-Kitchen-.git#subdirectory=fabric-app-scanner"` | `fabscan --version` 0.6.2 oder neuer. Auf dem Demo-Laptop war es am 1.12. nicht installiert |
| Rückfall-App | `%USERPROFILE%\Desktop\fabric-apps\databash-rueckfall\databash-demo` liegt bereit (am 1.12. mit Schritt 0 angelegt: Pakete und Analytics-Paket, kein Konnektor, keine Seiten) | Falls das Gerüst live nicht rechtzeitig fertig wird: `$env:DATABASH_WORK` auf den Ordner `databash-rueckfall` setzen |
| Download-Ordner | keine alte `mockup-spec.json` in `Downloads` | Sonst heißt der Export `mockup-spec (1).json` |
| Zwei Terminals | Windows Terminal, Schrift groß, beide in `…\Data Bash 2026\demo` | Terminal 2 nur für Schritt 0 |
| Rechner ruhig | alle anderen Claude-Sitzungen, Builds und `npm`-Läufe beenden | Am 1.12. zweimal gemessen: Schritt 0 allein 8:47 min (`npm install` 4:25 min); mit parallelen npm-Läufen anderer Sitzungen 32 min (`npm install` 18 min, Analytics-Paket 2 min) |

## Ablauf mit Zeitmarken

| Zeit | Schritt | Wo | Dauer der Befehle |
| --- | --- | --- | --- |
| 0:00 | 0 · Leerer Ordner: Gerüst und Pakete starten | Terminal 2 | 8:47 min im Hintergrund |
| 2:00 | 1 · MockupKitchen: zwei Seiten, Felder binden, Export | Browser | geübt 6 bis 7 min ohne Reden (geschätzt) |
| 12:00 | 2 · Spec: importieren, Feinschliff, prüfen | Terminal 1 | 17 s |
| 15:00 | 3 · App-Seiten: Konnektor, `dwg app page`, lokale Vorschau | Terminal 1, Browser | 2 s plus Vorschau 30 bis 45 s; Konnektor nicht gemessen |
| 20:00 | 4 · Deploy | Terminal 1 | 2:08 min (17.11.) |
| 26:00 | 5 · In Fabric ansehen, dann fabscan | Browser, Terminal 1 | fabscan 36 bis 42 s |
| 30:00 | Ende | | Puffer: rund 2 Minuten in den Schritten 2 und 3 |

### Schritt 0 · Leerer Ordner (0:00 bis 2:00)

Zeigen: den Workspace „DEMO DATA BASH 2026“: das Semantikmodell „Budapest BI Forum“, dazu nur der Ordner „Probe“ mit der
App aus der Generalprobe (die fertige App dort ist zugleich der Rückfall, falls der Deploy live scheitert). Der
Arbeitsordner ist leer. Dann in Terminal 2:

```powershell
.\demo.ps1 -Step scaffold
```

Das führt aus:

```powershell
npx -y '@microsoft/create-rayfin@latest' --project-name databash-demo --template blankapp   # 3:56 min
cd databash-demo
npx -y npm@11 install                                                                       # 4:25 min
node scripts\scaffold.mjs analytics                                                         # 0:26 min (= npm run pack:add -- analytics)
node scripts\scaffold.mjs connectors                                                        # 0:11 min, sonst verdrahtet `rayfin connector add` nichts
```

Sagen: Das ist die einzige lange Wartezeit, und sie gehört npm, nicht dem Playbook. Darum läuft sie jetzt nebenher.

- Der `npm install`, den `create-rayfin` selbst startet, bricht mit „npm install failed with code 1“ ab. Das ist das
  bekannte Problem von npm 10 mit Workspaces und erwartet; npm 11 installiert danach sauber. Das Skript sagt es an.
- Das Gerüst muss bis 15:00 fertig sein (fertig bei etwa 9:00, sechs Minuten Luft).
- **Rückfall:** Ist es bei 15:00 nicht fertig oder gescheitert: `$env:DATABASH_WORK` auf den Ordner mit der
  Rückfall-App setzen und weitermachen. Ehrlich ansagen.

### Schritt 1 · MockupKitchen (2:00 bis 12:00)

Rund 85 Klicks, 22 Eingaben, 2 Ziehvorgänge (gezählt mit einem Browser-Skript; die Maschine braucht 64 s).

1. **Start-Assistent** (15 Klicks): „New“ → Fabric App → Full HD → „Own model (TMDL)“ → „Choose folder …“ → Ordner
   `definition` des Modells → Kennzeichen „12 tables, 92 measures“ → Free grid → 1 page → Filters Left → Create.
2. **Seite Revenue:** Stift am Reiter → „Revenue“. Die zwei unteren Kacheln entfernen. Linke Kachel → Templates →
   „Selected tile only“ → **C04** → „Set up“: Category `Short name`, AC `Revenue AC`, Reference `Revenue PL`, Titel.
   Rechte Kachel → Templates → **C03** → „Set up“: `Month Short`, `Revenue AC`, Reference `Revenue PY` und
   `Revenue FC`, Titel.
3. **Seite Group P&L:** „+ Page“ → umbenennen → drei Kacheln entfernen → Templates → Filter „P&L Statement“ →
   **T03A** → „Set up“: Rows `L1 EN` bis `L4 EN` (Suche „ EN“), „+ AC“, Reference `PY` und `PL`, „+ FC“, „+ RowType“.
4. **Slicer und Rahmen:** `Jahr` und `Region` aus dem Modell in den Bereich FILTERS ziehen. Reiter „Zones“: Vorgabe
   2026 beim Jahr, Art „List“ bei Region. Die zwei Demo-Chips unter „Saved filters“ löschen. Projektname oben links
   und Titel im Kopfband gleich: **„Data Bash demo“** (daraus wird der Modulname `data-bash-demo`, den `App.tsx` erwartet).
5. **Export:** „Export for Claude Code“ → Reiter „mockup-spec.json“ → „Download file“.

Stolperstellen, alle in der Probe gesehen:

- Mit eigenem Modell binden die Templates nach Namen und treffen daneben (`AC`, `PL` statt `Revenue AC`,
  `Revenue PL`). Jede Rolle von Hand setzen. „Suggest fields“ bei der GuV nicht drücken, zwei Rollen wären falsch.
- Im Dialog „Set up visual“ nicht mit Tab vom Titel zum Untertitel springen, die Eingabe geht verloren. Ins Feld klicken.
- `Revenue FC` geht bei C03 nur als zweiter Bezug hinein und erzeugt die einzige Warnung im Export und im Import. Die
  Zuordnung stimmt trotzdem. Wer die Warnung nicht zeigen will, lässt `Revenue FC` weg.
- Bleiben die zwei Demo-Chips stehen, meldet der Import vier Hinweise mehr.
- Der Export-Dialog spricht auch beim Ziel Fabric App vom PBIP-Weg. Nur den Reiter „mockup-spec.json“ zeigen.

Kürzen, wenn die Zeit läuft: Titel und Untertitel weglassen (die Templates bringen englische Titel mit), `Revenue FC`
weglassen.

**Rückfall:** `.\demo.ps1 -Step spec -Rehearsed` nimmt den geprobten Export `spec\mockup-spec.json`. Bilder:
`shots\1a` bis `1f`, Folie F1.

### Schritt 2 · Spec (12:00 bis 15:00)

```powershell
.\demo.ps1 -Step spec
```

Das führt aus (im dwg-Ordner):

```powershell
node dwg.mjs mockup import --in "$env:USERPROFILE\Downloads\mockup-spec.json" --out $Spec --model $Model   # 2,4 bis 3,2 s
node "…\demo\tools\finish.mjs" $Spec                                                                        # 0,2 s
node dwg.mjs lint --spec $Spec                                                                              # 0,5 s
node dwg.mjs check --spec $Spec --model $Model                                                              # 0,5 bis 0,8 s
```

Erwartet: `2 Seiten, 3 Kacheln, 2 Slicer`, zwei Hinweise (Slicer-Etiketten sind Spaltennamen; Revenue FC als zweiter
Bezug), `finish.mjs` meldet vier Schritte und „already done by dwg mockup import: language, variance colours“, lint
`0 Fehler, 0 Warnungen, 0 Hinweise`, check `0 Fehler, 2 Warnungen`. Die zwei Warnungen sind gewollt und ein guter Moment: `TIME_FILTER` sagt, dass
`Period Status = Actual` fest in jeder Abfrage steht und in der App als Chip erscheint.

**Die Ausgaben der dwg cli sind deutsch.** Für den englischen Stream einmal ansagen und die Zahlen vorlesen.

`finish.mjs` ist der ehrliche Teil: die Dinge, die der Import nicht weiß. Datei kurz zeigen
(`code …\demo\tools\finish.mjs`), sie ist kommentiert. Das Skript arbeitet mit beiden dwg-Ständen und sagt an, was
der Import schon erledigt hat. Geprüft am 1.12.2026: Mit dwg `bb8d188` und mit dem Demo-Stand `e8ef4ba` (seit
[dwg-cli#10](https://github.com/Losveratos/dwg-cli/pull/10) setzt der Import Sprache und Farben selbst) kommt nach
`finish.mjs` exakt dieselbe Spec heraus wie die geprobte `spec\app-spec.json`.

| Nr | Was | Warum | Ohne es | Mit dem Demo-Stand (`e8ef4ba`) |
| --- | --- | --- | --- | --- |
| 1 | `"lang": "en"` | Der Import las `meta.lang` des Mockups nicht | App deutsch, Zahlen de-DE | macht der Import selbst |
| 2 | Slicer-Etikett „Jahr“ → „Year“ | Der Filterbereich hat kein Feld für das Etikett | deutsches Wort im Filter-Panel | bleibt; entfällt nur, wenn in der MockupKitchen am Feld ein Alias steht (Feld-Steckbrief, „Called by the business“). Der Import nennt die Slicer ohne Alias in einem Hinweis |
| 3 | Seitenfilter Period Status = Actual, Statement = Income statement | Feste Seitenfilter kennt die MockupKitchen nicht | Plan über zwölf Monate gegen Ist über zehn; Bilanz und Cashflow in der GuV | bleibt |
| 4 | Acht Konto-Rollen der GuV, `sortBy` entfernt | Die MockupKitchen bindet Zeilen und Szenarien, nicht die Logikspalten | Kachel bricht ab bzw. rechnet ohne Vorzeichen-Trio | bleibt |
| 5 | Abweichungsfarben aus `objects.colors` entfernt | Der Import reichte die Farben als Text durch, das Visual erwartet eine andere Form | alle Abweichungen schwarz | macht der Import selbst |
| 6 | Einheiten, Titelzeilen, GuV auf Ebene 1 | Lesbarkeit im Stream | GuV mit rund 55 Zeilen in winziger Schrift | bleibt |

Wer Schritt 2 auch noch loswerden will: in der MockupKitchen am Feld `Jahr` den Alias „Year“ eintragen. Das ist in der
Oberfläche nicht geprobt.

**Rückfall:** `Copy-Item spec\app-spec.json $Spec -Force` (die geprobte, fertige Spec). Bild `shots\2a`, Folie F2.

### Schritt 3 · App-Seiten (15:00 bis 20:00)

Erst nachsehen, dass Terminal 2 fertig ist („Scaffold ready“). Dann:

```powershell
.\demo.ps1 -Step pages -Live
.\demo.ps1 -Step preview -Open
```

`pages` führt aus:

```powershell
npx rayfin connector add --type fabric-semanticmodel --name budapest --workspace-id $env:DATABASH_WS_ID --item-id $env:DATABASH_MODEL_ID --yes   # nicht gemessen
node dwg.mjs app page --app $App --spec $Spec --connector budapest --model $Model                                                                # 0,5 bis 1,5 s
Copy-Item tools\App.tsx "$App\packages\frontend\src\App.tsx" -Force
```

Zeigen: die Liste der geschriebenen Dateien, dann eine `.dax`-Datei
(`code "$App\packages\frontend\src\dwg\pages\revenue.dax"`): So sieht die Abfrage aus, die die App an das
Semantikmodell schickt. Und `App.tsx`: drei Zeilen, die zählen.

`preview` rendert dieselben Seiten lokal mit Mini-DAX auf dem synthetischen Datensatz (kein Fabric), schreibt je Seite
ein Bild nach `…\databash-live\preview\` und öffnet mit `-Open` die App unter `http://127.0.0.1:8765/index.html`. Dort
zeigen: Region wählen, auf einen Balken klicken (Querfilter), Hell und Dunkel. Ende mit Enter im Terminal.
Gemessen: 30 bis 45 s bis zum Bild.

- `rayfin connector add` ist **nicht gemessen** und in dieser Form nicht geprobt (braucht die Fabric-Anmeldung). Am
  17.11. wurde der Konnektor von Hand in `rayfin.yml` eingetragen. Bei der Generalprobe zuerst diesen Befehl prüfen.
- Ohne `-Live` überspringt `pages` den Konnektor und sagt es.
- **Rückfall:** Bilder `shots\3a` bis `3d`, Folie F3. Die Vorschau selbst braucht kein Netz.

### Schritt 4 · Deploy (20:00 bis 26:00)

```powershell
.\demo.ps1 -Step deploy -Live
```

Das führt aus (im App-Ordner):

```powershell
npx rayfin up --workspace-id $env:DATABASH_WS_ID --item-name "Data Bash 2026 demo" --yes --json   # 1:01 min, legt das App-Item an
npx rayfin up connector apply --name budapest                                                     # 0:21 min, „0 applied, 1 skipped“ ist normal
npx rayfin up --workspace-id $env:DATABASH_WS_ID --item-name "Data Bash 2026 demo" --yes --json   # 0:46 min
```

Während es läuft (rund zwei bis vier Minuten): zurück ins Deck, Folie „Fabric App (Rayfin)“ oder die Kette, und
erzählen, was gerade passiert. Der zweite Lauf ist nötig, sonst kennt die App online ihren Konnektor nicht.

- Die Zeiten stammen vom 17.11.2026 (bestehendes Projekt, drei Seiten). Für ein ganz frisches Projekt sind sie
  **nicht gemessen**; der erste lokale Build im frischen Projekt brauchte 1:38 min, der zweite 1:16 min. Mit sechs
  Minuten ist der Schritt großzügig geplant.
- `.\demo.ps1 -Step build` baut vorab lokal (`npm run build:fabric`). Auf der Bühne nur, wenn Zeit ist.
- Ohne `-Live` deployt das Skript nichts und zeigt nur die drei Befehle.
- **Rückfall:** Scheitert der Deploy (Kapazität, Anmeldung, Netz): die App aus der Generalprobe öffnen, sie liegt im
  selben Workspace im Ordner „Probe“ und ist aus derselben Spec entstanden. Dazu Folie F4 mit den Befehlen und
  Zeiten und die lokale Vorschau aus Schritt 3, die noch offen ist. Wenn es eine Aufzeichnung der Generalprobe gibt: diese zeigen.

### Schritt 5 · In Fabric, dann fabscan (26:00 bis 30:00)

Die URL steht in der Ausgabe von `rayfin up`. App im Browser öffnen, anmelden (Fabric-SSO), dann: Seitenmenü,
Region filtern, Querfilter auf einen Balken, Dunkelmodus, GuV aufklappen.

```powershell
.\demo.ps1 -Step scan
```

Erwartet (lokal gemessen am 1.12., 36 bis 42 s): keine Berechnung in der App, kein Lineage-Bruch, keine Abweichung zum
Modell, sechs Hinweise (Modell ohne RLS, UI-Zustand im Browser-Speicher, ein Abruf mit berechneter Adresse; DAX zur
Laufzeit, TREATAS, feste Filter sichtbar). Der Bericht ist deutsch: `fabscan-bericht\bericht.html`.

- Wie lange die Anmeldung und der erste Abruf in der deployten App dauern, ist nicht gemessen. Bei der Generalprobe
  notieren und die Zeit mit Erzählen überbrücken.
- **Rückfall:** Folie F5.

## Risiken und Rückfall auf einen Blick

| Risiko | Wie wahrscheinlich | Was dann |
| --- | --- | --- |
| **Die Live-MockupKitchen exportiert ein neueres Format als dwg `main` liest** | **sicher, Stand 1.12. abends** | Die Live-Seite ist seit 1.12. Version 0.14.0 und schreibt Spec-Version 4. dwg `main` (e8ef4ba, der Demo-Worktree) bricht beim Import ab: „Spec-Version 4 wird … nicht unterstützt (bekannt: 1-3)“. Der Durchlauf vom 1.12. nahm dafür einen lokalen, nicht gepushten dwg-Stand (930e585). **Vor Freitag klären:** dwg `main` nachziehen und den Demo-Worktree darauf setzen. Bis dahin funktioniert Schritt 2 nur mit dem geprobten Export (`-Rehearsed`, MockupKitchen 0.12.1) |
| Gerüst oder npm scheitert live (Netz, Registry) | mittel | Rückfall-App, `$env:DATABASH_WORK` umsetzen |
| Gerüst wird nicht rechtzeitig fertig (Rechner unter Last) | mittel, am 1.12. gesehen | Gerüst schon bei Baustein 6 starten; sonst Rückfall-App |
| MockupKitchen dauert länger als zehn Minuten | mittel | Titel weglassen; ab 12:00 abbrechen und `-Rehearsed` nehmen |
| Ordnerdialog oder Download verhält sich anders als geprobt | niedrig, aber ungeprüft | TMDL-Dateien statt Ordner wählen; Export per „Copy“ in eine Datei |
| `rayfin connector add` verhält sich anders | ungeprüft | Konnektor-Block am Vorabend einmal erzeugen und als Datei bereitlegen |
| Rayfin-Anmeldung abgelaufen | mittel | `npx rayfin login`, kostet eine Minute |
| Kapazität gedrosselt, Fabric Apps in der Region gestört | niedrig | Folie F4, lokale Vorschau |
| Deployte App lädt keine Daten | niedrig bis mittel, ungeprüft | Konnektor: zweites `rayfin up` gelaufen? Sonst Folie F3 |
| `sortBy` auf `L1 Sort` gegen das echte Modell | ungeprüft | Der Feinschliff entfernt `sortBy`; die Reihenfolge kommt aus `sortOrder` |

Empfehlung: vor Samstag eine Generalprobe **mit** Deploy in den Workspace „DEMO DATA BASH 2026“ (die Items der Probe
kommen danach in den Ordner „Probe“) und dabei den Bildschirm
aufzeichnen. Das ist zugleich die Rückfall-Aufzeichnung und schließt die ungeprüften Punkte. Vorbereitet ist sie:
`GENERALPROBE.md` (Ablaufzettel) und `generalprobe.ps1` (Vorprüfung, Workspace, Lauf mit Zeitmessung, Aufräumen).

## Was gemessen ist und was nicht

| Punkt | Stand | Wert |
| --- | --- | --- |
| `create-rayfin` | gemessen 1.12., ein Lauf | 3:56 min |
| `npx -y npm@11 install` | gemessen 1.12., zwei Läufe | 4:25 min bei ruhigem Rechner, 18 min unter Last |
| Analytics-Paket | gemessen 1.12. | 0:26 min |
| MockupKitchen, Klickweg | mit Browser-Skript gezählt, lokale Kopie von 0.12.1 | 85 Klicks, 22 Eingaben, Maschine 64 s |
| MockupKitchen, Dauer mit Mensch | **nicht gemessen**, geschätzt | 6 bis 7 min ohne Reden |
| `dwg mockup import`, `finish`, `lint`, `check` | gemessen 1.12., je drei Läufe | 2,4 bis 3,2 s · 0,2 s · 0,5 s · 0,5 bis 0,8 s |
| `dwg app page` | gemessen 1.12. | 0,5 bis 1,5 s |
| Lokale Vorschau | gemessen 1.12. | 30 bis 45 s, 23 von 23 Prüfungen der Probe grün |
| Frisches Gerüst plus erzeugte Seiten: Typprüfung, Build | gemessen 1.12. | Typprüfung 0:32 bis 0:54 min, Build 1:38 min, danach 1:16 min, Bündel parsbar |
| fabscan über die frische App | gemessen 1.12. | 36 bis 42 s, sechs Hinweise, nichts Kritisches |
| `rayfin connector add` | **nicht gemessen** | braucht Fabric |
| `rayfin up`, `connector apply`, `rayfin up` | gemessen 17.11. mit anderer App, **nicht für diese Demo** | 1:01 · 0:21 · 0:46 min |
| Deployte App: Anmeldung, Daten, Querfilter | **nicht geprüft** | macht ein Mensch |
| Echter Browser mit Ordnerdialog und Download | **nicht geprüft** | die Probe lief mit Playwright |

## Varianten

- **Stationen statt Block:** Die acht Baustein-Folien im Deck tragen je ein Kennzeichen „DEMO 0“ bis „DEMO 5“. Statt
  erst alle Bausteine zu zeigen und dann 30 Minuten Demo zu machen, lassen sich die Folien als Stationen der Demo
  nutzen: Folie, Schritt, nächste Folie. Das spart rund acht Minuten, falls der Slot doch kürzer wird.
- **Aufzeichnung statt live:** dieselben Schritte, nur das Gerüst vorab. Schnittstellen sind die Zeitmarken oben.
- **Derselbe Bericht in Power BI** (nicht Teil der 30 Minuten): `dwg pbip new`, `register`, `pages`, `validate` aus
  derselben Spec. Ablauf im Archiv `archiv-2026-11-27\DEMO.md`, Schritt 5 und 6.

## Wo was liegt

| Was | Pfad |
| --- | --- |
| Bühnenskript | `demo\demo.ps1` (UTF-8 mit BOM, PowerShell 5.1, ein Block je Schritt) |
| Generalprobe mit Deploy | `demo\GENERALPROBE.md`, `demo\generalprobe.ps1`; IDs lokal in `demo\local.env.ps1` (nicht im Git) |
| Rückfall-Gerüst | `%USERPROFILE%\Desktop\fabric-apps\databash-rueckfall\databash-demo` (lokal, frisches Projekt mit Paketen) |
| Feinschliff nach dem Import | `demo\tools\finish.mjs` |
| Lokale Vorschau | `demo\tools\preview.mjs` |
| `App.tsx` für das frische Projekt | `demo\tools\App.tsx` |
| Geprobter Export und geprobte Spec | `demo\spec\mockup-spec.json`, `demo\spec\app-spec.json` |
| Rückfallbilder | `demo\shots\` (1a bis 1f MockupKitchen, 2a Export, 3a bis 3d App-Seiten hell und dunkel) |
| Befunde der Probe im Einzelnen | `demo\PROBE.md` |
| Arbeitsordner beim Lauf | `%USERPROFILE%\Desktop\fabric-apps\databash-live\` (Projekt `databash-demo`, `app-spec.json`, `preview\`) |
| Stand des deutschen Vortrags (lokaler Live-Build, 27.11.) | `demo\archiv-2026-11-27\` |
