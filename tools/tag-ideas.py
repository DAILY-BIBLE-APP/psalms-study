"""Give each idea in a lesson its own comment box: add data-c (the stable thread name) and data-ct (its label)
to the blocks the bridge script turns into idea threads. Run once per lesson file; blocks already tagged are left
alone, so a published name never changes.

  python3 tools/tag-ideas.py series/hebrews/hebrews-002.html            # tag and print the list
  python3 tools/tag-ideas.py --check series/hebrews/hebrews-002.html    # only list what is there

Tagged: each Through the week day (#week .days li), each key word card (article.kw), each Greek or Old Testament
note (.gk, plus loose paragraphs in #ot / #greek), each Verse by verse paragraph (direct <p> children of .part, not
.cap), each Christ point (<p> with a bold lead in #christ), each Application takeaway (.app > div), each Background
explainer (.bgx), each Voices quotation or hymn (.vq) and each part of A hard question (.hp). Hebrews so far and Group
night keep only their heading box.
"""
import html, re, sys, unicodedata

DAYS = {"Sun": "Sunday", "Mon": "Monday", "Tue": "Tuesday", "Wed": "Wednesday", "Thu": "Thursday", "Fri": "Friday", "Sat": "Saturday"}

def text(h):
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", "", h))).strip()

def slug(s, prefix, used, words=None):
    s = unicodedata.normalize("NFKD", s.replace("’", "").replace("‘", "").replace("'", "").replace("ʼ", ""))
    s = "".join(c for c in s if not unicodedata.combining(c)).lower()
    parts = [p for p in re.split(r"[^a-z0-9]+", s) if p and p not in ("v", "vv")][: words or 99]
    out = prefix
    for p in parts:
        nxt = out + "-" + p
        if len(nxt) > 30: break
        out = nxt
    if out == prefix: out = prefix + "-1"
    base, n = out, 2
    while out in used:
        out = (base[: 30 - len(str(n)) - 1] + "-" + str(n)); n += 1
    used.add(out)
    return out

def lead(inner):
    b = re.match(r"\s*<b>(.*?)</b>", inner, re.S)
    if b: return text(b.group(1)).rstrip(".:")
    w = text(inner).split(" ")
    for i, x in enumerate(w[:7]):  # a short first sentence is the whole label
        if re.search(r"[.?!:]$", x) and not re.search(r"\bvv?\.$", x): return " ".join(w[: i + 1])[:-1]
    t = " ".join(w[:6])
    if t.count("(") > t.count(")"): t = t[: t.rfind("(")]
    return t.rstrip(" ,;") + ("…" if len(w) > 6 else "")

def attr(tag, cid, ct):
    return tag[:-1] + f' data-c="{cid}" data-ct="{html.escape(ct, quote=True)}">'

def sections(s):
    for m in re.finditer(r'<section\b[^>]*\bid="([a-z0-9-]+)"[^>]*>', s):
        yield m.group(1), m.end(), s.find("</section>", m.end())

