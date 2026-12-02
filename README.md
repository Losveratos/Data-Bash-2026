# Data Bash 2026 · A Playbook for Generating IBCS-Inspired Reproducible Fabric Apps

Slides and material for the talk by Michael Tenner (Daten-WG by platformimpulse) at Data Bash 2026 (5 December 2026, online).
Folien und Material zum Vortrag, deutsche Fassung vom 27.11.2026.

- **Slides / Folien:** open `index.html` in a browser. English first; German with `index.html?lang=de` or key `l`.
  Light and dark Kitchen style: key `t` or `?theme=dark`. Keys: → / space next, ← back, `o` overview (language and
  theme switch there too), `h` slide number. A click on a picture zooms it.
- **Structure / Aufbau:** Intro · Why standards · The components (the chain, then eight components one by one:
  semantic model, MockupKitchen, app spec, dwg cli, the visuals ChartKitchen and P&L Statement, Fabric App, Power BI
  report from the same spec, fabscan) · Demo · One run (a complete run from raw data to the deployed app, logged on
  1 December 2026 with a made-up brewery: timeline, result, a change after feedback) · What remains · Appendix
  (fallback pictures F1 to F5, run log R1 to R6, test bench, showcase, links, sources).
- **PDF:** `node tools/export.mjs both` writes `export/Data-Bash-2026-IBCS-Fabric-Apps-EN.pdf` and `-DE.pdf`
  (light). `--theme dark` or `--theme both` adds the dark variants (`…-dark.pdf`), `--shots` writes one picture per
  slide to `export/shots-<lang>[-dark]/`. Playwright; the run also checks the console, external requests,
  overflow per slide and content that runs into the footer line.
- **Demo:** `demo/DEMO.md` is the run sheet for the 30-minute live demo (MockupKitchen → export → dwg cli → deployed
  Fabric App), `demo/demo.ps1` the commands block by block, `demo/spec/` the rehearsed files, `demo/shots/` the
  fallback pictures per step. `demo/GENERALPROBE.md` and
  `demo/generalprobe.ps1` prepare the dress rehearsal with deploy into a throwaway workspace.
  `demo/archiv-2026-11-27/` keeps the local live build of the German talk.
- **Local preview / lokale Vorschau:** `.claude/launch.json` has the entry `databash-2026` (port 8826).

Used: [dwg cli](https://github.com/Losveratos/dwg-cli), ChartKitchen 1.61 and P&L Statement 1.11 byDatenWG,
MockupKitchen 0.12.1, fabscan, the Rayfin CLI for Fabric Apps. All data is synthetic. IBCS® is a registered trademark
of the IBCS Institute; the visuals are inspired by IBCS and not certified. Fonts are self-hosted (SIL OFL 1.1), the
deck loads nothing from third-party servers.
