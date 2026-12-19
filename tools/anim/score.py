"""Compose the music bed for a lesson animation and mix it under the narration from voice.py.

  python3 tools/anim/score.py tools/anim/hebrews-002.json /tmp/anim-h2 series/hebrews/anim/hebrews-002.mp3

The script file's "music" gives: "chords" (one chord per section, note names like "D3"), optional "split" (a
first chord until line N of the intro), optional "lean" (a chord under the line before a section, to lead into it),
"chimes" (one bell per section after the intro, in order), optional "resolve" (a fuller bell chord at a section) and
optional "bells" ([seconds, note, loudness] for small touches such as lamps lighting), and optional "fx" (sound touches
placed on a line of the narration: a low thud, a whoosh, a shimmer, a sparkle; see below). Soft scattered notes from each
chord play under the explanations. The voice sits at a steady level; the music is 8 dB under it between lines and
dips further while the narrator speaks. Writes a mono 96 kbps MP3 (MP3 is the audio format the artifact host accepts).
"""
import json, subprocess, sys
import numpy as np, soundfile as sf
from scipy.signal import fftconvolve, butter, sosfilt, resample_poly

doc = json.load(open(sys.argv[1], encoding="utf-8")); work, mp3 = sys.argv[2], sys.argv[3]
T = json.load(open(f"{work}/timeline.json", encoding="utf-8")); M = doc["music"]
SR = 44100; total = T["total"]; S = T["sections"]; cues = T["cues"]
N = int(total * SR); t = np.arange(N) / SR; rng = np.random.default_rng(11)
NAMES = {'C':0,'C#':1,'D':2,'D#':3,'E':4,'F':5,'F#':6,'G':7,'G#':8,'A':9,'A#':10,'B':11}
hz = lambda n: 440 * 2 ** ((NAMES[n[:-1]] + 12 * (int(n[-1]) + 1) - 69) / 12)
def env(a, b, att=1.6, rel=2.0):
    e = np.zeros(N); i0, i1 = int(max(0, a) * SR), min(N, int((b + rel) * SR)); x = t[i0:i1]
    e[i0:i1] = np.clip((x - a) / att, 0, 1) * np.clip((b + rel - x) / rel, 0, 1); return e ** 1.5
pad = np.zeros(N); arp = np.zeros(N); bells = np.zeros(N)
def chord(notes, a, b, gain=1.0):
    global pad
    e = env(a, b) * gain
    for n in notes:
        f = hz(n); w = np.zeros(N)
        for det in (0.9985, 1.0, 1.0015):
            ph = rng.uniform(0, 6.28)
            w += np.sin(2*np.pi*f*det*t+ph) + 0.28*np.sin(4*np.pi*f*det*t+ph) + 0.08*np.sin(6*np.pi*f*det*t+ph)
        pad += w * e / len(notes)
def bell(buf, f, at, amp=1.0, tau=1.8):
    i = int(at * SR); L = int(4.5 * SR); x = np.arange(L) / SR; s = np.zeros(L)
    for r, a, tt in ((1, 1, tau), (2.0, .32, tau*.6), (2.76, .22, tau*.42), (5.4, .08, .3)): s += a*np.sin(2*np.pi*f*r*x)*np.exp(-x/tt)
    s *= np.clip(x / 0.004, 0, 1) * amp; j = min(N, i + L); buf[i:j] += s[:j - i]
order = list(S.keys())                      # sections in the order they play
starts = [S[k] for k in order] + [total - 2.0]
if "split" in M:
    cut = cues[M["split"]["line"]]["start"]; chord(M["split"]["chord"], 0, cut, 0.8); chord(M["chords"][order[0]], cut - 0.3, starts[1], 1.0)
for n, k in enumerate(order):
    if n == 0 and "split" in M: continue
    a, b = starts[n], starts[n + 1]
    chord(M["chords"][k], a - 0.3, b, 1.2 if M.get("resolve", {}).get("sec") == k else 1.0)
    if n == 0 or n == len(order) - 1: continue
    tones = [x[:-1] + "5" for x in M["chords"][k][2:]]   # soft scattered notes while the narrator explains
    x = a + 2.4
    while x < b - 1.5: bell(arp, hz(tones[rng.integers(len(tones))]), x, 0.07, 1.4); x += rng.uniform(1.8, 2.8)
if "lean" in M:
    k = M["lean"]["before"]; last = [c for c in cues if c["start"] < S[k]][-1]
    chord(M["lean"]["chord"], last["start"], S[k] - 0.2, 0.6)
