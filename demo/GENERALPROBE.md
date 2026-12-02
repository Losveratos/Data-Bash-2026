# Generalprobe mit Deploy · Freitag, 4.12.2026

**Wozu:** Die lokale Probe vom 1.12. hat alles bis zum Build geprüft. Offen sind genau die Schritte, die Fabric
brauchen: `rayfin connector add`, `rayfin up` für ein frisches Projekt, die deployte App mit Anmeldung, Daten und
Querfilter. Die Generalprobe schließt das, misst die Zeiten und liefert nebenbei die Aufzeichnung für den Rückfall.

**Wohin:** in den Workspace **„DEMO DATA BASH 2026“**. Das ist zugleich der Workspace für den Vortrag (Michaels
Vorgabe vom 1.12.2026). Alles, was die Probe anlegt, kommt danach in den Ordner **„Probe“**. So bleibt die oberste
Ebene für Samstag leer, und die geprobte App lässt sich im selben Workspace zeigen, ohne zu suchen.

**Wer:** Deploy macht ein Mensch mit Fabric-Anmeldung. Das Skript fragt vor jedem Schritt, der Fabric ändert, nach.
Dauer: rund 25 Minuten bei ruhigem Rechner, davon 9 Minuten Warten auf das Gerüst.

## Was schon vorbereitet ist (Stand 1.12.2026)

| Was | Stand |
| --- | --- |
| Workspace | „DEMO DATA BASH 2026“ ist angelegt, auf der Trial-Kapazität (FTL64) in North Europe, leer |
| Ordner | „Probe“ im Workspace ist angelegt |
| Skript | `demo\generalprobe.ps1` mit fünf Phasen: `preflight` (liest nur), `workspace` (legt nur an, was fehlt), `run`, `tidy`, `cleanup` (zeigt nur Hinweise) |
| Fabric CLI | `fab` ist angemeldet |
| Rayfin | angemeldet (`npx rayfin login status` zeigt „Signed in“ und die Ablaufzeit); vor Phase `run` neu prüfen |
| Modell | „Budapest BI Forum“ liegt seit 1.12.2026 auch im Workspace „DEMO DATA BASH 2026“, mit Daten. Per DAX gegen das Original geprüft: Zeilenzahlen aller acht Tabellen, Kennzahlen 2026, Umsatz je Gesellschaft und je Monat, GuV je Ebene 1 sind gleich. Das Original im Workspace „Budapest BI Forum“ ist unverändert |
| IDs | `demo\local.env.ps1` (nicht im Git) mit Workspace-ID, Modell-ID, Item-Namen und Arbeitsordner |
| Rückfall-Gerüst | `%USERPROFILE%\Desktop\fabric-apps\databash-rueckfall\databash-demo`, angelegt am 1.12. mit `demo.ps1 -Step scaffold` (der erste Lauf dieses Schritts unter PowerShell, er lief durch). Frisches Rayfin-Projekt mit Paketen und Analytics-Paket, ohne Konnektor und ohne Seiten. Bleibt bis nach dem Vortrag stehen |
| Geprobte Dateien | `demo\spec\mockup-spec.json` (Export) und `demo\spec\app-spec.json` (fertige Spec) |
| Offen vor Freitag | Die Live-MockupKitchen (0.14.0) exportiert Spec-Version 4, dwg `main` liest nur bis 3: mit einem frischen Export scheitert der Import. Ohne `-FreshExport` nimmt die Probe den geprobten Export und läuft. Das Rückfall-Gerüst hat nur das Paket `analytics`; vor `rayfin connector add` dort einmal `node scripts\scaffold.mjs connectors` ausführen (ein frisches Gerüst aus `demo.ps1` bekommt beide Pakete) |
| Noch nicht da | fabscan (`pip install`, siehe `DEMO.md`); ohne fabscan überspringt der letzte Schritt und sagt es |

## Namen

| Was | Probe | Samstag |
| --- | --- | --- |
| Workspace | DEMO DATA BASH 2026 | DEMO DATA BASH 2026 |
| App-Item | „Data Bash 2026 Probe“, danach im Ordner „Probe“ | „Data Bash 2026 demo“, oberste Ebene |
| Lokaler Arbeitsordner | `…\fabric-apps\databash-probe` | `…\fabric-apps\databash-live` |

Die Namen unterscheiden sich, damit die Probe die App vom Samstag nicht überschreibt. Rayfin legt zum Konnektor ein
weiteres Item an, das nach der App heißt (im Workspace „Budapest BI Forum“ war das
`Budapest_BI_Forum_demo_connector`); Phase `tidy` verschiebt es mit.

## Ablauf

