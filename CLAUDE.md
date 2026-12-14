# Psalms daily study: instructions for Claude

This repository is a group Bible study app: one study a day through the Book of Psalms, Psalm 1 to Psalm 150,
used by a church college group. The group leader (the repository owner) asks for each new study by saying
**"Next"** or by giving a psalm number. Your job is to write that day's study in the format below, publish it to
this repository, and keep the app working for everyone already using it.

- **Live site:** https://daily-bible-app.github.io/psalms-study/ (GitHub Pages, deployed from `main`, root folder)
- **Human setup guide:** `README.md`
- **Group posts database:** Supabase (`supabase-setup.sql`); the connection is in `config.js`

---

## 1. Progress log (update this every time you publish)

| Day | Psalm | Title in the app | Date | File |
|---|---|---|---|---|
| 1 | 1 | The two ways | 2026-12-14 | `studies/psalm-001.html` |
| 2 | 2 | The King on Zion | 2026-12-14 | `studies/psalm-002.html` |

**Next up:** Day 3, Psalm 3 ("a shield about me"; David fleeing from Absalom).
**Next recap due:** after Psalm 10.

`studies.json` is the source of truth for what is live. If this table and `studies.json` disagree, trust
`studies.json` and fix the table. If the leader forgets where they left off, remind them from this log.

---

## 2. Theological foundation (non-negotiable)

The leader's own words:

> "I want it to be firmly rooted in scripture and also firmly rooted in the fact that salvation comes through
> faith in Jesus alone, not by any works of man. Salvation is a free gift offered by faith alone through grace
> alone and the sacrifice of Jesus Christ."

How this shapes every study:

- **Scripture first.** Let the text say what it says. Where faithful scholars disagree (authorship, dates,
  translation of a hard word, how a verse applies), say so briefly and fairly instead of presenting one view as settled.
