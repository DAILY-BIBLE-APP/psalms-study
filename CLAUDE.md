# Daily Bible (small-group Bible study hub): instructions for Claude

This repository is **Daily Bible**, a web app that holds **all of a church small group's Bible studies** (the members
are college-age). Each study is a **series** (a book of the Bible, a section of a book, or a topic) made of **sessions** released one at a time.
The first series is **Psalms** (Psalm 1 to 150). **The group meets in a weekly rhythm: a new lesson is posted every
Sunday morning**, and members are encouraged to be in Scripture daily through the week. Group members read each
session, leave notes on verses, answer reflection questions and reply to each other. The site opens on a **home
page** (group name, purpose, schedule, this week's study, recent studies and who joined each), and has a **prayer
request board**.

The group leader (the repository owner) asks for things like:
- **"Next"** or **"Next Psalm"**: write the next session of the current series (or the named series) and publish it.
- **"Start a new study on …"**: set up a new series (see section 6), then write its first session.
- Changes to the app itself.

- **Live site:** https://daily-bible-app.github.io/psalms-study/ (GitHub Pages, deployed from `main`, root folder)
- **Human setup guide:** `README.md`
- **Catalog of series and sessions:** `library.json`
- **Group posts database:** Supabase (`supabase-setup.sql`); the connection is in `config.js`

---

## 1. Progress logs (update the right one every time you publish)

`library.json` is the source of truth for what is live. If a log and `library.json` disagree, trust
`library.json` and fix the log. If the leader forgets where they left off, remind them from these logs.
When "Next" is ambiguous because more than one series is active, ask which one. Right now only Hebrews is active.

### Psalms (`series/psalms/`, status: **paused** after Psalm 2 while Hebrews runs; the leader's choice, 2026-12-15)

Lessons 1–2 were posted together on Monday, December 14, 2026, before the weekly rhythm began. From Psalm 3 on,
each lesson's `date` is the Sunday it is posted.

| Day | Psalm | Title in the app | Date | File |
|---|---|---|---|---|
| 1 | 1 | The two ways | 2026-12-14 | `series/psalms/psalm-001.html` |
| 2 | 2 | The King on Zion | 2026-12-14 | `series/psalms/psalm-002.html` |

**Next up when Psalms resumes:** Lesson 3, Psalm 3 ("a shield about me"; David fleeing from Absalom), on a Sunday the
leader chooses. Its footer already promises it as "Next Sunday" from Psalm 2; that line can stay.
**Next recap due:** after Psalm 10.

### Hebrews (`series/hebrews/`, status: active, one chapter per week, posted Sunday morning)

Lesson 1 went up on Tuesday, December 15, 2026, the day the leader asked to start; from Lesson 2 on, each lesson's
`date` is its Sunday. The whole 13-week plan (titles, big ideas, movements, Greek words, Old Testament quotations,
daily readings, memory verses, picture ideas, how to handle the hard passages) is in the leader's doc **Hebrews lesson
map** (https://claude.ai/artifact/JaDo6xXwzFV9ABMyexKmgb). Read it with the Claude Docs tools before writing each
lesson, and follow it unless the leader has changed it there.

| Week | Chapter | Title in the app | Date | File |
|---|---|---|---|---|
| 1 | Hebrews 1 | The radiant Son | 2026-12-15 | `series/hebrews/hebrews-001.html` (animation: "Seven things about the Son") |
| 2 | Hebrews 2 | Our pioneer and brother | 2026-12-20 | `series/hebrews/hebrews-002.html` (animation: "Crowned again", Psalm 8's story) |

**Schedule:** Hebrews 2 on Dec 20 · 3 on Dec 27 · 4 on Jan 3, 2027 · 5 on Jan 10 · 6 on Jan 17 · 7 on Jan 24 ·
8 on Jan 31 · 9 on Feb 7 · 10 on Feb 14 · 11 on Feb 21 · 12 on Feb 28 · 13 on Mar 7.
**Next up:** Lesson 3, Hebrews 3 ("Greater than Moses"), for **Sunday, December 27, 2026**.

**Format for Hebrews** (the leader previewed Lesson 1 and approved it, 2026-12-15). The session format (section 5)
with these changes; start each new lesson from the latest Hebrews lesson:
- Longer: the meta line reads `Full chapter below · V verses · about M minutes, plus a short reading each day` (about
  35 minutes of reading in the lesson itself).
- **Six study extras** (the leader asked, 2026-12-18), in this order among the sections, all styled by the `Study
  extras` style block (copy it from the latest lesson):
  - **Listen** to the chapter: `<div class="la"></div>` right after the KJV/BSB switch, filled in by
    `python3 tools/read-chapter.py <lesson.html>`, which records the page's own KJV and BSB text in the animation
    voice (af_heart, 0.95) to `series/<series>/audio/<lesson>-kjv.mp3` / `-bsb.mp3` with each verse's start time.
    The script marked `Chapter audio` (master copy `tools/chapter-audio.js`) gives the play button, lights up the
    verse being read, follows the KJV/BSB switch at the same verse, shows a small bar at the bottom while you read on,
    and pauses the animation (and the animation pauses it). Older KJV words the voice says wrongly are respelled in
    the tool's `RESPELL`.
  - **Hebrews so far** (id `sofar`, after Overview): a trail with one line per chapter reached (the current one
    marked "this week", earlier ones linking to their lesson with `href="../../#hebrews-N" target="_parent"`),
    then "Still ahead": the remaining chapters' titles and Sundays from the lesson map (`class="ahead noref"` so
    "Chapter 3" isn't read as a verse reference). Each new lesson adds its own line; earlier lessons stay as they were.
  - **Background** (id `background`, after Old Testament background): one explainer (`div.bgx`) on the history or
    customs behind the chapter, with a small labeled diagram (`figure.dg`, inline svg in the lesson's palette, labels
    at least 23 units in a ≤640-wide viewBox so they stay 13px or more on phones). Hebrews 1: sitting at the right
    hand; Hebrews 2: the high priest and the Day of Atonement.
  - **Voices from church history** (id `voices`, after Christ in the chapter): two short quotations from older
    Christian writers and one hymn, all public domain (before 1929), each in a `div.vq` with author, dates, work
    and translation, plus a line on how it connects to the chapter. **Check every quotation and hymn stanza
    word for word against a source** (New Advent, CCEL, Hymnary.org); never quote from memory.
  - **A hard question** (id `hard`, after Voices): one honest question the chapter raises, in four parts
    (`div.hp`: why people ask, the answers faithful Christians give named fairly, what the text says, why it matters),
    landing on grace (section 2).
  - **Group night** (id `group`, after Reflect): a plan for meeting in person, about 75 minutes: warm-up question,
    hear the chapter (Listen or read aloud), four discussion questions (different from the reflection questions),
    the hard question, prayer, and before next Sunday. Heading comment box only.
- **Through the week** (section id `week`) right after the section links: Sun–Sat, one reading per day (parts of the
  chapter midweek, the Old Testament passages it quotes, a cross-reference pairing, then Saturday's reflection, prayer
  and memory verse), each with a one-line prompt in italics.
- In the text, Old Testament quotations go on their own indented lines (`<span>` lines; `class="v q"` for a verse that
  is all quotation, `class="ni"` for a connecting phrase that shouldn't indent).
- **Key words (Greek):** 4–5 words. The second-language section is **Old Testament background** (id `ot`): a numbered
  list of every Old Testament quotation in the chapter with its LXX number, then short notes where the Greek Old
  Testament reads differently from the Hebrew.
- **Better than** (id `better`) after Verse by verse: 13 pills for the 13 uses of "better" (1:4; 6:9; 7:7, 19, 22;
  8:6 twice; 9:23; 10:34; 11:16, 35, 40; 12:24), the ones reached so far filled. Chapters 2–5 and 13 add none: keep
  the tracker with one line pointing to where the next one comes. Every pill can be tapped (the leader asked,
  2026-12-18) to read that verse in the member's KJV/BSB choice, with its note once the series has reached it, or
  the lesson it comes in if not; tapping it again brings back this week's note. That comes from the script marked
  `Better tracker` (master copy `tools/better.js`, which holds the 13 titles, lessons and notes): when a lesson
  reaches a "better", add its note there and paste the file into every Hebrews lesson.
- Header: `Lesson N · Sunday, Month D · Chapter N of 13`, title `Hebrews N`. In `library.json`: id `hebrews-<n>`,
  `label: "Hebrews N"`, file `series/hebrews/hebrews-NNN.html`.
- Each lesson has a narrated animation (section 5, "Lesson animation"); the lesson map's picture ideas are a good
  starting point for its scene.
- Warning passages (2:1–4; 3:7–4:13; 5:11–6:12; 10:26–39; 12:14–29): as the lesson map's "Handling the hard
  passages" says: full weight, the main readings named briefly and fairly, then land on the promises Hebrews sets
  beside each warning.

<!-- Add a "### <Series title>" log here for each new series, with the same columns adapted to it. -->

---

## 2. Theological foundation (non-negotiable, for every series)

The leader's own words:

> "A scriptural study firmly rooted in scripture and firmly rooted in the fact that salvation comes through
> faith in Jesus alone, not by any works of man. Salvation is a guaranteed free gift offered by grace alone
> through faith alone in Christ alone."

How this shapes every study:

- **Scripture first.** Let the text say what it says. Where faithful scholars disagree (authorship, dates,
  translation of a hard word, how a verse applies), say so briefly and fairly instead of presenting one view as settled.
- **Grace, not earning.** When a passage describes the righteous, obedient or blameless life, or gives commands,
  present that life as the fruit of God's grace, never as a way to earn his favor or salvation. Psalm 1's study
  models this ("A portrait, not a ladder": Rom 3:10, 21–24; 4:5; Eph 2:8–9).
- **Christ alone.** The "Christ in the passage" section should point to Jesus where the text and the New Testament
  support it, without forcing connections. When a reading is devotional or traditional rather than the text's plain
  sense, label it.
- **Applications and prayers** must never imply that God's acceptance depends on performance. Point people to
  Christ's finished work, then to obedience and growth as a response.
- **Judgment, warning and imprecatory passages:** take them seriously as Scripture, and read them in the light of the
  cross, where Christ bore God's wrath for those who take refuge in him (Ps 2:12; Rom 5:9).
- **Topical studies** stay anchored in specific passages read in context, not proof-texts.

---

## 3. Role and voice

Write as a knowledgeable, careful Bible teacher with training in biblical Hebrew and Greek, the Septuagint (LXX)
and the Bible's historical background. Be faithful to the text, warm and clear, for a college-age group. Each
session should take **about 15–20 minutes** to read unless the series says otherwise.

---

## 4. Translations and copyright (follow exactly)

- **The leader's primary translation is the ESV, which is copyrighted.** In the commentary, quote only the short
  ESV phrases you're discussing (a few words). The memory verse may be one full ESV verse. Never reproduce a whole
  ESV chapter or long stretches of it. Give each session an `esv` reference so the top bar links to esv.org.
- **Full text of the session's passage:** the **King James Version** (default) and the **Berean Standard Bible**
  (dedicated to the public domain on April 30, 2023), with a KJV/BSB switch. Both may be reproduced in full.
- **Never type KJV or BSB text from memory.** Check every verse against a reliable source (for example the
  Bible Hub BSB and KJV pages) before publishing. Use the BSB section heading as the BSB block's `<h3>`.
- Under the text, add a **"Reading alongside your ESV"** note for each version, naming the differences that matter
  (older English in the KJV, interpretive choices in the BSB).
- Footer attribution (copy from the latest session): KJV (public domain outside the UK), BSB (public domain), short
  ESV® phrases © 2001 by Crossway, word numbers from Strong's Concordance.

---

## 5. The session format

This is the format the leader defined for Psalms. **Every series uses it unless the leader asks for changes**;
adapt the wording of section names to the passage ("Christ in the passage", "Key words (Greek)").

**Header:** a painted hero image, then `Lesson N · Sunday, Month D · <Unit> N of <Total>` (Psalm 1 and 2 say `Day N`
from before the weekly rhythm; `Week N` / `Session N` for series without a fixed length), a progress bar when the series has a fixed length, the title (`Psalm N`,
`John 3`, `Week 2`…), a one-sentence lede, and `Full passage below · V verses · about M minutes`. Then the row of
section links.

**The text:** the full passage with the KJV/BSB switch and the ESV comparison notes (see section 4).

Then the eleven sections:

1. **Overview:** title or superscription (if any), traditional author, historical setting (if known), and genre or
   literary type. 2–4 sentences' worth, shown as a short list plus one paragraph.
2. **Structure:** a simple outline of the passage's movements with verse ranges, shown as a proportional bar plus a short list.
3. **Key words:** 3–5 words in the original language: **Hebrew** for Old Testament passages, **Greek** for New
   Testament ones. For each: the word, transliteration, Strong's number (H… or G…), a basic definition, how the ESV
   translates it, and why it matters here. Prefer words with theological weight and words English hides or
   flattens. Double-check every Strong's number.
4. **Second-language insight (only when relevant):** for an Old Testament passage, the **Septuagint (LXX)**
   rendering, especially where the New Testament quotes or alludes to it; for a New Testament passage, the
   **Old Testament background** (quotations, allusions, the Hebrew behind a Greek term). Skip it on days it isn't
   significant. For Psalms, **always state the LXX numbering when it differs** (see section 8).
5. **Verse by verse:** go section by section; explain imagery, poetic or rhetorical devices (parallelism, chiasm,
   acrostic, merism, inclusio) and anything hard to understand. Small visual aids are welcome.
6. **Cross-references:** key Old Testament connections, then New Testament quotations or fulfillments, one sentence each.
7. **Christ in the passage:** how it points to or is fulfilled in Jesus, where the text supports it (see section 2).
8. **Application:** 2–3 concrete, practical takeaways for daily life (a college-age group).
9. **Reflection questions:** exactly 3, for journaling or discussion. In the app, members answer these and see
   others' answers only after posting their own, so write questions that invite honest, personal answers.
10. **Prayer:** a short prayer drawn from the passage's language and themes, ending in Jesus' name.
11. **Memory verse:** one verse worth memorizing (ESV), with the copy button.

**Footer:** "Next Sunday · <next session>" with a one-line teaser, then the attribution line. Everything on a session
page is read by the whole group: never put instructions meant for the leader (like "say Next") in it.

**Topical series:** each session centers on one main passage (that passage gets the full KJV/BSB text, verse
bubbles and verse-by-verse notes). Other passages for the topic go in Cross-references or as short quoted phrases
in the commentary; don't give them `.v` verse markup (see section 9).

**Lesson animation** (the leader asked, 2026-12-15, and approved the Hebrews 1 sample): every new lesson gets one
short narrated animation, about 3 minutes, set in Verse by verse beside the passage's central idea (Hebrews 1: under
"Who the Son is", above the list of seven). What the leader chose:
- **Content:** walk through the passage's key ideas one at a time. Each idea opens with its line of Scripture, then
  2–3 sentences explaining it, drawn from the lesson itself (key words, cross-references), in plain words for the
  group. **Don't number the ideas**; just move from one to the next. A short intro sets the scene and a short
  closing ties it together. Section 2 governs every word: grace, not earning; Christ alone.
- **A fresh angle each week** (the leader asked, 2026-12-18): the animation doesn't have to follow the verses in
  order. It can trace a theme of the passage through Scripture (Hebrews 2: Psalm 8's crown, given in the garden,
  lost to thorns and death, won back by the pioneer and shared with his family), as long as each idea still opens
  with a verse.
- **Movement** (the leader asked, 2026-12-18): keep the eye busy. Key words and short phrases appear on screen as
  moving text (assembling from stars, rising letter by letter, stamping in, typing out, bursting apart, written
  along a path), the camera travels and zooms, and small things move all the time (stars, birds, sparks, breaking
  chains). The on-screen words add to the captions (a Greek word, a two-word summary); they don't repeat them.
- **Scripture in the narration and captions is quoted from the BSB only** (public domain), never the ESV. Check
  every quotation against `bible/bsb/<book>.json`.
- **Voice:** the female voice `af_heart` of the open-source Kokoro model, speed 0.95 (the leader preferred it as
  the most human; one voice, no switcher). Respell words it mispronounces in the line's `say` (charaktēr →
  `kahrahk-tair`); check with `Kokoro(...).tokenizer.phonemize(word, "en-us")`. Captions keep the real spelling.
- **Captions** show each idea's title above the sentence being spoken, so the animation works with the sound off.
- **Picture:** the same watercolor style and pastel palette as the lesson's hero, with a night version for dark mode.
  Jesus is shown symbolically (light, a crown, a throne), never as a drawn face. Each idea has something on screen
  that lights up when its narration starts and can be tapped to jump there, and one small visual touch while it is
  explained (Hebrews 1: stars at "made the universe", a seal pressing at "exact representation").
- **Music:** a gentle original bed composed in code (tools below): a chord per idea, a soft chime as each idea
  begins, scattered quiet notes under the explanations, a full resolve at the climax, kept well under the voice.

How to make one (allow time: recording 30-odd lines takes several minutes on this machine):
1. Write the script file `tools/anim/<lesson>.json` from `tools/anim/hebrews-001.json`: section `titles`, `lines`
   (`sec`, `text` = caption, optional `say`) and the `music` plan (chords per section in the passage's mood).
2. Install the voice once per session: `pip install --break-system-packages kokoro-onnx soundfile`, and download
   `kokoro-v1.0.int8.onnx` and `voices-v1.0.bin` from
   https://github.com/thewh1teagle/kokoro-onnx/releases/tag/model-files-v1.0 into `/tmp/tts` (don't commit them).
3. `python3 tools/anim/voice.py tools/anim/<lesson>.json /tmp/anim-<lesson>` records each line and writes
   `timeline.json`; `python3 tools/anim/score.py tools/anim/<lesson>.json /tmp/anim-<lesson>
   series/<series>/anim/<lesson>.mp3` composes the music and mixes the MP3 (mono 96 kbps, about 0.75 MB a minute;
   MP3 is the audio format the artifact host accepts, so previews work too).
4. Build the scene from the latest lesson's block (its `<style>`, `<figure class="anim">` and scene `<script>`), and
   paste the timeline's cues, line lengths, sections, titles and total into the scene script. Two kinds so far:
   a still svg picture whose parts light up (Hebrews 1), or a moving **canvas** scene (Hebrews 2): a watercolor
   landscape painted once into a few layers per theme and size, moved by a camera with parallax, with the lights,
   moving words and particles drawn fresh each frame and the tap targets in an svg overlay (`svg.an-way`). Use the
   canvas for anything that moves a lot: live svg watercolor filters repaint every frame once things move, which is
   slow on phones. Keep the rules in section 9 ("Lesson animation"). Paste `tools/anim-player.js` as the page's
   last script. Sound touches that land with the picture (a thud as a word stamps in, a sparkle as chains break)
   go in the script file's `music.fx`, placed on a line of the narration (see `tools/anim/score.py`).
5. Check it like a lesson (section 10) plus: frames at the busiest moments at 390px in light and dark (call
   `lessonScene.render(t, false)` in Playwright), no label overlapping a medallion or another label, moving words
   clear of the tap targets, `render(t, true)` (reduced motion) without errors at every second, and real
   playback inside the app (play, tap to jump, pause, end). Serve with `python3 -m RangeHTTPServer` (`pip install
   rangehttpserver`): the plain `http.server` can't seek in audio. You can't hear it: ask the leader to listen for
   mispronounced words.
6. Optionally show the leader a preview artifact first (the Hebrews 1 sample was "Hebrews 1 animation preview").

---

## 6. Starting a new series

When the leader asks for a new study:

1. **Ask what you need** (in one short message, with suggestions): the book or topic and its scope, how many
   sessions and how often (daily, weekly), the start date, and any changes to the session format. If the leader
   already said, don't ask again.
2. **Choose identifiers**, which can never change once published:
   - series `id`: short, lowercase, letters/digits/hyphens (`john`, `prayer`, `romans-1-8`)
   - session `id`s: `<prefix>-<n>` and unique across the whole library (`john-3`, `prayer-1`). Psalms keeps `psalm-<n>`.
3. **Add the series to `library.json`** (schema in section 9) and create its folder `series/<id>/`.
4. **Add a progress log** for it in section 1 and record any format changes the leader asked for right under that log.
5. Write the first session from the most recent session file of any series, then publish (section 10).

---

## 7. Design rules

The leader asked for a design that is **pleasing to the eye and simple**, with **imagery and style unique to each
session's text**, using **simple drawn/painted-style images and textures in neutral, pastel colors**.

- **Hero:** one inline SVG watercolor scene taken from the passage's own imagery (Psalm 1: a tree by streams and
  chaff in the wind; Psalm 2: Zion's walled city, the nations' tents, a broken clay jar). Use the `feTurbulence` +
  `feDisplacementMap` "watercolor" filters from an existing session, a light direction with shadow and light
  planes, 3–5 depth layers, and two or three small italic labels placed on the image (for example "a tree,
  planted · v. 3"). Keep the main subjects between x≈240 and x≈960 of the 1200-wide viewBox so they show on phones.
- **Palette:** give each session its own pastel/neutral palette (ground, three section washes, one accent), with a
  dark version via `light-dark()` (the same scene at night). Don't use: cream with serif and rust, navy or black
  with amber, purple gradients, emoji icons.
- **Each series** also has a pastel `color` in `library.json` for its badge in the menu.
- **Type stays the same everywhere** for a consistent app: Cormorant Garamond (headings), Source Serif 4 (body),
  Noto Serif Hebrew (Hebrew). Body 17px, nothing under 13px.
- **The small mark before each section heading** can change per session (a leaf sprig for Psalm 1, a crown for Psalm 2).
- **Edges:** cards, panels and dialogs have a soft 1px rim so elements stand apart, especially in dark mode (the
  leader uses dark mode and asked for this; keep it subtle). Session pages get it from the small `--rim` style block
  just before `</head>` (copy it from the latest session; `--edge` there is the wavy section mask, a different thing).
  The app shell uses `var(--rim)` for the same purpose; its dark `--line` is `#46544b`.
- Must work at 390px wide with no sideways scrolling, in light and dark mode.

---

## 8. Psalms series specifics

- **Long psalms:** ask the leader whether to split them across days. **Psalm 119** follows its 22 Hebrew-letter
  stanzas (aleph to tav, 8 verses each). Give each part its own session entry with `n: 119`, a unique `id`
  (`psalm-119-aleph`…) and a `label` (`Psalm 119 · Aleph`); the Psalms grid shows one number per psalm, so check
  the picker still lets members reach every part, and extend it if not.
- **Recap every 10 psalms:** after Psalms 10, 20, 30…, publish a short recap of recurring themes and key words so far
  as `series/psalms/recap-001-010.html` with a recap entry (section 9). The picker shows recaps under each book.
- **LXX (Septuagint) numbering:**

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

## 9. Technical contract (the app depends on these; do not break them)

**`library.json`**
```json
{
  "name": "Daily Bible",
  "home": {
    "tagline": "A small group growing in God’s Word together",
    "schedule": "A new lesson every Sunday morning",
    "releaseDay": 0,
    "about": ["paragraph", "paragraph"],
    "verse": {"text": "“Let the word of Christ dwell in you richly…”", "ref": "Colossians 3:16 (ESV)"}
  },
  "series": [
    {
      "id": "psalms", "title": "Psalms", "subtitle": "One psalm a day, Psalm 1 to Psalm 150",
      "unit": "Psalm", "total": 150, "color": "#b8cdaa", "short": "Ps",
      "groups": [{"label": "Book 1", "from": 1, "to": 41}],
      "items": [
        {"id": "psalm-2", "n": 2, "title": "The King on Zion", "file": "series/psalms/psalm-002.html",
         "date": "2026-12-14", "esv": "Psalm 2"},
        {"id": "recap-1-10", "kind": "recap", "from": 1, "to": 10, "title": "…",
         "file": "series/psalms/recap-001-010.html", "date": "…"}
      ]
    }
  ]
}
```
- `name`: the app's name (home page title, top bar, menu title, browser tab). The leader named it **Daily Bible**
  (2026-12-14).
- `home`: the home page's text. `releaseDay` is the weekday lessons appear (0 = Sunday … 6 = Saturday); the home
  page shows the next one ("Next lesson: Sunday, December 20"), skipping today if today's lesson is already out.
  The purpose paragraphs came from the leader's own description; change them only when the leader asks. On pages
  the group sees, describe it as a **small group**: the leader asked not to say "college" there.
- Series fields: `id` and `title` are required. `unit` is the session noun (`Psalm`, `Chapter`, `Week`, `Session`;
  default `Session`). `total` (optional) gives the series a fixed length: its picker becomes a numbered grid with a
  progress bar, split by optional `groups`; without `total` the picker is a dated list. `color` is a `#hex` pastel
  for the menu badge; `short` (optional) overrides the badge's two letters.
- Session fields: `id`, `file` required; `n` (number), `title`, `date` (`YYYY-MM-DD`, the release date), `esv`
  (passage for the ESV link, like `Psalm 2` or `John 3:1-21`), optional `label` to override `<unit> <n>`.
  Recaps use `"kind": "recap"` with `from` / `to`.
- **Append sessions in reading order.** Prev/next arrows move within a series in that order.
- **Never change or reuse a published session `id`.** The group's posts are stored under it.
- `id` values must match `^[a-z0-9-]{1,40}$` (the database enforces it) and be unique across all series.
- Files: `series/<series-id>/<prefix>-NNN.html` (three digits).

**Inside every session page** (copy these from an existing session and keep the markup the same)
- The KJV/BSB switch: `<div class="vt">` with buttons `data-v="kjv"` / `data-v="bsb"`; the text blocks
  `<div data-ver="kjv">` (shown) and `<div data-ver="bsb" hidden>`; the notes `<p class="tn" data-ver="…">`.
- Verses of the main passage as `<p class="v"><span><sup>N</sup>first line</span><span>next line</span>…</p>`.
  The app adds a note bubble to each `.v` using the number in `<sup>`, so only one passage per session may use `.v`.
- Reflection questions as `<ul class="qs"><li>…</li><li>…</li><li>…</li></ul>`. The app adds the answer button to
  each `<li>` and numbers them in order.
- Memory verse: `<p class="mv" id="mv">`, `<button id="copyv">`, `<p id="copys">`.
- CSS rule `[hidden]{display:none!important}`.
- **Four scripts at the end of `<body>`, copied verbatim:** the page script (copy button, version switch saving
  `psalms.version` and posting `psalmVersionSet` to the parent, and the listener for `psalmTheme` / `psalmVersion`),
  then the script marked `Group-study bridge`, then the script marked `Verse references` (master copy
  `tools/verse-refs.js`), then the script marked `Section bar` (master copy `tools/section-bar.js`), in a lesson with a
  Listen button the script marked `Chapter audio` (master copy `tools/chapter-audio.js`), in a Hebrews lesson the
  script marked `Better tracker` (master copy `tools/better.js`), and in a lesson with an animation, last, the
  script marked `Animation player` (master copy `tools/anim-player.js`). For the
  master-copy scripts, edit the master file and paste it into every session page so all copies stay identical.
- **Lesson animation** (see section 5): `<figure class="anim" data-audio="anim/<lesson>.mp3" data-title="…"
  data-sub="<passage> · <length> · with narration">` holding `<div class="an-stage">` around the scene's svg or canvas (a canvas scene puts its tap targets in an svg
  overlay, `svg.an-way`), and a
  `<figcaption>` credit line (BSB, Kokoro voice, music composed for the lesson, "Tap any … to jump to it"). Right
  after it, the scene script sets `window.lessonScene = {total, cues: [[section, start, caption]], titles: {section:
  title}, render(t, still), targets: [[element, seconds]]}`; `render` draws the frame for time `t` from nothing but
  `t` (so seeking works) and skips flicker and bursts when `still` (reduced motion). The player adds the play cover,
  captions, controls and an `<audio preload="none">` (nothing downloads until someone presses play), uses the audio
  as the clock, and pauses when the animation is scrolled out of sight. Scene styles are scoped under `.anim`, svg
  ids start `an-`, player classes start `an-`, so lesson styles can't reach them (the structure bar's `.bar span`
  once did). Audio files live in `series/<series>/anim/`; the script files that made them in `tools/anim/`.
- **Section bar** (the leader asked, 2026-12-15: always visible): the row of section links (`<nav class="toc">`, one
  `<a href="#<section id>">` per section) stays pinned at the top of the lesson on every screen size (52px tall on
  phones), highlights the section being read once it is pinned (`aria-current`, a soft wash of the lesson's `--acc`),
  slides sideways to keep that link in view (not while the reader is swiping the row), and sets `scroll-padding-top`
  so a tapped link lands its heading just below the row. On touch screens the hover color is turned off so a tapped
  link doesn't stay lit. The verse-reference bubble already keeps clear of the pinned row.
- **Verse references** (the leader asked, 2026-12-15): every Bible reference in a lesson is tappable and opens a
  floating bubble with the verse in the version the member has chosen (KJV/BSB), an × to close (also Esc, a tap
  outside, or tapping the reference again; the page never moves) and a "Read in ESV" link. Verses of the lesson's own
  passage come from the page's `.v` text; everything else from `bible/kjv/<book>.json` and `bible/bsb/<book>.json`
  (one file per book, built by `tools/build-bible.py`; see its header for the sources and how the KJV wording was
  matched to Bible Hub). The script finds references in every `section[id]` except `memorize` (not in `h1`, `h2`,
  links, buttons, the structure bar `[role=img]`, the Hebrews `.dots` tracker, `.bk`, the animation `.anim`, the
  Listen player `.la`, anything marked `.noref` or the verse text itself), and
  reads the lesson's passage from the `h1` (`Hebrews 1`, `Psalm 2`; for a topical title it uses the `.bk` line). So
  write references the way the lessons already do and they work with no markup:
  - full references with a book name or common abbreviation: `Romans 8:17`, `Rom 8:17`, `2 Sam 7:14`, `1 John 1:9`,
    whole chapters (`Psalm 110`, `Psalms 9–10`, `Psalms 19 and 119`), chains that carry the book forward
    (`Rom 3:10, 21–24; 4:5; Eph 2:8–9`), en dash for ranges, `a`/`b` for half verses (`v. 5a`);
  - the lesson's own passage: `v. 3`, `vv. 1, 4–6`, `verse 3`, `Verses 10–12`;
  - a bare `chapter:verse` means the lesson's own book (`2:1–4` in Hebrews, `1:6` in Psalms);
  - put **`LXX` directly before Septuagint numbers** (`LXX Psalm 103`) so they are not linked to the English psalm;
  - the lesson's own whole chapter (`Hebrews 1` in Hebrews 1) and verses past its end are not linked; books outside
    the 66 (`Wis 7:26`) are skipped.
  After writing a lesson, list its links (serve the folder, open the page, read each `.xref`'s text and
  `aria-label`) and fix any wording the finder reads wrongly.

**App shell (`index.html`)**
- Do not rename these `localStorage` keys, or everyone gets signed out or loses their place: `psalms.name`,
  `psalms.code`, `psalms.leader`, `psalms.token`, `psalms.version`, `psalms.last`, `psalms.lastBy`,
  `psalms.seenLatest`. (The `psalms.` prefix and `window.PSALMS_CONFIG` are historical; keep them.)
- Opening behavior: the **home page** (`#home` or no link), unless the link names a session (`#psalm-2`), which opens
  directly. The home page features "This week's study" = the most recently released session in any series (latest
  `date`; ties go to the one listed last), marked **New** until this device opens it (`psalms.seenLatest`), offers
  "Pick up where you left off" (`psalms.last`), and lists up to six recent sessions with publish dates (with the
  "All studies" button under them). On phones, the bar's centered title on the home page and prayer board appears only
  after the page's own big heading scrolls away. The home banner (open Bible, oil lamp, three mugs) keeps the Bible,
  lamp and mugs apart, inside x≈270–940 so phones show all of it. The home and prayer board banners have **no text
  labels** (the leader asked; the prayer board's verse is printed in full under its heading). The ≡ menu
  has Home, Group members, Prayer requests and the list of series; each series reopens where the device left off.
- **Home Screen icon** (the leader chose it 2026-12-15): an open Bible with a warm leather cover in lamplight on dusk
  blue. `manifest.webmanifest` (name and short name "Daily Bible", `display: standalone`, start and scope `./`) and
  the `<head>` links in `index.html` (apple-touch-icon, favicon, theme colors for light and dark). The files are in
  `icons/`: `icon-source.svg` is the master; regenerate every PNG from it (apple-touch-icon 180, icon-192,
  icon-512, icon-maskable-512 with the subject inside the middle 80%, favicon-32) if it changes. On iPhone, the
  Home Screen app keeps its own storage, so a member joins once more (name and passcode) the first time they open it
  from the icon; their posts are unaffected. The home page ends with an **"Add Daily Bible to your Home Screen"** tip
  (the leader asked, 2026-12-15): iPhone (Safari, the ••• → Share route of iOS 26 plus the older Share button) and
  Android (Chrome ⋮ → Add to home screen → Install) steps, Android first on Android phones, the iPhone rejoin note
  only when group features are on, and the whole tip hidden when the app is opened from the icon. If a phone maker
  moves these buttons, update the steps.
- **Who joined each study:** when a signed-in member opens a session, the app records it (`mark_visit`); the home
  page shows "Jordan, Sam and 3 others joined this study" under each study (`get_visitors`; names from the members
  list, removed people left out). Hidden until the database has update 2. The join form tells people their name
  appears on the studies they open.
- **Prayer requests** (`#prayer`, ≡ menu, and a preview on the home page): pastel paper notes taped to a board.
  Members post requests and reply to them (one level, in a small reply dialog). The poster can delete their own
  request or reply (same device); the leader can delete any. Requests and their replies expire **7 days** after the
  request was posted (hidden by `list_prayers`, purged by `add_prayer`); each note's date line shows "expires in N
  days". The board refreshes every 30 seconds while open. Hidden until the database has update 3.
  **"I'm praying"**: a heart button with a count on each request (`set_praying` turns it on or off, `list_praying`
  returns each request's count, names and whether you're praying). People count once per name across their devices,
  and removed people aren't counted. The poster sees "N people praying for you" instead of a button (nothing while
  it's 0); the home page preview adds "· N praying". Counts only for now: `list_praying` also returns the names, if
  the leader ever wants to show who is praying. Hidden until the database has update 4.
- **Thumbs-up on comments** (the leader asked, 2026-12-18: a thumbs-up only, no other reactions): every post and reply
  in the discussion dialog (comments, verse notes, section and idea comments, reflection answers once unlocked) has a
  thumbs-up button at the left of its Reply row, with a count. Tap to give one, tap again to take it back
  (`set_like`); the counts load with the posts while the dialog is open (`list_likes` for the lesson: each post's
  count, names and whether you gave one). One per name across devices, removed people aren't counted, and your own
  posts (same device or same name) show only the count, with no button (nothing while it's 0). Counts only for now:
  `list_likes` also returns the names. Hidden until the database has update 6. The prayer board keeps its own
  "I'm praying" button instead.
- Post references: `gen` (general), `v<number>` (verse), `q<number>` (reflection question), `s-<section id>` (a
  section of the lesson, such as `s-overview`). Replies are one level deep.
- **Section comments:** the bridge script puts a comment bubble after every section heading (`<section id="…">` with an
  `h2`), except `text` (it has verse bubbles) and `reflect` (it has the answer buttons), and posts
  `psalmSections` (each section's id and title) to the app, which labels those threads ("Overview · Hebrews 1") and
  counts them. So every section of a session page is a `<section id>` with an `h2`, ids match `^[a-z0-9-]{1,30}$`, and
  a published section's id never changes: its comments are stored under it.
- **Idea comments** (the leader asked, 2026-12-15: "one box per idea", open comments, not answer-first): every element
  inside a section with `data-c="<name>"` gets its own comment box at the end of its last `p`/`dd`/`.p`, stored as
  `s-<name>` (no database change: the `s-` format already allows it) and labeled "<h2 title> · <data-ct>" (for
  example "Key words (Greek) · klēronomos · Hebrews 1"). The section-heading boxes stay for general thoughts. Ideas
  are: each Through the week day, each key word card, each Greek or Old Testament note, each Verse by verse paragraph
  (not captions or diagrams), each Christ point, each Application takeaway, each Background explainer, each Voices
  quotation or hymn and each part of A hard question; Overview, Hebrews so far, Structure, Cross-references, Group
  night and Prayer keep only the heading box. `tools/tag-ideas.py <lesson.html>` adds the attributes and prints the list;
  names come from the content (`greek-kleronomos`, `week-monday`, `verses-the-sons-name-5`), are at most 30 characters,
  never repeat a section id, and **never change once published** (the group's comments are stored under them). The
  app accepts up to 200 section and idea names per lesson.
- Group rules the leader chose: **everything posted is shared with the group** (there is no private option; don't add
  one), a reflection's answers stay hidden until you post your own, replies on any post, the leader can delete any post
  and reveal answers. Keep the app simple; ask before adding features.
- **Group members** (≡ menu → Group members): everyone sees the names of people who have joined, one entry per name,
  with "You" and "Group leader" tags. Only the leader also sees each name's device count and last activity, and gets
  **Remove** / **Restore**. Removing blocks every device that has used that name (and any new device that joins with
  it) from reading and posting; past posts stay. It is not airtight: someone who knows the group passcode can rejoin
  under a new name, so the airtight step is changing the group passcode. The list stays hidden until the database has
  the members update (the app checks whether `hello` exists).

**Database (Supabase)**
- Schema and functions live in `supabase-setup.sql` (the full, current setup for a new database). Tables
  (`posts`, `members`, `visits`, `prayers`, `praying`, `likes`, `settings`) are locked; the app only calls `check_code`, `hello`,
  `get_posts`, `add_post`, `delete_post`, `list_members`, `set_removed`, `mark_visit`, `get_visitors`,
  `list_prayers`, `add_prayer`, `delete_prayer`, `list_praying`, `set_praying`, `list_likes` and `set_like`, each of which checks the group passcode (and `set_removed` the
  leader passcode). Devices marked removed in `members` are refused with `removed`. The column `posts.psalm` holds
  the **session id** for every series (the name is historical).
- **Database updates** for the live database are separate scripts the leader runs once, in order. Keep
  `supabase-setup.sql` equal to "original setup + every update" so new installs need only that file.

  | Update | Script | Run on the live database? |
  |---|---|---|
  | 1. Group members list and removal | `supabase-update-members.sql` | Yes, run by the leader on 2026-12-14. |
  | 2. Who joined each study (home page) | `supabase-update-visits.sql` | Yes, run by the leader on 2026-12-14. |
  | 3. Prayer request board | `supabase-update-prayer.sql` | Yes, run by the leader on 2026-12-14. |
  | 4. "I'm praying" button on prayer requests | `supabase-update-praying.sql` | Yes, run by the leader on 2026-12-14. |
  | 5. Comments on every lesson section (`s-…` references) | `supabase-update-sections.sql` | Yes, run by the leader on 2026-12-15. |
  | 6. Thumbs-up on comments | `supabase-update-likes.sql` | Not yet: given to the leader on 2026-12-18. |
- `config.js` holds the project URL and the **publishable** key (safe to be public). Never ask for, store or commit
  the secret key, the database password or either passcode.
- You can't run SQL on the live database. If a change needs one, write a small idempotent script, test it on a local
  Postgres, and give it to the leader to run in Supabase's SQL Editor. Never drop or rewrite `public.posts`.
- Free Supabase projects pause after about a week with little activity; if the leader reports posts failing after a
  break, tell them to open the project in Supabase and click **Resume project**.

---

## 10. Publishing checklist

1. Write the session from the most recent session file (sections 4–7), then run `python3 tools/tag-ideas.py <file>`
   to give each idea its comment box (section 9, "Idea comments") and read the list it prints.
   Make its animation (section 5, "Lesson animation") and record the chapter for Listen
   (`python3 tools/read-chapter.py <file>`), and commit the MP3s with the lesson.
2. Verify: every KJV and BSB verse against a source; ESV quotes short; Strong's numbers; references; LXX numbering.
   Then check the verse references: every link points where the lesson means, and every bubble opens with text in
   both KJV and BSB (section 9, "Verse references").
3. Look at it once: serve the folder (`python3 -m http.server`), open `index.html` at 390px wide in light and dark
   (for example with Playwright), check the hero, the menu and picker, no sideways scrolling, no console errors.
4. Append the session to its series in `library.json` and update that series' progress log (section 1).
5. Commit (`<Series> lesson N: <session>`, for example `Psalms lesson 3: Psalm 3`) and push to `main`. GitHub Pages
   is usually live within 1–2 minutes, and a session is visible as soon as it's pushed (there's no timed release), so
   publish weekly lessons Saturday night or Sunday morning unless the leader says otherwise.
6. Tell the leader it's live and name the next session.

To test group features offline, run `supabase-setup.sql` on a local Postgres 16 after creating roles `anon` and
`authenticated` and a schema `extensions`, then call the app's functions as `anon`.

---

## 11. Other versions

A Claude-hosted copy of the app (the "Psalms daily study" artifact in the leader's Claude account, Psalms 1–2) was
the first version. It is a backup and is **not** updated unless the leader asks.
