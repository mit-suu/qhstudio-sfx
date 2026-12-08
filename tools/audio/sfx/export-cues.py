"""Export a HyperFrames --silent film's scene marks (data/timeline.json) as the real-sound cue file out/cues.json.

    python tools/audio/sfx/export-cues.py <job>          (or: tools/audio/sfx/sfx.sh cues <job>)

Each mark becomes one event on its exact frame: kind = what happens on screen, id = "<scene>:<mark>", so the sound
design matches classes of action with a regex. Scene starts become `transition` events.

Default kind: the mark name without trailing digits (crack3 -> crack, pour -> pour). An optional <job>/audio/cue-map.json
refines it (every key optional):
  {"bpm":     100,                                                    the film's beat grid (when timeline.json has none)
   "kinds":   [["^(press|lid)$", "clink"], ["^splash$", "drop"]],   first regex that matches the mark name wins
   "ends":    {"pour": "pourend"},                                    continuous actions: dur = frames to the end mark
   "pan":     {"s07-stir:clink1": 0.35},                              per event id, -1..1
   "events":  {"s05-drip:splash": {"variant": "hero", "weight": 1.8}}} extra fields merged into one event
Worked example: channels/phin/audio/cue-map.json.
"""
import json
import re
import sys
from pathlib import Path

if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
    print(__doc__)
    sys.exit(0 if len(sys.argv) > 1 else 2)

root = Path(sys.argv[1])
tl_path = root / "data/timeline.json"
if not tl_path.exists():
    sys.exit(f"export-cues: {tl_path} not found (this exporter reads the HyperFrames --silent timeline; for other "
             f"renderers write out/cues.json from the picture code, see tools/audio/sfx/README.md)")
tl = json.loads(tl_path.read_text(encoding="utf-8"))
cfg_path = root / "audio/cue-map.json"
cfg = json.loads(cfg_path.read_text(encoding="utf-8")) if cfg_path.exists() else {}
kinds = [(re.compile(rx), k) for rx, k in cfg.get("kinds", [])]
ends, pans, extra = cfg.get("ends", {}), cfg.get("pan", {}), cfg.get("events", {})
fps = tl.get("fps", 30)


def kind_of(name):
    return next((k for rx, k in kinds if rx.search(name)), re.sub(r"\d+$", "", name) or name)


events = []
for sid, sc in tl["scenes"].items():
    if sc["start"] > 0:
        events.append({"f": round(sc["start"] * fps, 3), "kind": "transition", "id": f"{sid}:in", "weight": 1.0, "pan": 0.0})
    times = {w[0]: w[1] for line in sc["lines"] for w in line["words"]}
    for name, t in times.items():
        eid = f"{sid}:{name}"
        ev = {"f": round(t * fps, 3), "kind": kind_of(name), "id": eid, "weight": 1.0, "pan": pans.get(eid, 0.0)}
        end = ends.get(name)
        if end and end in times:
            ev["dur"] = round((times[end] - t) * fps, 3)
        ev.update(extra.get(eid, {}))
        events.append(ev)
events.sort(key=lambda e: e["f"])

acts = {sid.split("-", 1)[-1]: {"from": round(sc["start"] * fps), "dur": round((sc["end"] - sc["start"]) * fps)}
        for sid, sc in tl["scenes"].items()}
out = {"_doc": "Cue file exported from data/timeline.json scene marks by tools/audio/sfx/export-cues.py; f = absolute frame.",
       "fps": fps, "bpm": tl.get("bpm") or cfg.get("bpm"), "total": round(tl["duration"] * fps), "acts": acts, "events": events}
(root / "out").mkdir(exist_ok=True)
(root / "out/cues.json").write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
print(f"wrote {root / 'out/cues.json'}: {len(events)} events, {out['total']} frames, kinds: "
      + ", ".join(sorted({e['kind'] for e in events})))