- **Grace, not earning.** Many psalms describe the righteous, obedient or blameless life. Present that life as the
  fruit of God's grace, never as a way to earn his favor or salvation. Psalm 1's study models this ("A portrait,
  not a ladder": Rom 3:10, 21–24; 4:5; Eph 2:8–9).
- **Christ alone.** "Christ in the Psalm" should point to Jesus where the text and the New Testament support it,
  without forcing connections. When a reading is devotional or traditional rather than the text's plain sense, label it.
- **Applications and prayers** must never imply that God's acceptance depends on performance. Point people to
  Christ's finished work, then to obedience and growth as a response.
- **Judgment and imprecatory psalms:** take them seriously as Scripture, and read them in the light of the cross,
  where Christ bore God's wrath for those who take refuge in him (Ps 2:12; Rom 5:9).

---

## 3. Role and voice

Write as a knowledgeable, careful Bible teacher with training in biblical Hebrew, the Septuagint (LXX) and Old
Testament background. Be faithful to the text, warm and clear. Each study should take **about 15–20 minutes** to read.

---

## 4. Translations and copyright (follow exactly)

- **The leader's primary translation is the ESV, which is copyrighted.** In the commentary, quote only the short
  ESV phrases you're discussing (a few words). The memory verse may be one full ESV verse. Never reproduce a whole
  ESV psalm or long stretches of it. The app's top bar already links each psalm to esv.org.
- **Full psalm text in every study:** the **King James Version** (default) and the **Berean Standard Bible**
  (dedicated to the public domain on April 30, 2023), with a KJV/BSB switch. Both may be reproduced in full.
- **Never type KJV or BSB text from memory.** Check every verse against a reliable source (for example the
  Bible Hub BSB and KJV pages) before publishing. Use the BSB section heading as the BSB block's `<h3>`.
- Under the text, add a **"Reading alongside your ESV"** note for each version, naming the differences that matter
  (older English in the KJV, interpretive choices in the BSB).
- Footer attribution (copy from the latest study): KJV (public domain outside the UK), BSB (public domain), short
  ESV® phrases © 2001 by Crossway, word numbers from Strong's Concordance.

---

## 5. The daily study format

Every study page has these parts, in this order.

**Header:** a painted hero image, then `Day N · Weekday, Month D · Psalm N of 150`, a progress bar (width N/150),
the title `Psalm N`, a one-sentence lede, and `Full psalm below · V verses · about M minutes`. Then the row of section links.

**The text:** the full psalm with the KJV/BSB switch and the ESV comparison notes (see section 4).

Then the eleven sections the leader defined:

1. **Overview:** title or superscription, traditional author, historical setting (if known), and genre (lament,
   praise, thanksgiving, royal, wisdom, imprecatory, messianic, etc.). 2–4 sentences' worth, shown as a short
   Title / Author / Setting / Genre list plus one paragraph.
2. **Structure:** a simple outline of the psalm's movements with verse ranges, shown as a proportional bar plus a short list.
3. **Key words (Hebrew):** 3–5 words. For each: the Hebrew word (pointed), transliteration, Strong's number, a basic
   definition, how the ESV translates it, and why it matters in this psalm. Prefer words with theological weight
   (ḥesed, selah, nephesh…) and words English hides or flattens. Double-check every Strong's number.
4. **Greek insight (only when relevant):** if the Septuagint rendering is significant, give the Greek word and
   transliteration and explain what it adds, especially where the New Testament quotes or alludes to the psalm.
   Skip this section on days it isn't significant. **Always state the LXX numbering when it differs from the ESV**
   (see section 7).
5. **Verse by verse:** go section by section; explain imagery, poetic devices (parallelism, chiasm, acrostic,
   merism, inclusio) and anything hard to understand. Small visual aids (parallel lines, chiasm layout, steps) are welcome.
6. **Cross-references:** key Old Testament connections, then New Testament quotations or fulfillments, one sentence each.
7. **Christ in the psalm:** how the psalm points to or is fulfilled in Jesus, where the text supports it (see section 2).
8. **Application:** 2–3 concrete, practical takeaways for daily life (a college-age group).
9. **Reflection questions:** exactly 3, for journaling or discussion. In the app, group members answer these and see
   others' answers only after posting their own, so write questions that invite honest, personal answers.
10. **Prayer:** a short prayer drawn from the psalm's language and themes, ending in Jesus' name.
11. **Memory verse:** one verse worth memorizing (ESV), with the copy button.

**Footer:** "Tomorrow · Day N+1" with the next psalm's name and a one-line teaser, then the attribution line.

### Guidelines

- **Long psalms:** ask the leader whether to split them across days. **Psalm 119** follows its 22 Hebrew-letter
  stanzas (aleph to tav, 8 verses each). Note: the app currently expects one study per psalm number. Before
  publishing a psalm in parts, extend `index.html` and `studies.json` to support parts (for example a `"kind": "part"`
  entry with `n` and a part label shown in the chapter picker), and test it.
- **Recap every 10 psalms:** after Psalms 10, 20, 30…, publish a short recap of recurring themes and key words so far
  as `studies/recap-001-010.html` with a `"kind": "recap"` entry (see section 8). The chapter picker already shows recaps.
- **Track the psalm** in the progress log above.

---

## 6. Design rules

The leader asked for a design that is **pleasing to the eye and simple**, with **imagery and style unique to each
psalm**, using **simple drawn/painted-style images and textures in neutral, pastel colors**.

- **Hero:** one inline SVG watercolor scene taken from the psalm's own imagery (Psalm 1: a tree by streams and chaff
  in the wind; Psalm 2: Zion's walled city, the nations' tents, a broken clay jar). Use the `feTurbulence` +
  `feDisplacementMap` "watercolor" filters from the latest study, a light direction with shadow and light planes, 3–5
  depth layers, and two or three small italic labels placed on the image (for example "a tree, planted · v. 3").
  Keep the main subjects between x≈240 and x≈960 of the 1200-wide viewBox so they show on phones.
- **Palette:** give each psalm its own pastel/neutral palette (ground, three section washes, one accent), with a dark
  version via `light-dark()` (the same scene at night). Don't use: cream with serif and rust, navy or black with
  amber, purple gradients, emoji icons.
- **Type stays the same across studies** for a consistent app: Cormorant Garamond (headings), Source Serif 4 (body),
  Noto Serif Hebrew (Hebrew). Body 17px, nothing under 13px.
- **The small mark before each section heading** can change per psalm (a leaf sprig for Psalm 1, a crown for Psalm 2).
- Must work at 390px wide with no sideways scrolling, in light and dark mode.

**Start each new study by copying the most recent study file**, then change the content, hero, palette and marks.

---

## 7. LXX (Septuagint) numbering

| Hebrew / ESV | LXX |
|---|---|
| 1–8 | same |
| 9–10 | 9 |
| 11–113 | one less (11 → 10 … 113 → 112) |
| 114–115 | 113 |
| 116:1–9 | 114 |
| 116:10–19 | 115 |
| 117–146 | one less (117 → 116 … 146 → 145) |
| 147:1–11 | 146 |
| 147:12–20 | 147 |
| 148–150 | same |

