"""Build bible/kjv/<book>.json and bible/bsb/<book>.json for the verse bubbles.

Sources (public domain), downloaded outside the repo:
  KJV: KJV.csv from github.com/scrollmapper/bible_databases for the wording (it matches Bible Hub's KJV),
       with capitals (LORD, GOD) and psalm titles taken from eng-kjv.osis.xml from github.com/seven1m/open-bibles
       (eBible.org text), matched word by word; dashes in names become hyphens
  BSB: BSB.csv from github.com/scrollmapper/bible_databases (the copy checked against Bible Hub),
       with psalm titles split off verse 1 using eng-engbsb.txt + vref.txt from github.com/BibleNLP/ebible
Usage: python3 tools/build-bible.py KJV_CSV KJV_OSIS BSB_CSV EBIBLE_BSB_TXT EBIBLE_VREF OUT_DIR
Each file: {"b": book name, "c": [[verse 1, verse 2, ...], ...chapters], "t": {"3": "psalm title", ...}}
An empty string is a verse the BSB leaves out of its main text (it gives it in a footnote).
"""
import csv, difflib, json, os, re, sys, html

BOOKS = [  # file id, display name, OSIS id, scrollmapper name, USFM id
 ("gen","Genesis","Gen","Genesis","GEN"),("exod","Exodus","Exod","Exodus","EXO"),("lev","Leviticus","Lev","Leviticus","LEV"),
 ("num","Numbers","Num","Numbers","NUM"),("deut","Deuteronomy","Deut","Deuteronomy","DEU"),("josh","Joshua","Josh","Joshua","JOS"),
 ("judg","Judges","Judg","Judges","JDG"),("ruth","Ruth","Ruth","Ruth","RUT"),("1sam","1 Samuel","1Sam","I Samuel","1SA"),
 ("2sam","2 Samuel","2Sam","II Samuel","2SA"),("1kgs","1 Kings","1Kgs","I Kings","1KI"),("2kgs","2 Kings","2Kgs","II Kings","2KI"),
 ("1chr","1 Chronicles","1Chr","I Chronicles","1CH"),("2chr","2 Chronicles","2Chr","II Chronicles","2CH"),("ezra","Ezra","Ezra","Ezra","EZR"),
 ("neh","Nehemiah","Neh","Nehemiah","NEH"),("esth","Esther","Esth","Esther","EST"),("job","Job","Job","Job","JOB"),
 ("ps","Psalm","Ps","Psalms","PSA"),("prov","Proverbs","Prov","Proverbs","PRO"),("eccl","Ecclesiastes","Eccl","Ecclesiastes","ECC"),
 ("song","Song of Songs","Song","Song of Solomon","SNG"),("isa","Isaiah","Isa","Isaiah","ISA"),("jer","Jeremiah","Jer","Jeremiah","JER"),
 ("lam","Lamentations","Lam","Lamentations","LAM"),("ezek","Ezekiel","Ezek","Ezekiel","EZK"),("dan","Daniel","Dan","Daniel","DAN"),
 ("hos","Hosea","Hos","Hosea","HOS"),("joel","Joel","Joel","Joel","JOL"),("amos","Amos","Amos","Amos","AMO"),
 ("obad","Obadiah","Obad","Obadiah","OBA"),("jonah","Jonah","Jonah","Jonah","JON"),("mic","Micah","Mic","Micah","MIC"),
 ("nah","Nahum","Nah","Nahum","NAM"),("hab","Habakkuk","Hab","Habakkuk","HAB"),("zeph","Zephaniah","Zeph","Zephaniah","ZEP"),
 ("hag","Haggai","Hag","Haggai","HAG"),("zech","Zechariah","Zech","Zechariah","ZEC"),("mal","Malachi","Mal","Malachi","MAL"),
 ("matt","Matthew","Matt","Matthew","MAT"),("mark","Mark","Mark","Mark","MRK"),("luke","Luke","Luke","Luke","LUK"),
 ("john","John","John","John","JHN"),("acts","Acts","Acts","Acts","ACT"),("rom","Romans","Rom","Romans","ROM"),
 ("1cor","1 Corinthians","1Cor","I Corinthians","1CO"),("2cor","2 Corinthians","2Cor","II Corinthians","2CO"),("gal","Galatians","Gal","Galatians","GAL"),
 ("eph","Ephesians","Eph","Ephesians","EPH"),("phil","Philippians","Phil","Philippians","PHP"),("col","Colossians","Col","Colossians","COL"),
 ("1thess","1 Thessalonians","1Thess","I Thessalonians","1TH"),("2thess","2 Thessalonians","2Thess","II Thessalonians","2TH"),
 ("1tim","1 Timothy","1Tim","I Timothy","1TI"),("2tim","2 Timothy","2Tim","II Timothy","2TI"),("titus","Titus","Titus","Titus","TIT"),
 ("phlm","Philemon","Phlm","Philemon","PHM"),("heb","Hebrews","Heb","Hebrews","HEB"),("jas","James","Jas","James","JAS"),
 ("1pet","1 Peter","1Pet","I Peter","1PE"),("2pet","2 Peter","2Pet","II Peter","2PE"),("1john","1 John","1John","I John","1JN"),
 ("2john","2 John","2John","II John","2JN"),("3john","3 John","3John","III John","3JN"),("jude","Jude","Jude","Jude","JUD"),
 ("rev","Revelation","Rev","Revelation of John","REV"),
]
clean = lambda s: re.sub(r"\s+", " ", html.unescape(s)).strip()

