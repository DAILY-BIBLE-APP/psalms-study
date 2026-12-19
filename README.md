# Daily Bible: self-hosted small-group Bible study app

This folder is the whole app: a hub for the group's Bible studies (starting with Psalms, a new lesson every Sunday morning), plus group notes, reflection answers and replies. The **≡** menu switches between studies.
Group members need **no account**. They join with their first name and a **group passcode** you choose.
Setup takes about 20 minutes, once.

*Working with Claude on this app? `CLAUDE.md` holds the study format, theological foundation and publishing steps.*

## What's in this folder

| File | What it is |
|---|---|
| `index.html` | The app: study menu, session picker, navigation and group posts |
| `series/` | One folder per study series (for example `series/psalms/`), one page per session |
| `library.json` | The list of study series and their sessions |
| `config.js` | Your database address and key (you fill this in once) |
| `supabase-setup.sql` | Creates the group database (you run this once) |

## Step 1: Create the database (Supabase, free)

1. Go to **supabase.com**, sign up, and click **New project**. Any name works (for example "psalms-group"); pick the region closest to you and save the database password somewhere safe.
2. When the project is ready, open **SQL Editor** in the left sidebar and click **New query**.
3. Open `supabase-setup.sql` from this folder, copy all of it, and paste it in.
4. At the top of the script (step 1), replace the two `CHANGE-ME` values:
   - **Group passcode**: what members type to join. Share it only with the group.
   - **Leader passcode**: yours alone. It lets you remove any post and peek at answers.
5. Click **Run**. You should see "Setup complete." If it says to edit the passcodes, do step 4 and run it again.

## Step 2: Connect the app to the database

1. In Supabase, open **Project Settings → API Keys** (or the **Connect** button at the top).
2. Copy the **Project URL** (looks like `https://abcd1234.supabase.co`) and the **publishable key** (starts with `sb_publishable_`).
3. Open `config.js` in any text editor and paste them in place of the `YOUR-…` values. Save.

The publishable key is designed to be public, so it's fine on a website. Never paste the **secret** key anywhere.
If you'd rather not edit the file, send both values to Claude in your chat and it will fill them in for you.

## Step 3: Put the app online (pick one)

**Option A: Netlify (drag and drop, needs a computer)**
1. Sign up free at **netlify.com**.
2. Choose **Add new site → Deploy manually** and drag this whole folder onto the page.
3. You'll get a link like `https://something.netlify.app`. You can rename it under **Site configuration**.
4. Each day: download the updated folder from Claude, open your site's **Deploys** tab, and drag the folder in again.

**Option B: GitHub Pages (Claude can publish each new study for you)**
1. Sign up free at **github.com** and create a new **public** repository (for example `psalms-study`).
2. Upload everything in this folder to it (**Add file → Upload files**).
3. In the repository, open **Settings → Pages**, set **Source** to "Deploy from a branch", branch `main`, folder `/ (root)`, and save.
4. Your link appears there after a minute or two: `https://YOUR-NAME.github.io/psalms-study/`.
5. If you connect this repository to Claude, saying "Next" can publish each new study straight to the site.

## Step 4: Invite the group

Send everyone the link and the group passcode. The first time someone taps a verse bubble, a reflection button
or the discussion button, the app asks for their name and the passcode, and remembers both on that device.

**You, as leader:** when you join, tap **I'm the group leader** and enter your leader passcode. You'll see **Delete**
on every post, and **Show anyway** on reflections you haven't answered yet.

## Good to know

- **Each post is tied to the device it was written on.** People can delete only posts they wrote on the same phone or computer, and a reflection unlocks for the device you answered on.
- **Only people with the passcode can read posts.** The studies themselves are public pages; the group's posts are not.
- **Free Supabase projects pause after a week with little activity.** Daily use keeps it awake. If it ever pauses (say, over a long break), sign in to Supabase, open the project and click **Resume project**. Your posts are kept.
- **Changing a passcode:** in the SQL Editor, run one of these (with your new passcode):
  ```sql
  update public.settings set group_code_hash  = extensions.crypt('NEW-GROUP-PASSCODE',  extensions.gen_salt('bf')) where id = 1;
  update public.settings set leader_code_hash = extensions.crypt('NEW-LEADER-PASSCODE', extensions.gen_salt('bf')) where id = 1;
  ```
  Everyone gets asked for the new group passcode the next time they open the app.