def tag(s):
    used = set(re.findall(r'data-c="([a-z0-9-]+)"', s)) | set(re.findall(r'<section\b[^>]*\bid="([a-z0-9-]+)"', s))
    edits = []  # (start, end, replacement)
    def add(start, tagtext, cid, ct):
        if "data-c=" in tagtext: return
        edits.append((start, start + len(tagtext), attr(tagtext, cid, ct)))
    for sid, a, b in sections(s):
        seg = s[a:b]
        if sid == "week":
            for m in re.finditer(r'(<li\b[^>]*>)\s*<span class="d">(\w+)</span>', seg):
                d = DAYS.get(m.group(2), m.group(2))
                add(a + m.start(1), m.group(1), slug(d, "week", used), d)
        for m in re.finditer(r'(<article class="kw"[^>]*>).*?<span class="tr">(.*?)</span>', seg, re.S):
            t = text(m.group(2)); add(a + m.start(1), m.group(1), slug(t, sid, used), t)
        for m in re.finditer(r'(<div class="gk"[^>]*>)\s*<h3>(.*?)</h3>', seg, re.S):
            t = text(re.sub(r'<span lang="grc">.*?</span>', "", m.group(2))); add(a + m.start(1), m.group(1), slug(t, sid, used), t)
        if sid in ("ot", "greek"):  # loose notes directly in the section's wrap
            depth = 0
            for m in re.finditer(r"<(/?)(div|p)\b([^>]*)>", seg):
                if m.group(2) == "div": depth += -1 if m.group(1) else 1; continue
                if m.group(1) or depth != 1 or "class=" in m.group(3): continue
                inner = seg[m.end(): seg.find("</p>", m.end())]
                t = lead(inner); add(a + m.start(), m.group(0), slug(t, sid, used, 4), t)
        if sid == "verses":
            for pm in re.finditer(r'<div class="part"[^>]*>', seg):
                depth, i = 1, pm.end()
                for m in re.finditer(r"<(/?)(div|p)\b([^>]*)>", seg[pm.end():]):
                    j = pm.end() + m.start()
                    if m.group(2) == "div":
                        depth += -1 if m.group(1) else 1
                        if depth == 0: break
                        continue
                    if m.group(1) or depth != 1 or "class=" in m.group(3): continue
                    inner = seg[j + len(m.group(0)): seg.find("</p>", j)]
                    t = lead(inner); add(a + j, m.group(0), slug(t, "verses", used, 4), t)
        if sid == "christ":
            for m in re.finditer(r"(<p>)<b>(.*?)</b>", seg, re.S):
                t = text(m.group(2)).rstrip(".:"); add(a + m.start(1), m.group(1), slug(t, "christ", used, 4), t)
        if sid == "background":  # each explainer, named from its heading
            for m in re.finditer(r'(<div class="bgx"[^>]*>)\s*<h3>(.*?)</h3>', seg, re.S):
                t = text(m.group(2)); add(a + m.start(1), m.group(1), slug(t, "background", used, 5), t)
        if sid == "voices":  # each quotation or hymn, named from its hymn title or its author
            for m in re.finditer(r'(<div class="vq"[^>]*>)(.*?)</div>', seg, re.S):
                h = re.search(r"<h3>(.*?)</h3>", m.group(2), re.S); c = re.search(r"<cite>(.*?)</cite>", m.group(2), re.S)
                t = text(h.group(1)) if h else re.split(r"\s*[(,]", text(c.group(1)) if c else "quote")[0]
                add(a + m.start(1), m.group(1), slug(t, "voices", used, 4), t)
        if sid == "hard":  # each part of the answer
            for m in re.finditer(r'(<div class="hp"[^>]*>)\s*<h3>(.*?)</h3>', seg, re.S):
                t = text(m.group(2)); add(a + m.start(1), m.group(1), slug(t, "hard", used, 5), t)
        if sid == "apply":
            for m in re.finditer(r'<div class="app"[^>]*>', seg):
                for d in re.finditer(r"(<div>)\s*<b>(.*?)</b>", seg[m.end():]):
                    t = text(d.group(2)); add(a + m.end() + d.start(1), d.group(1), slug(t, "apply", used, 5), t)
    for start, end, rep in sorted(edits, reverse=True):
        s = s[:start] + rep + s[end:]
    return s

def listing(s):
    return re.findall(r'data-c="([a-z0-9-]+)" data-ct="([^"]*)"', s)

if __name__ == "__main__":
    check = "--check" in sys.argv
    for f in [a for a in sys.argv[1:] if a != "--check"]:
        s = open(f, encoding="utf-8").read()
        if not check:
            s = tag(s); open(f, "w", encoding="utf-8").write(s)
        items = listing(s)
        print(f"{f}: {len(items)} ideas")
        for cid, ct in items: print(f"  {cid:30} {html.unescape(ct)}")
