# Generalprobe mit Deploy · vor dem 5.12.2026

**Wozu:** Die lokale Probe vom 1.12. hat alles bis zum Build geprüft. Offen sind genau die Schritte, die Fabric
brauchen: `rayfin connector add`, `rayfin up` für ein frisches Projekt, die deployte App mit Anmeldung, Daten und
Querfilter. Die Generalprobe schließt das in einem Wegwerf-Workspace, misst die Zeiten und liefert nebenbei die
Aufzeichnung für den Rückfall.

**Wer:** Deploy und Workspace macht ein Mensch mit Fabric-Anmeldung. Das Skript fragt vor beiden Schritten nach.
Dauer: rund 25 Minuten, davon 9 Minuten Warten auf das Gerüst.

## Was schon vorbereitet ist (Stand 1.12.2026)

| Was | Stand |
| --- | --- |
| Skript | `demo\generalprobe.ps1` mit vier Phasen: `preflight` (liest nur), `workspace`, `run`, `cleanup` (zeigt nur Befehle) |
| Fabric CLI | `fab` ist angemeldet. Vier Workspaces sichtbar, darunter „Budapest BI Forum“ mit dem Modell |
| Kapazitäten | drei in North Europe: eine F2, die Trial-Kapazität (FTL64), Premium Per User. **Vorschlag: die Trial-Kapazität**; die F2 drosselt schnell |
| IDs | `demo\local.env.ps1` (nicht im Git) mit Modell-ID, Item-Namen und Arbeitsordner; die Workspace-ID kommt dazu, sobald der Workspace existiert |
| Rückfall-Gerüst | `%USERPROFILE%\Desktop\fabric-apps\databash-rueckfall\databash-demo`, angelegt am 1.12. mit `demo.ps1 -Step scaffold` (der erste Lauf dieses Schritts unter PowerShell, er lief durch). Frisches Rayfin-Projekt mit Paketen und Analytics-Paket, ohne Konnektor und ohne Seiten. Bleibt bis nach dem Vortrag stehen. Der Lauf brauchte 32 Minuten, weil der Rechner unter Last stand (siehe `DEMO.md`, „Rechner ruhig“) |
| Geprobte Dateien | `demo\spec\mockup-spec.json` (Export) und `demo\spec\app-spec.json` (fertige Spec) |
| Rayfin | angemeldet (`npx rayfin login status` zeigt „Signed in“ und die Ablaufzeit); vor Phase `run` neu prüfen |
| Modell-Workspace | „Budapest BI Forum“ liegt auf der Trial-Kapazität, das Modell ist da |
| Noch nicht da | fabscan (`pip install`, siehe `DEMO.md`); ohne fabscan überspringt der letzte Schritt und sagt es |

## Ablauf

Zwei Terminals in `…\Data Bash 2026\demo`. Bildschirmaufzeichnung starten, bevor Phase `run` beginnt.

```powershell
.\generalprobe.ps1 -Phase preflight
```

Liest nur. Erwartet: lokale Punkte ok (fabscan und die Workspace-ID dürfen noch fehlen), `fab` angemeldet, Modell
gefunden, Liste der Kapazitäten.

```powershell
.\generalprobe.ps1 -Phase workspace
```

**Ändert Fabric:** legt den Workspace „Data Bash Probe“ an. Fragt nach dem Namen der Kapazität (wie in der Liste, ohne
`.Capacity`) und dann nach „yes“. Danach läuft die Vorprüfung noch einmal und trägt die Workspace-ID ein.
Wer lieber einen vorhandenen Workspace nimmt: `-TargetWorkspace "<Name>"` bei allen Phasen angeben, dann entfällt
dieser Schritt.

```powershell
npx rayfin login            # in einem Rayfin-Projekt, zum Beispiel im Rückfall-Gerüst
.\generalprobe.ps1 -Phase run
```

**Ändert Fabric:** fragt nach „yes“, dann laufen nacheinander Gerüst (rund 9 Minuten), Spec, Seiten mit
`rayfin connector add`, lokale Vorschau, Deploy (`rayfin up`, Konnektor, `rayfin up`), fabscan. Jeder Schritt wird
gemessen; die Zeiten stehen danach in `demo\out\generalprobe-<Datum>.md`. Bleibt der Schritt `pages` oder `deploy`
hängen oder meldet einen Fehler, hält das Skript an.

- Ohne Schalter nimmt die Probe den geprobten Export aus `demo\spec`. Mit `-FreshExport` nimmt sie
  `Downloads\mockup-spec.json`: dann vorher die zwei Seiten in der MockupKitchen bauen und die Zeit mit der Stoppuhr
  nehmen (das ist die eine Zahl, die noch geschätzt ist).
- Zweiter Lauf ohne neues Gerüst: `-SkipScaffold`.
- `-DryRun` testet nur das Skript selbst und schickt nichts nach Fabric: Es läuft bis zum Schritt `pages` und hält
  dort an, weil ohne Fabric kein Konnektor entsteht. So geprüft am 1.12.2026.

Danach von Hand, mit Blick auf die Uhr: die URL aus der Ausgabe von `rayfin up` öffnen, anmelden, Region wählen, auf
einen Balken klicken, Dunkelmodus, GuV aufklappen.

```powershell
.\generalprobe.ps1 -Phase cleanup
```

Führt nichts aus, zeigt nur die Befehle zum Aufräumen. Den Wegwerf-Workspace erst löschen, wenn die Aufzeichnung
gesichert ist; wer mag, lässt ihn bis nach dem Vortrag als lebende Rückfall-App stehen.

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

## Wenn etwas scheitert

| Wo | Was tun |
| --- | --- |
| `rayfin connector add` kennt eine Option nicht oder fragt nach | Ausgabe von `npx rayfin connector add --help` ansehen; den Befehl in `demo.ps1` (Schritt `pages`) anpassen. Das ist der wichtigste Fund, den die Probe bringen kann |
| `rayfin up`: 401 oder 403 | `npx rayfin login`, dann `.\generalprobe.ps1 -Phase run -SkipScaffold -Yes` |
| `rayfin up`: „capacity“, 429, 500 | Kapazität gedrosselt oder Fabric Apps in der Region gestört; andere Kapazität zuweisen (`fab assign`) und noch einmal |
| App online: „Connector 'budapest' is not declared“ | das zweite `rayfin up` ist nicht gelaufen; `.\demo.ps1 -Step deploy -Live` |
| App online zeigt „Daten fehlen“ in der GuV | Meldung notieren; lokal läuft dieselbe Spec. Verdacht zuerst: Berechtigung aufs Modell (Build), dann Spaltennamen |
| App lädt, aber deutsch | `"lang": "en"` fehlt in der Spec: `finish.mjs` ist nicht gelaufen |

## Danach

1. Zeiten und Auffälligkeiten aus `demo\out\generalprobe-<Datum>.md` und der Tabelle oben in `DEMO.md` nachtragen
   (Abschnitt „Was gemessen ist und was nicht“) und auf Folie F4 und der Folie „What is still missing“ die
   Deploy-Zeiten ersetzen.
2. Aufzeichnung schneiden oder ganz lassen: Sie ist der Rückfall für die Schritte 4 und 5.
3. Entscheiden, in welchen Workspace die Demo am Samstag deployt (`$env:DATABASH_WS_ID`), und ob der Probe-Workspace
   bis dahin stehen bleibt.