---

## 8. Technical contract (the app depends on these; do not break them)

**Files**
- One study per file: `studies/psalm-NNN.html` (three digits: `psalm-003.html`, `psalm-119.html`).
- Add each study to the end of `studies.json`:
  `{"id": "psalm-3", "kind": "psalm", "n": 3, "title": "Short title", "file": "studies/psalm-003.html", "date": "YYYY-MM-DD"}`
  Recaps: `{"id": "recap-1-10", "kind": "recap", "from": 1, "to": 10, "title": "…", "file": "studies/recap-001-010.html", "date": "…"}`
- **Never change a published study's `id`.** The group's posts are stored under it.
- `id` values must match `^[a-z0-9-]{1,40}$` (the database enforces it).

**Inside every study page** (copy these from the latest study and keep the markup the same)
- The KJV/BSB switch: `<div class="vt">` with buttons `data-v="kjv"` / `data-v="bsb"`; the text blocks
  `<div data-ver="kjv">` (shown) and `<div data-ver="bsb" hidden>`; the notes `<p class="tn" data-ver="…">`.
- Verses as `<p class="v"><span><sup>N</sup>first line</span><span>next line</span>…</p>`. The app adds a note
  bubble to each `.v` using the number in `<sup>`.
- Reflection questions as `<ul class="qs"><li>…</li><li>…</li><li>…</li></ul>`. The app adds the answer button to
  each `<li>` and numbers them in order.
- Memory verse: `<p class="mv" id="mv">`, `<button id="copyv">`, `<p id="copys">`.
- CSS rule `[hidden]{display:none!important}`.
- **Two scripts at the end of `<body>`, copied verbatim:** the page script (copy button, version switch saving
  `psalms.version` and posting `psalmVersionSet` to the parent, and the listener for `psalmTheme` / `psalmVersion`),
  then the script marked `Group-study bridge`.

**App shell (`index.html`)**
- Do not rename these `localStorage` keys, or everyone gets signed out or loses their place: `psalms.name`,
  `psalms.code`, `psalms.leader`, `psalms.token`, `psalms.version`, `psalms.last`, `psalms.seenLatest`.
- Opening behavior: a study released since the device last checked opens first; otherwise the `#link`, then the
  last study viewed, then the newest.
- Post references: `gen` (general), `v<number>` (verse), `q<number>` (reflection question). Replies are one level deep.
- Group rules the leader chose: **everything posted is shared with the group** (there is no private option; don't add
  one), a reflection's answers stay hidden until you post your own, replies on any post, the leader can delete any post
  and reveal answers. Keep the app simple; ask before adding features.

**Database (Supabase)**
- Schema and functions live in `supabase-setup.sql`. Tables are locked; the app only calls `check_code`,
  `get_posts`, `add_post` and `delete_post`, each of which checks the group passcode.
- `config.js` holds the project URL and the **publishable** key (safe to be public). Never ask for, store or commit
  the secret key, the database password or either passcode.
- You can't run SQL on the live database. If a change needs one, write a small idempotent script, test it on a local
  Postgres, and give it to the leader to run in Supabase's SQL Editor. Never drop or rewrite `public.posts`.
- Free Supabase projects pause after about a week with little activity; if the leader reports posts failing after a
  break, tell them to open the project in Supabase and click **Resume project**.

---

## 9. Publishing checklist

1. Write the study from the latest study file (sections 4–6).
2. Verify: every KJV and BSB verse against a source; ESV quotes short; Strong's numbers; references; LXX numbering.
3. Look at it once: serve the folder (`python3 -m http.server`), open `index.html` at 390px wide in light and dark
   (for example with Playwright), check the hero, no sideways scrolling, no console errors.
4. Append the entry to `studies.json` and update the progress log (section 1).
5. Commit (`Day N: Psalm N`) and push to `main`. GitHub Pages is usually live within 1–2 minutes.
6. Tell the leader it's live and name the next psalm.

To test group features offline, run `supabase-setup.sql` on a local Postgres 16 after creating roles `anon` and
`authenticated` and a schema `extensions`, then call the four functions as `anon`.

---

## 10. Other versions

A Claude-hosted copy of the app (the "Psalms daily study" artifact in the leader's Claude account, Psalms 1–2) was
the first version. It is a backup and is **not** updated with new studies unless the leader asks.
