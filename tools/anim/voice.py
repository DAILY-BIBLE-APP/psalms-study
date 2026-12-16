"""Record a lesson animation's narration, one file per line, and write its timeline.

  python3 tools/anim/voice.py tools/anim/hebrews-002.json /tmp/anim-h2

Needs kokoro-onnx and soundfile (pip install --break-system-packages kokoro-onnx soundfile) and the two model files
from https://github.com/thewh1teagle/kokoro-onnx/releases/tag/model-files-v1.0 (kokoro-v1.0.int8.onnx, voices-v1.0.bin)
in /tmp/tts (or set KOKORO_DIR). The script file gives "voice" (the leader chose af_heart), "speed", the pauses, the
section "titles", and "lines": [{"sec", "text" (the caption), "say" (optional respelling for the voice)}].
Writes line-NN.wav and timeline.json ({"total", "titles", "sections": {sec: start}, "cues": [{sec, start, caption}]}).
Each section starts a little before its first line, so its chime and picture lead the words.
"""
import json, os, sys
import numpy as np, soundfile as sf
from kokoro_onnx import Kokoro

doc = json.load(open(sys.argv[1], encoding="utf-8")); out = sys.argv[2]; os.makedirs(out, exist_ok=True)
d = os.environ.get("KOKORO_DIR", "/tmp/tts")
k = Kokoro(os.path.join(d, "kokoro-v1.0.int8.onnx"), os.path.join(d, "voices-v1.0.bin"))
t, prev, cues, secs = doc.get("lead", 1.6), None, [], {}
for i, ln in enumerate(doc["lines"]):
    s, sr = k.create(ln.get("say") or ln["text"], voice=doc.get("voice", "af_heart"), speed=doc.get("speed", 0.95), lang="en-us")
    a = np.abs(s); idx = np.where(a > 0.01)[0]; s = s[max(0, idx[0] - 240): idx[-1] + 480]   # trim the silence around each line
    sf.write(os.path.join(out, f"line-{i:02d}.wav"), s, sr)
    if prev is not None and ln["sec"] != prev: t += doc.get("section_gap", 1.1)
    if ln["sec"] not in secs: secs[ln["sec"]] = 0 if prev is None else round(t - 0.45, 2)
    cues.append({"i": i, "sec": ln["sec"], "start": round(t, 2), "dur": round(len(s) / sr, 2), "caption": ln["text"]})
    t += len(s) / sr + doc.get("gap", 0.42); prev = ln["sec"]
tl = {"total": round(t + 1.8, 2), "titles": doc.get("titles", {}), "sections": secs, "cues": cues}
json.dump(tl, open(os.path.join(out, "timeline.json"), "w"), indent=1, ensure_ascii=False)
print("total", tl["total"], "s;", secs)
