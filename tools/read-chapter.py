"""Record a lesson's chapter for the Listen button: the full passage read aloud in the KJV and in the BSB, in the
animation voice (Kokoro af_heart, speed 0.95), with the time each verse starts so the page can light it up.

  python3 tools/read-chapter.py series/hebrews/hebrews-002.html

Reads the verses from the page itself (the .v paragraphs in the KJV and BSB blocks, so the audio says exactly what is
printed), writes series/<series>/audio/<lesson>-kjv.mp3 and -bsb.mp3, and fills in the page's
<div class="la" …></div> (in the text section, right after the KJV/BSB switch) with the file names, verse start
times and lengths. Needs kokoro-onnx, soundfile and ffmpeg, and the model files in /tmp/tts (see CLAUDE.md,
"Lesson animation"). Recording a chapter takes a few minutes.

Older words the voice says wrongly are respelled in RESPELL (the page text is never changed). To check a word:
Kokoro(...).tokenizer.phonemize(word, "en-us").
"""
import html, os, re, subprocess, sys, tempfile
import numpy as np, soundfile as sf

MODEL, VOICES, VOICE, SPEED = "/tmp/tts/kokoro-v1.0.int8.onnx", "/tmp/tts/voices-v1.0.bin", "af_heart", 0.95
RESPELL = {"hast": "hassed", "recompence": "recompense", "visitest": "visitist", "partakers": "par-takers", "sanctifieth": "sanctify-eth"}
NAMES = {"kjv": "King James Version", "bsb": "Berean Standard Bible"}
NUM = "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty".split()
LEAD, AFTER_TITLE, BETWEEN, TAIL = 0.5, 0.9, 0.5, 0.8

def words(n):
    if n <= 20: return NUM[n]
    tens = "twenty thirty forty fifty sixty seventy eighty ninety".split()
    if n < 100: return tens[n // 10 - 2] + ("" if n % 10 == 0 else "-" + NUM[n % 10])
    return str(n)

def clean(h):
    h = re.sub(r"<sup>.*?</sup>", "", h)
    h = re.sub(r"</span>\s*<span[^>]*>", " ", h)
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", "", h))).strip()

def verses(page, ver):
    m = re.search(r'<div data-ver="%s"[^>]*>(.*?)\n</div>' % ver, page, re.S)
    if not m: sys.exit(f"no {ver} block found")
    out = []
    for p in re.finditer(r'<p class="v[^"]*"[^>]*>(.*?)</p>', m.group(1), re.S):
        n = int(re.search(r"<sup>(\d+)</sup>", p.group(1)).group(1))
        out.append((n, clean(p.group(1))))
    return out

def respell(t):
    for a, b in RESPELL.items():
        t = re.sub(r"\b%s\b" % a, lambda m: b.capitalize() if m.group(0)[0].isupper() else b, t, flags=re.I)
    return t.replace("“", "").replace("”", "").replace("‘", "'").replace("’", "'")

def main(path):
    from kokoro_onnx import Kokoro
    k = Kokoro(MODEL, VOICES)
    page = open(path, encoding="utf-8").read()
    title = clean(re.search(r"<h1>(.*?)</h1>", page, re.S).group(1))          # "Hebrews 2"
    book, ch = re.match(r"(.+?)\s+(\d+)$", title).groups()
    unit = "Psalm" if book.startswith("Psalm") else "chapter"
    spoken = f"{book} {words(int(ch))}." if unit == "Psalm" else f"{book}, chapter {words(int(ch))}."
    stem = os.path.splitext(os.path.basename(path))[0]
    outdir = os.path.join(os.path.dirname(path), "audio"); os.makedirs(outdir, exist_ok=True)
    attrs = {"title": title}
    for ver in ("kjv", "bsb"):
        vs = verses(page, ver); sr = 24000; parts = [np.zeros(int(LEAD * sr))]; t = LEAD; starts = []
        for i, text in enumerate([f"{spoken} {NAMES[ver]}."] + [v[1] for v in vs]):
            a, sr = k.create(respell(text), voice=VOICE, speed=SPEED, lang="en-us")
            if i: starts.append(round(t, 2))
            parts.append(a); t += len(a) / sr
            gap = AFTER_TITLE if i == 0 else BETWEEN; parts.append(np.zeros(int(gap * sr))); t += gap
            print(f"  {ver} {'title' if i == 0 else vs[i-1][0]}: {len(a)/sr:.1f}s", flush=True)
        parts.append(np.zeros(int(TAIL * sr))); audio = np.concatenate(parts).astype(np.float32)
        mp3 = os.path.join(outdir, f"{stem}-{ver}.mp3")
        with tempfile.TemporaryDirectory() as d:
            w = os.path.join(d, "a.wav"); sf.write(w, audio, sr)
            subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", w, "-af", "loudnorm=I=-18:TP=-1.5:LRA=11",
                            "-ar", "24000", "-ac", "1", "-c:a", "libmp3lame", "-b:a", "64k", mp3], check=True)
        attrs[ver] = f"audio/{stem}-{ver}.mp3"; attrs["t" + ver] = ",".join(map(str, starts)); attrs["d" + ver] = f"{len(audio)/sr:.1f}"
        print(f"{mp3}: {len(audio)/sr:.1f}s, {os.path.getsize(mp3)//1024} KB")
    div = '<div class="la"' + "".join(f' data-{a}="{html.escape(v, quote=True)}"' for a, v in attrs.items()) + "></div>"
    if not re.search(r'<div class="la"[^>]*></div>', page): sys.exit('add <div class="la"></div> after the KJV/BSB switch, then run again')
    page = re.sub(r'<div class="la"[^>]*></div>', lambda m: div, page, count=1)
    open(path, "w", encoding="utf-8").write(page)
    print("updated", path)

if __name__ == "__main__":
    main(sys.argv[1])
