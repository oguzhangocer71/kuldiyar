from pathlib import Path
import json, sys
m = Path("assets/pilot/manifest.json")
if not m.exists(): print("[HATA] manifest.json yok", file=sys.stderr); sys.exit(1)
d = json.loads(m.read_text(encoding="utf-8"))
gates = ["canon_locked","mesh_clean","cloth_knee_clipping_free","facial_expressions_3x","lighting_and_fps_passed","rollback_verified"]
open_g = [k for k in gates if d.get("gates", {}).get(k) is not True]
if d.get("status") == "APPROVED" and open_g: print("[KAPALI] " + ", ".join(open_g), file=sys.stderr); sys.exit(1)
print(f"[OK] stage={d.get('stage')} status={d.get('status')} open_gates={len(open_g)}/{len(gates)}")