for k, n in zip(order[1:], M.get("chimes", [])): bell(bells, hz(n), S[k] + 0.05, 0.55)
if "resolve" in M:
    for j, n in enumerate(M["resolve"]["notes"]): bell(bells, hz(n), S[M["resolve"]["sec"]] + 0.1 + 0.02 * j, 0.45)
for at, n, amp in M.get("bells", []): bell(bells, hz(n), at, amp)
# optional sound touches tied to the narration: {"line": n, "frac": 0..1 of that line, "offset": s} or {"sec": name, "offset": s},
# with "kind": thud (a soft low knock), whoosh (air), shimmer (rising notes), sparkle (bright cluster), break (all three at once)
fxb = np.zeros(N)
def noise_burst(at, rise, fall, lo, hi, amp):
    i = int(at * SR); L = int((rise + fall) * SR); x = np.arange(L) / SR
    e = np.where(x < rise, x / rise, np.exp(-(x - rise) / (fall / 3))) * amp
    s = sosfilt(butter(2, [lo, hi], 'band', fs=SR, output='sos'), rng.standard_normal(L)) * e
    j = min(N, i + L); fxb[i:j] += s[:j - i] * 3
def thud(at, amp):
    i = int(at * SR); L = int(1.2 * SR); x = np.arange(L) / SR
    s = np.sin(2 * np.pi * (62 * x - 9 * x * x)) * np.exp(-x / 0.32) * np.clip(x / 0.006, 0, 1) * amp
    j = min(N, i + L); fxb[i:j] += s[:j - i]
PENTA = ["D", "E", "F#", "A", "B"]
for f in M.get("fx", []):
    if "line" in f: c = cues[f["line"]]; at = c["start"] + f.get("frac", 0) * c["dur"] + f.get("offset", 0)
    else: at = S[f["sec"]] + f.get("offset", 0)
    g, k = f.get("gain", 0.5), f["kind"]
    if k in ("thud", "break"): thud(at, 1.4 * g)
    if k in ("whoosh", "break"): noise_burst(at - 0.3, 0.35, 0.7, 500, 4200, 0.5 * g)
    if k == "shimmer":
        for j in range(9): bell(bells, hz(PENTA[j % 5] + str(5 + j // 5)), at + j * 0.16, 0.22 * g, 1.2)
    if k in ("sparkle", "break"):
        for j in range(6): bell(bells, hz(PENTA[rng.integers(5)] + str(6 - (j % 2))), at + rng.uniform(0, 0.5), 0.2 * g, 0.9)
pad *= 1 + 0.06 * np.sin(2 * np.pi * 0.16 * t); pad = sosfilt(butter(2, 2600, 'low', fs=SR, output='sos'), pad)
music = pad * 0.55 + bells * 0.32 + arp * 0.32 + fxb * 0.3
L = int(2.4 * SR); x = np.arange(L) / SR
ir = rng.standard_normal(L) * np.exp(-x / 0.55); ir = sosfilt(butter(1, 3200, 'low', fs=SR, output='sos'), ir); ir /= np.sqrt(np.sum(ir ** 2))
music = 0.72 * music + 0.5 * fftconvolve(music, ir)[:N]                         # a little room
music *= np.clip((total - t) / 2.0, 0, 1) * np.clip(t / 1.0, 0, 1); music /= np.max(np.abs(music)) + 1e-9
v = np.zeros(N)
for c in cues:
    s, sr = sf.read(f"{work}/line-{c['i']:02d}.wav"); s = resample_poly(s, 147, 80) if sr == 24000 else s
    i = int(c["start"] * SR); j = min(N, i + len(s)); v[i:j] += s[:j - i]
v /= np.sqrt(np.mean(v[np.abs(v) > 0.02] ** 2))
venv = np.convolve(np.abs(v) > 0.05, np.ones(int(0.35 * SR)) / int(0.35 * SR), 'same')
duck = 1 - 0.45 * np.clip(venv * 3, 0, 1)
rms = lambda a: np.sqrt(np.mean(a ** 2)) + 1e-12
sp = np.abs(v) > 0.05; gap = (~(venv > 0.02)) & (t > 0.5) & (t < total - 2)
mix = v + music * duck * rms(v[sp]) * 10 ** (-8 / 20) / rms(music[gap])
mix *= 0.89 / np.max(np.abs(mix))
sf.write(f"{work}/mix.wav", mix.astype(np.float32), SR)
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", f"{work}/mix.wav", "-ac", "1", "-c:a", "libmp3lame", "-b:a", "96k", mp3], check=True)
db = lambda a: round(20 * np.log10(rms(a)), 1)
print("speech", db(mix[sp]), "dB; music between lines", db(mix[gap]), "dB; peak", round(20 * np.log10(np.max(np.abs(mix))), 1), "dB;", mp3)
