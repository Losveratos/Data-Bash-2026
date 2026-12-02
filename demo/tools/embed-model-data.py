"""Bettet die Demo-CSVs in die M-Abfragen eines exportierten Semantikmodells ein.

Ersetzt je Tabelle genau die Stelle  File.Contents(DemoPfad & "<datei>.csv")  durch die komprimierten Bytes derselben
Datei (wie "Daten eingeben" in Power BI Desktop: Base64 + Deflate). Alle weiteren Schritte der Abfrage (Csv.Document,
Typen) bleiben wie sie sind. Danach braucht die Aktualisierung keine Datei, kein Gateway und keine Anmeldedaten.

  python embed.py <X.SemanticModel> <ordner mit den csv>
"""
import base64
import pathlib
import re
import sys
import zlib

model, data = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
rx = re.compile(r'File\.Contents\(DemoPfad & "([^"]+\.csv)"\)')
total = 0
for f in sorted((model / "definition" / "tables").glob("*.tmdl")):
    text = f.read_text(encoding="utf-8")
    hits = rx.findall(text)
    if not hits:
        continue

    def embed(m):
        raw = (data / m.group(1)).read_bytes()
        c = zlib.compressobj(9, zlib.DEFLATED, -15)          # raw deflate, as Compression.Deflate expects
        packed = c.compress(raw) + c.flush()
        assert zlib.decompress(packed, -15) == raw
        b64 = base64.b64encode(packed).decode("ascii")
        print(f"{f.name}: {m.group(1)} {len(raw):,} bytes -> {len(b64):,} chars")
        return f'Binary.Decompress(Binary.FromText("{b64}", BinaryEncoding.Base64), Compression.Deflate)'

    new = rx.sub(embed, text)
    assert "File.Contents" not in new
    f.write_text(new, encoding="utf-8", newline="\n")
    total += len(hits)
print("embedded files:", total)