def kjv(path):
    s = open(path, encoding="utf-8").read()
    verses, titles = {}, {}
    cur, buf, skip, intitle, tbuf, chap = None, [], 0, False, [], None
    for tok in re.findall(r"<[^>]+>|[^<]+", s):
        if tok.startswith("<"):
            m = re.match(r"<(/?)([\w:]+)([^>]*?)(/?)>", tok)
            if not m: continue
            close, name, attrs, selfc = m.groups()
            if name == "note":
                if not selfc: skip += -1 if close else 1
            elif name == "chapter" and 'sID="' in attrs:
                chap = re.search(r'osisRef="([^"]+)"', attrs).group(1)
            elif name == "title":
                if close:
                    if intitle and chap and chap != "Ps.119" and chap not in titles and cur is None:
                        titles[chap] = clean("".join(tbuf))
                    intitle = False
                elif 'type="psalm"' in attrs and not selfc:
                    intitle, tbuf = True, []
            elif name == "verse":
                sid = re.search(r'osisID="([^"]+)"', attrs)
                if sid and 'sID="' in attrs: cur, buf = sid.group(1), []
                elif 'eID="' in attrs and cur:
                    verses[cur] = clean("".join(buf)); cur = None
        elif not skip:
            if intitle: tbuf.append(tok)
            elif cur: buf.append(tok)
    return verses, titles

WORD = re.compile(r"[A-Za-z0-9]+")
def recase(base, model):
    """base's words and punctuation, with the capitals of model's matching words (Lord -> LORD)."""
    bw = list(WORD.finditer(base)); mw = WORD.findall(model)
    sm = difflib.SequenceMatcher(None, [m.group().lower() for m in bw], [w.lower() for w in mw], autojunk=False)
    out, last = [], 0
    for tag, i1, i2, j1, j2 in sm.get_opcodes():
        if tag != "equal": continue
        for k in range(i2 - i1):
            m = bw[i1 + k]; out.append(base[last:m.start()]); out.append(mw[j1 + k]); last = m.end()
    out.append(base[last:])
    return "".join(out)

def split_title(text, verse1):
    """Psalm verse 1 with its title in front -> (title, verse 1), by counting verse 1's words from the end."""
    bw = list(WORD.finditer(text)); n = len(WORD.findall(verse1))
    if n and len(bw) > n and [m.group().lower() for m in bw[-n:]] == [w.lower() for w in WORD.findall(verse1)]:
        cut = bw[-n].start()
        return text[:cut].strip(), text[cut:].strip()
    return None, text

def main(kjvcsv, osis, bsbcsv, ebtxt, vref, out):
    ov, ot = kjv(osis)
    kv, kt, report_k = {}, {}, {"recased": 0, "title_fail": []}
    osid_of = {b[3]: b[2] for b in BOOKS}
    for r in csv.DictReader(open(kjvcsv, encoding="utf-8")):
        o = osid_of[r["Book"]]; c, v = r["Chapter"], r["Verse"]; key = f"{o}.{c}.{v}"
        t = r["Text"].strip().replace("\u2013", "-")
        if o == "Ps" and c == "119": t = re.sub(r"^[\u05D0-\u05EA]\s+[A-Z]+\.\s*", "", t)  # stanza letters (ALEPH...) are headings, not verse text
        if o == "Ps" and v == "1" and f"Ps.{c}" in ot:
            title, t2 = split_title(t, ov.get(key, ""))
            if title is None: report_k["title_fail"].append(key)
            else:
                kt[f"Ps.{c}"] = recase(title, ot[f"Ps.{c}"]); t = t2
        new = recase(t, ov.get(key, ""))
        if new != t: report_k["recased"] += 1
        kv[key] = new
    sm = list(csv.DictReader(open(bsbcsv, encoding="utf-8")))
    vr = open(vref).read().split("\n"); eb = open(ebtxt, encoding="utf-8").read().split("\n")
    ebi = {r: eb[i] for i, r in enumerate(vr)}
    by = {}
    for r in sm: by.setdefault(r["Book"], {}).setdefault(int(r["Chapter"]), {})[int(r["Verse"])] = r["Text"].strip()
    for v in ("kjv", "bsb"): os.makedirs(os.path.join(out, v), exist_ok=True)
    report = {"kjv_missing": [], "bsb_titles": 0}
    for fid, name, osid, smname, usfm in BOOKS:
        chs = by[smname]; kc, bc, ktit, btit = [], [], {}, {}
        for c in sorted(chs):
            nv = max(chs[c]); krow, brow = [], []
            for v in range(1, nv + 1):
                t = chs[c].get(v, "")
                if usfm == "PSA" and v == 1:
                    e = ebi.get(f"PSA {c}:1", "").strip()
                    if e and t != e and t.endswith(" " + e):
                        btit[str(c)] = t[: -len(e)].strip(); t = e; report["bsb_titles"] += 1
                brow.append(t)
                k = kv.get(f"{osid}.{c}.{v}")
                if k is None: report["kjv_missing"].append(f"{osid}.{c}.{v}"); k = ""
                krow.append(k)
            if f"{osid}.{c}" in kt: ktit[str(c)] = kt[f"{osid}.{c}"]
            kc.append(krow); bc.append(brow)
        for v, chapters, tt in (("kjv", kc, ktit), ("bsb", bc, btit)):
            d = {"b": name, "c": chapters}
            if tt: d["t"] = tt
            with open(os.path.join(out, v, fid + ".json"), "w", encoding="utf-8") as f:
                json.dump(d, f, ensure_ascii=False, separators=(",", ":"))
    print(json.dumps({"kjv_missing": report["kjv_missing"][:20], "kjv_missing_n": len(report["kjv_missing"]),
                      "kjv_titles": len(kt), "kjv_recased": report_k["recased"], "kjv_title_fail": report_k["title_fail"],
                      "bsb_titles": report["bsb_titles"]}))

if __name__ == "__main__":
    main(*sys.argv[1:7])