- **Reading the passage:** each session shows the full passage in the King James Version with a switch to the Berean Standard Bible; the top bar links to the ESV.
- **Listen to the chapter:** a Listen button under the KJV/BSB switch reads the whole chapter aloud in the version you picked, lighting up each verse as it goes. It keeps playing while you scroll (a small bar sits at the bottom of the screen) and works with the phone's lock-screen controls.
- **Study extras in each Hebrews lesson:** *Hebrews so far* (the letter's argument, one line per chapter), *Background* (the history behind the chapter, with a small diagram), *Voices from church history* (short quotations and a hymn from Christians before us), *A hard question* (one honest question, answered fairly), *Group night* (a plan for meeting in person), and a *Better than* tracker where any of the 13 “better” verses can be tapped and read.
- **Lesson animations:** each lesson has a short narrated animation (about 3 minutes) that walks through the passage’s key ideas, with captions, a play button and a sound switch. Tap any part of the picture to jump to it. The audio only downloads when someone presses play.
- **Section bar:** the row of section links at the top of each lesson stays pinned as you scroll, highlights the section you’re reading, and jumps you to any section with one tap.
- **Comment boxes:** besides one on each verse and each section heading, every idea in a lesson has its own small comment box: each Through the week day, each key word, each Greek or Old Testament note, each Verse by verse paragraph, each Christ point and each Application takeaway. The boxes stay faint until someone posts, then show a count. Thoughts posted there are open to the group right away (only the reflection questions ask you to answer first).
- **Tappable verse references:** every reference in a lesson (Romans 8:17, Psalm 110, v. 3…) has a dotted underline. Tap it and a bubble shows the verse in the KJV or BSB, whichever is selected, with a link to read it in the ESV; tap × (or anywhere outside) to close it and you're right where you were. The Bible text for the bubbles is stored in the `bible/` folder.
- **Home page:** the site opens on a home page with the group's name, purpose and weekly schedule, this week's study, recent studies and who has joined each. Its text lives in `library.json` under `home`; ask Claude to change it.
- **Add it to your Home Screen:** on iPhone, open the site in Safari, tap ••• beside the address bar, then Share, then “Add to Home Screen” (older iPhones: the Share button at the bottom); on Android, open it in Chrome, tap ⋮, then “Add to Home screen” (or “Install app”). It gets the Daily Bible icon and opens full screen like an app. On iPhone, the first time you open it from the icon, join again with your name and the group passcode (the Home Screen app keeps its own sign-in); your posts are all still there.
- **Thumbs-up on comments:** every comment, reply and reflection answer in a lesson has a thumbs-up button with a count. Tap it to give one, tap again to take it back. Each person counts once, even on two devices, and you can’t give your own post one (you just see its count).
- **Prayer requests:** the ≡ menu (and the home page) has a prayer board. Anyone in the group can post a request and reply to others; you can delete your own, the leader can delete any, and requests come down on their own after 7 days. Each request has an **I’m praying** button with a count, so people can show support without writing a reply.
- **Group members:** the ≡ menu has a **Group members** list showing who has joined. As leader you also see each person's devices and last activity, and can **Remove** someone (or **Restore** them). Removal blocks the devices they've used under that name; to lock someone out completely, also change the group passcode.
- **Database updates:** when a new feature needs the database changed, there's a script to run once in Supabase's SQL Editor (like the first setup). Update 1 is `supabase-update-members.sql` (group members); update 2 is `supabase-update-visits.sql` (who joined each study, on the home page); update 3 is `supabase-update-prayer.sql` (prayer board); update 4 is `supabase-update-praying.sql` (the “I’m praying” button); update 5 is `supabase-update-sections.sql` (comments on every section of a lesson); update 6 is `supabase-update-likes.sql` (the thumbs-up on comments). `supabase-setup.sql` already includes every update, for brand-new installs.
- **Adding a new study series:** ask Claude to "start a new study on …". It adds the series to `library.json`, and it appears in the ≡ menu for everyone.