Zwei Terminals in `…\Data Bash 2026\demo`. Rechner ruhig (andere Sitzungen und npm-Läufe beenden).
Bildschirmaufzeichnung starten, bevor Phase `run` beginnt.

**1 · Modell im Demo-Workspace: erledigt am 1.12.2026.** Nichts zu tun, nur einmal im Workspace ansehen. Wie es
dorthin kam, steht unten im Abschnitt „Das Modell im Demo-Workspace“.

**2 · Vorprüfung:**

```powershell
.\generalprobe.ps1 -Phase preflight
```

Liest nur. Erwartet: lokale Punkte ok (fabscan darf noch fehlen), `fab` angemeldet, Workspace und Ordner vorhanden,
und **„model 'Budapest BI Forum' found in 'DEMO DATA BASH 2026'“**. Die Vorprüfung sucht das Modell zuerst im
Demo-Workspace und schreibt dessen ID nach `local.env.ps1`.

**3 · Lauf:**

```powershell
npx rayfin login            # in einem Rayfin-Projekt, zum Beispiel im Rückfall-Gerüst
.\generalprobe.ps1 -Phase run
```

**Ändert Fabric:** fragt nach „yes“, dann laufen nacheinander Gerüst (rund 9 Minuten), Spec, Seiten mit
`rayfin connector add`, lokale Vorschau, Deploy (`rayfin up`, Konnektor, `rayfin up`), fabscan. Jeder Schritt wird
gemessen; die Zeiten stehen danach in `demo\out\generalprobe-<Datum>.md`. Meldet der Schritt `pages` oder `deploy`
einen Fehler, hält das Skript an.

- Ohne Schalter nimmt die Probe den geprobten Export aus `demo\spec`. Mit `-FreshExport` nimmt sie
  `Downloads\mockup-spec.json`: dann vorher die zwei Seiten in der MockupKitchen bauen und die Zeit mit der Stoppuhr
  nehmen (das ist die eine Zahl, die noch geschätzt ist).
- Zweiter Lauf ohne neues Gerüst: `-SkipScaffold`.
- `-DryRun` testet nur das Skript selbst und schickt nichts nach Fabric: Es läuft bis zum Schritt `pages` und hält
  dort an, weil ohne Fabric kein Konnektor entsteht. So geprüft am 1.12.2026.

**4 · App von Hand prüfen**, mit Blick auf die Uhr: die URL aus der Ausgabe von `rayfin up` öffnen, anmelden, Region wählen, auf
einen Balken klicken, Dunkelmodus, GuV aufklappen.

**5 · Aufräumen in den Ordner:**

```powershell
.\generalprobe.ps1 -Phase tidy
```

**Ändert Fabric:** zeigt die Items der Probe, fragt nach „yes“ und verschiebt sie in den Ordner „Probe“. `rayfin up`
kennt keine Ordner-Option, darum dieser Schritt hinterher. **Nicht geprobt:** ob eine Fabric App nach dem Verschieben
unverändert läuft. Deshalb die App danach noch einmal öffnen. Läuft sie nicht mehr, das Item im Portal zurück auf die
oberste Ebene ziehen und es mir sagen.

```powershell
.\generalprobe.ps1 -Phase cleanup
```

Führt nichts aus. Der Workspace bleibt, er ist der Workspace des Vortrags. Die Phase zeigt nur, wie sich die Items
der Probe wieder entfernen lassen, falls sie am Samstag nicht im Ordner stehen sollen.

## Das Modell im Demo-Workspace

Kopiert am 1.12.2026 mit `fab cp` aus dem Workspace „Budapest BI Forum“. Eine solche Kopie überträgt nur die
Definition, nicht die Daten (`fab` sagt es selbst: „copied without … its data“; die Kopie lieferte leere Werte). Eine
Aktualisierung im Dienst ging nicht: Das Modell liest lokale CSV-Dateien, für das Konto ist kein Gateway sichtbar, und
der Ordner aus der Definition existiert lokal nicht mehr.

Darum sind die acht CSV-Dateien jetzt **in den Abfragen der Kopie eingebettet** (wie „Daten eingeben“ in Power BI
Desktop: Base64 plus Deflate). `tools\embed-model-data.py` ersetzt je Tabelle nur die Stelle
`File.Contents(DemoPfad & "<datei>.csv")` durch die Bytes derselben Datei aus `PnL Demo\demoData\demokit`; alle weiteren
Schritte der Abfragen, alle Spalten, Beziehungen und die 92 Measures sind unverändert. Danach `te validate` ohne
Fehler, `fab import` in die Kopie, Aktualisierung über die API in 13 s, ohne Gateway und ohne Anmeldedaten.

Folgen:

- Die Kopie lässt sich jederzeit im Dienst aktualisieren, die Daten ändern sich dabei nicht (sie stehen in der Definition).
- Die Definition der Kopie ist 2,2 MB groß; in Power BI Desktop oder Git wäre das unhandlich. Für die Demo spielt es
  keine Rolle: dwg liest weiter das lokale TMDL (`PnL ChartkitchenDemoKit.SemanticModel`) für Felder und Formate, die
  App fragt die Kopie im Dienst ab.
- Wer lieber das Original mit Dateiquellen im Demo-Workspace hat: `PnL Demo\Budapest BI Forum.pbip` in Power BI
  Desktop öffnen und dorthin veröffentlichen, das überschreibt die Kopie. Danach die Vorprüfung noch einmal laufen
  lassen, sie trägt die Modell-ID neu ein.
- Der Bericht „Budapest BI Forum“ ist nicht mitkopiert, nur das Modell.

## Was dabei zu notieren ist

| Punkt | Erwartung bisher | Gemessen in der Generalprobe |
| --- | --- | --- |
| MockupKitchen, zwei Seiten bis Export (nur mit `-FreshExport`) | 6 bis 7 min, geschätzt | |
| `rayfin connector add`: läuft es so, was schreibt es | nicht geprüft | |
| Erstes `rayfin up` im frischen Projekt | 1:01 min (17.11., anderes Projekt) | |
| `rayfin up connector apply` | 0:21 min, „0 applied, 1 skipped“ | |
| Zweites `rayfin up` | 0:46 min | |
| Anmeldung in der deployten App bis erste Seite mit Daten | nicht gemessen | |
| Seite Revenue: Zahlen wie lokal (Σ 2,818M, ΔPY +12.8%) | lokal mit Mini-DAX gesehen | |
| Seite Group P&L: Net revenue AC 2 817.6, Reihenfolge der Zeilen stimmt | lokal gesehen; `sortBy` ist entfernt | |
| Querfilter (Klick auf einen Balken), Slicer Region, Dunkelmodus | nicht geprüft | |
| Englisch überall, Zahlen en-US | lokal gesehen | |
| fabscan über das deployte Projekt | 36 bis 42 s, sechs Hinweise | |
| App läuft nach `tidy` (im Ordner „Probe“) weiter | nicht geprüft | |
| Welche Items die Probe angelegt hat (Namen, Typen) | App plus Konnektor-Item, vermutet | |
| Modell im Demo-Workspace liefert der App Daten | per DAX geprüft (Werte wie im Original), mit der App nicht | |

## Wenn etwas scheitert

| Wo | Was tun |
| --- | --- |
| `rayfin connector add` kennt eine Option nicht oder fragt nach | Ausgabe von `npx rayfin connector add --help` ansehen; den Befehl in `demo.ps1` (Schritt `pages`) anpassen. Das ist der wichtigste Fund, den die Probe bringen kann |
| `rayfin up`: 401 oder 403 | `npx rayfin login`, dann `.\generalprobe.ps1 -Phase run -SkipScaffold -Yes` |
| `rayfin up`: „capacity“, 429, 500 | Kapazität gedrosselt oder Fabric Apps in der Region gestört; später noch einmal. Nicht auf die F2 ausweichen, sie drosselt schneller |
| App online: „Connector 'budapest' is not declared“ | das zweite `rayfin up` ist nicht gelaufen; `.\demo.ps1 -Step deploy -Live` |
| App online zeigt „Daten fehlen“ in der GuV | Meldung notieren; lokal läuft dieselbe Spec. Verdacht zuerst: Berechtigung aufs Modell (Build), dann Spaltennamen |
| App lädt, aber deutsch | `"lang": "en"` fehlt in der Spec: `finish.mjs` ist nicht gelaufen |
| `tidy` findet nichts | Die Items heißen anders als erwartet: im Portal nachsehen und von Hand in den Ordner ziehen; Namen notieren |

## Danach

1. Zeiten und Auffälligkeiten aus `demo\out\generalprobe-<Datum>.md` und der Tabelle oben in `DEMO.md` nachtragen
   (Abschnitt „Was gemessen ist und was nicht“) und auf Folie F4 und der Folie „What is still missing“ die
   Deploy-Zeiten ersetzen.
2. Aufzeichnung schneiden oder ganz lassen: Sie ist der Rückfall für die Schritte 4 und 5.
3. Für Samstag in beiden Terminals `. .\local.env.ps1` laden und danach den Item-Namen und den Arbeitsordner auf
   die Werte für den Vortrag setzen: `$env:DATABASH_ITEM = 'Data Bash 2026 demo'` und `$env:DATABASH_WORK` löschen
   (`Remove-Item Env:DATABASH_WORK`), dann gilt wieder `…\fabric-apps\databash-live`.
