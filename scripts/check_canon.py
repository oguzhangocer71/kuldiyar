from pathlib import Path
import json, re, sys
ROOT = Path(".")
ID_RE = re.compile(r"\b(?:CHAR|LOC|BEST|FACT|QUEST)_[0-9]{3,4}\b")
known = set(json.loads((ROOT/"canon/ids.json").read_text(encoding="utf-8")).get("ids", [])) if (ROOT/"canon/ids.json").exists() else set()
dec = json.loads((ROOT/"canon/decisions.json").read_text(encoding="utf-8")).get("decisions", {}) if (ROOT/"canon/decisions.json").exists() else {}
open_d = {}
if not dec.get("ULU_BUGU", {}).get("locked"): open_d["Ulu Buğu"] = "kilitlenmedi"
if not dec.get("C40_IDENTITY", {}).get("locked"): open_d["C40"] = "kilitlenmedi"
if not dec.get("DUMANKAR_HUB", {}).get("locked"): open_d["Çanhisar"] = "kilitlenmedi"; open_d["Kırağı Çanı"] = "kilitlenmedi"
errs, warns = [], []
for f in ROOT.rglob("*"):
    if not f.is_file() or f.suffix not in {".md",".json",".txt",".gd",".tres"} or any(x in {".git",".godot","assets","renders","build","__pycache__"} for x in f.parts): continue
    t = f.read_text(encoding="utf-8", errors="replace")
    for k, v in open_d.items():
        if k in t: warns.append(f"[UYARI] {f}: {k} ({v})")
    for m in sorted(set(ID_RE.findall(t))):
        if known and m not in known: errs.append(f"[HATA] {f}: {m}")
for w in warns: print(w)
for e in errs: print(e, file=sys.stderr)
print(f"Ozet: {len(errs)} hata, {len(warns)} uyari.")
sys.exit(1 if errs else 0)