# Individual Technical Record (Full Version) — Gaeun (Luna) Yu

_The one-page record is in [individual-technical-record-luna.md](individual-technical-record-luna.md). This version lists all the work in detail._

**Main role:** Producer
**Sub-role:** Accessibility and Usability Design

I planned and ran AggieWare from the first Jira board to the itch.io release. I also set the format every microgame follows, kept six people's work consistent, and built the systems that let it ship. This record lists what I did in each role, where to find it, and how it connects to the rest of the team.

---

## Main role: Producer

### 1. Planning and tracking in Jira
- Set up the SCRUM project, board and sprints, and onboarded the team (SCRUM-44).
- Made the project timeline and Gantt chart for the initial plan (SCRUM-45), and finished the initial plan document, including the non-core systems list (SCRUM-46).
- Led the brainstorm for the microgame list and assigned the games to days and themes (SCRUM-20).
- Created the team's GitHub repository and the first Godot 4.7 project (Nov 3), pinned everyone to Godot 4.7.2-stable in the README, and wrote the branching rules (SCRUM-48). All work went through pull requests.
- Wrote 95 of the project's issues:
  - 9 epics, one for each area of the game (SCRUM-5 to SCRUM-13)
  - per-person tasks, matched to each member's main role and sub-role
  - four milestones: playable vertical slice (Nov 17), content complete (Nov 24), feature freeze and final build (Nov 30), presentation (Dec 8) (SCRUM-52 to SCRUM-55)
  - a technical-record ticket for every member
- Kept due dates, assignees and status current all quarter:
  - I reviewed the board every few days and listed who had finished what and who was behind.
  - I logged work that I had picked up from other people's tickets and closed it.
  - I made new issues for work that came up and marked them done when finished (SCRUM-92 to SCRUM-99).
  - After playtests I made follow-up issues and assigned them (for example, the Davis-style redesign of the Wednesday flow went to Kyle).
  - I cleaned up the board before the final week.
- Checked whether the plan could still be met by its deadlines, and changed scope and order when it could not.

### 2. Designing the microgame format
- Designed the structure every microgame follows:
  1. a centered intro with the title and a one-line instruction that appears and fades
  2. play, with only the timer and the meters the game needs on screen
  3. a centered result message
  4. a handoff back to the game flow
- Set the art standard: 256×144 pixel art shown at 5x, the AggiePixel font in sizes that are multiples of 7, and real UC Davis places.
- Chose AggiePixel as the team's one pixel font and announced it so everyone designed with it.
- Proved the format in my own games first (SCRUM-92, PRs #14, #16, #17, #18). Other games were then matched to them.
- Made it clear to the team that my games were the reference. When a teammate pushed a different layout, I asked them to match the standard.

### 3. Documenting the format and sending it to the team
- Wrote the *AggieWare Microgame Format & Design Standard v1.0* (Nov 21). It is a PDF built from my screenshots and reference photos, covering the game flow and the matching design rules. I sent it to the team on Discord (SCRUM-93).
- Wrote a Discord explanation of the flow: no text boxes on screen; show what the game is, let the text appear and fade, show the result as text, then move on.
- Wrote `docs/DEVELOPER_GUIDE.md`: testing, adding a game, editing the week, building.
- Wrote `docs/SCRUM-52-vertical-slice-checkpoint.md` for the first milestone.
- Rewrote the README for the final build ([PR #29](https://github.com/Luna020204/AggieWare/pull/29), [PR #31](https://github.com/Luna020204/AggieWare/pull/31)). I updated it with each integration: the game tables, the day themes and the per-person credits.

### 4. Reviewing every game and making them match
- Reviewed every microgame PR against the standard and posted written reviews on GitHub. Each time I asked for specific changes and re-checked until the game matched. Examples:
  - removing on-screen text boxes and long instructions
  - meter sizes, and minimum font sizes (Textbooks' status line from 14 px to 21 px)
  - using the shared ACTION key, not a new key binding (Hurdle Dash)
  - replacing placeholder backgrounds with real Davis places; making Canvas look like the real Canvas and Schedule Builder like the real Schedule Builder; suggesting a real dorm card-reader setting for the card swipe
  - pushing the art toward the more strictly pixel-art look the professor's examples used
  - snapping smooth lines to the 5 px grid; fixing catalog `day` values and spelling
- Posted 26 written GitHub reviews on 17 teammates' pull requests: #1, #2, #3, #15, #24–#27 and #32–#40. They covered asset-import guidelines (#1), the player animation controller (#2), microgames, the Friday gauntlet (#33), and teammates' technical records (#36, #38).
- Merged, approved or closed PRs after review: #3, #15, #17, #18, #24–#27, #30, #32–#35, #39–#42.
- When PRs were blocked, I fixed them myself so the team kept moving:
  - a teammate's failing tests on PR #25
  - the conflicts between #24 and #26
  - the audio leak in Kyle's PR #30
  - the test harness, which couldn't run the four Node2D microgames from #25 (Commute, Roundabout, Motion Input, Exercise 1). I taught it to run them, so they are tested in CI like the others
  - a music player left loaded when the rock-climbing test exited, which failed CI
  - Leon's native-game checks in #15, which I updated for my redesigned Microscope and Variable Not in Scope scenes
- Integrated the approved games myself ([PR #41](https://github.com/Luna020204/AggieWare/pull/41), [PR #43](https://github.com/Luna020204/AggieWare/pull/43)). I resolved the catalog and week-file conflicts and updated the tests.

### 5. Building the week and balancing difficulty
- Organized the 24 games into the five days and their themes, and announced the lineup on Discord.
- Rebalanced the days when they became uneven. For example, when two ARC games would have given Tuesday 7 games against Wednesday's 3, I had the ARC games grouped together. In the final lineup they make up Thursday's "ARC Day", and Wednesday is "Lecture Hall & Lab".
- Ran internal playtests after each integration (SCRUM-97) and tuned from what I saw:
  - default round lengths of 9, 8 and 7 seconds across the three difficulties
  - wins needed per day: 2 on Tuesday and Wednesday, 3 on Thursday
  - the speed-up across the week, from 1.0x to 1.18x
  - a hard, fixed-order Friday gauntlet
- Playtest findings I turned into changes:
  - The first full flow: the dodge game ended too fast and never got harder; the bike interstitial showed nothing to dodge; the scenes did not look like Davis. I posted a review and opened Jira issues.
  - The dodge interstitial between games confused players and slowed the game. I replaced it with a 1.5-second "NEXT UP" card showing lives, score and a pixel-art bike ([PR #44](https://github.com/Luna020204/AggieWare/pull/44)).
  - Friday's last Canvas round looked the same as Monday's. I made it the team's final submission: the player uploads `AGGIEWARE.ZIP` to "ECS 179 Final Game", then a "QUARTER OVER!" screen plays with pixel fireworks ([PR #45](https://github.com/Luna020204/AggieWare/pull/45)).
  - I found games with no catalog or week entry, and found the count was 16 instead of the planned 24. I then tracked down the missing ones.

### 6. Coordinating the team
- Contacted each teammate individually on Discord to agree deadlines and unblock work:
  - asked Kyle directly for two more microgames when we were short
  - asked Yutong to check the reviews I had left, and answered her questions about the records
  - messaged the teammate on PR #25 about the fixes I had pushed
  - kept Leon's work aligned with the standard
- Posted team updates throughout the quarter:
  - the overdue-work status (Nov 19)
  - a warning about our pace while only 8 games were in, with a push to speed up
  - requests to review PRs quickly
  - "upload your microgame today" deadlines, and reminders to people who had not uploaded
  - the weekly lineup announcement
  - the plan and roles for the presentation, and the release message once the game was live on itch.io
- Waited for teammates or stepped in based on the deadline. Where a missing piece blocked the build, I did it myself and logged it in Jira.
- Sorted the final playtest feedback (the night before the presentation) by who should fix each item:
  - Canvas's small text was a usability problem in my sub-role, so I fixed it myself the same night ([PR #46](https://github.com/Luna020204/AggieWare/pull/46)).
  - Mascot War's Hard mode could be unwinnable on a trackpad when the most animals spawned. Diego, who made it, agreed to lower the maximum spawn by one, which keeps it the hardest game.
  - Roundabout didn't show that players should exit at the bottom. Since Diego also made Roundabout, I asked him to add an exit marker in the same change.
  - I told the team that I would review and merge their fix as soon as it was up, then update the itch.io build, so the presentation build would include every fix.

### 7. Release and presentation
- Built the shared engineering that lets the project ship (details under *How it works* below): the `MicrogameCatalog`, the hook checker and test launcher (SCRUM-58), and the web export, CI and itch.io pipeline (SCRUM-59).
- Built the final web zip and uploaded it to the itch.io page. I checked the page settings and confirmed the game ran in the browser.
- Made the presentation's key-art slide: a 5×5 mosaic of real gameplay screens, the AGGIEWARE title in AggiePixel, a three-line description, and a QR code that opens the itch.io page with "SCAN TO PLAY". I shared it with the team.
- Made four of the week's microgames (see *My microgames* below).

---

## My microgames

I made four microgames: Swipe Card on Tuesday ("Around Campus"), and Stay Awake, Variable Not in Scope and Microscope on Wednesday ("Lecture Hall & Lab"). Every commit to these four scripts is mine. For each one, I chose a real UC Davis place and photographed it. I then used Claude to turn my photos and drawings into pixel art, and revised it through my own feedback (see *Sources and demo*).

### What the four games share
- **One walk-in intro, written once.** I wrote `scripts/ui/walk_in_intro.gd`, a reusable opening scene that runs for 3.2 seconds:
  1. The same student walks up to a real campus building.
  2. The door opens.
  3. The screen fades through black into the game.

  The title and the one-line instruction fade out while the door opens. The round clock waits until the intro ends, and a click skips it. All four games use it, so the student walking into Peet's is the same student who walks into the lecture hall and the lab.
- **Pixel art made by scripts.** Each game's art, converted from my photos and drawings with Claude, is drawn at 1/5 scale by a script (`tools/art/gen_swipe_card_art.py`, `gen_stay_awake_art.py`, `gen_variable_scope_art.py`, `gen_microscope_art.py`) and shown at 5x with nearest filtering. Changing the art means changing the script and running it again, so every pixel can be traced in the repo.
- **The format standard.** Each game shows only the timer and the meters it needs. Results appear as centered pop-up text, and the AggiePixel font is used at multiples of 7.
- **Three difficulties.** Each game scales its time, its targets and its distractors, so Thursday and Friday rounds feel harder without new rules.

### Swipe Card (SCRUM-72, SCRUM-94): Tuesday, Around Campus
- **Place:** the Peet's Coffee on campus, where students pay with Aggie Cash. The intro is the Peet's entrance. Play happens at the coffee counter, and the Aggie Card follows the card design I provided.
- **How it plays:** the player pulls a card out of an open wallet and drags it through the reader in one smooth left-to-right swipe. The mouse is the only control. Any card can be pulled, but only the Aggie Card is accepted. A bad swipe or the wrong card goes back into the wallet, so the player can keep trying until time runs out. The win message reads like a real Aggie Cash payment going through.
- **Feedback:** a SWIPE SPEED bar under the timer shows how fast the last swipe was.
- **Difficulty (Easy / Normal / Hard):**
  - time: 9, 8, then 7 seconds
  - cards in the wallet: 2, 3, then 4, and Hard adds a driver's license that looks like the Aggie Card
  - the accepted speed window narrows, from 200–4000 px/s to 450–1800, then 550–1400 ("not too fast, not too slow")
  - alignment tolerance: 70, 55, then 45 px
  - on Hard, the reader slides up and down
- **Design iterations from my playtests:**
  - The instruction box at the top became a single "FIND YOUR AGGIE CARD, THEN SWIPE!" that shows once in the center and disappears.
  - The success message moved to the middle of the screen and fades.
  - The speed bar moved under the timer.
  - I removed the yellow border and navy panel.
  - I centered the title text.
  - I added the wallet, so the player has to find the right card before swiping.

### Stay Awake (SCRUM-76, SCRUM-95): Wednesday, Lecture Hall
- **Place:** the real ECS 179 lecture hall. The class plays games on the projector instead of using a whiteboard, so the screen shows an animated game. The professor stands in front holding a controller and has a moustache, so classmates recognise him. The intro walks the student into the lecture building.
- **How it plays:** Z's drift toward a drowsy student, and the player clicks each Z before it reaches them. One Z reaching the student fails the round ("ZZZ... YOU FELL ASLEEP!"). Staying awake until the bell wins it. A pop counter shows progress, and the student's sprite turns drowsy when a Z gets close, which warns the player without any text.
- **Difficulty:**
  - time: 8, 7, then 6 seconds
  - a new Z spawns every 1.1, 0.75, then 0.55 seconds
  - Z speed: 95, 135, then 175 px/s
  - Z size: 15, 12, then 9 px of art, so the click targets shrink
- **Layout rule:** Z's spawn away from the timer and the student, so the timer is never covered and no Z appears already on top of the student.

### Variable Not in Scope (SCRUM-23, SCRUM-98): Wednesday, Lecture Hall
- **Place:** a student's laptop in the lecture hall. The code editor, its tab, line numbers and terminal are all drawn as pixel art.
- **How it plays:** a short C++ snippet fails to compile because one variable was never declared. The terminal shows the compiler error. The player clicks the quick-fix line that declares the variable. A correct click shows "COMPILED!". A wrong click fails the round with "STILL BROKEN!". There is no typing, so the game is about reading code, not typing fast. Variable names and the operator are chosen at random each round, so players can't memorise the answer.
- **Difficulty:**
  - time: 9, 7, then 5.5 seconds
  - choices: 2, 3, then 4
  - wrong options that look right: `int Y = 5;` (wrong case), a missing semicolon, and an `itn` typo
  - on Hard, the choices change places every 1.6 seconds while the player reads
- **AggieMono font:** the code is shown in AggieMono, a pixel font with lower case that I made for this game (`tools/art/gen_mono_font.py`). AggiePixel has only capital letters, and the case-trap option only works if `y` and `Y` look different.
- **Test:** `tools/smoke_variable_scope.gd` runs in CI.

### Microscope (SCRUM-84, SCRUM-96): Wednesday, Lab
- **Place:** our lab building, with the big pink blossom tree that stands outside it. The intro shows the student walking in wearing a lab coat and goggles, because that is what UC Davis students wear to lab.
- **How it plays:** the player pans the microscope with the arrow keys to find the new "Aggie bacteria": gold, with an "A" and two horns. They hold it in the crosshair for 0.35 seconds, or press ACTION while it is in the crosshair. A clipboard on the lab wall shows the bacteria to find. A monitor on the bench shows a map of where the view is on the slide. A wrong ACTION press flashes red.
- **Difficulty:**
  - time: 10, 9, then 8 seconds
  - slide size: 1200×900, 1600×1200, then 2000×1500
  - look-alike bacteria: 5, 10, then 16; from Normal, gold decoys without the "A" and horns appear
  - the eyepiece view gets smaller
- **Readability:** faint specks on the slide show that the view is moving even where there are no bacteria. The slide view snaps to the same 5 px grid as the rest of the pixel art.

---

## Sub-role: Accessibility and Usability Design

I treated accessibility as part of the format, not an extra menu. Every rule below applies to all 24 games, because it lives in shared code and the shared standard.

### Accessibility features I built (SCRUM-41, SCRUM-57)
- **Key remapping.** Players can rebind every action: up, down, left, right, confirm, type, mash and retry. A warning appears when two actions share a key, and *Reset keys* restores the defaults (`scripts/core/settings_store.gd`, `scripts/ui/settings_pause_menu.gd`).
- **Hold instead of mash.** Mashing games accept a held key, for players who can't press quickly and repeatedly.
- **Timer assist.** Three levels (1.0x, 1.25x, 1.5x) slow microgame time.
- **Result cues that don't rely on colour.** Win and fail show symbols as well as colour, and a low-time warning appears near the end of each round (`result_cues_enabled()`).
- **Saved settings.** All options persist between sessions, so players set them once.
- **Pause and settings in one place.** Escape pauses and opens the same settings menu during play.

### Usability rules I wrote into the format
- One short instruction per game: a single verb phrase under 35 characters, shown big and centered, then gone. It is never a text box (SCRUM-39, `scripts/ui/instruction_prompt.gd`, `scripts/ui/microgame_overlay.gd`).
- Click to skip the intro, so returning players aren't slowed down.
- No text boxes during play; only the timer and essential meters.
- Minimum readable text: AggiePixel in multiples of 7, with 21 px as the floor for meters. I asked teammates to raise smaller text.
- One shared ACTION key for jump and mash style games, so players never learn a new key for each 8-second game.
- Results always appear centered as text, so the outcome is clear without relying on sound or colour.
- Real campus places and familiar tasks, so players understand each game at a glance.
- The transition card shows lives and score between every round, so players always know where they stand.

### Engineering choice for this sub-role
I built timer assist as one global time scale, not as a setting in each game. `Accessibility.microgame_time_scale()` in `scripts/core/accessibility.gd` sets `Engine.time_scale` when a round starts and puts it back afterwards. Because of that:
- all 24 games slow down evenly, including teammates' games whose code never mentions accessibility
- the intro and the result still run at normal speed, so text timing does not change
- the assist combines with the week's speed-up and the launcher speed, and is not applied twice on a retry
- the music tempo follows the same scale

Per-game options would have needed changes from six people, and new games could have skipped them.

### How it is tested
`tools/smoke_accessibility.gd` runs in CI on every pull request. It checks:
- the defaults, and that the menu can set and reset them
- that the intro holds the clock at normal speed
- that the assist slows the round and is restored afterwards
- that results still show with symbols turned off
- that native-HUD games, including Swipe Card, follow the assisted clock and pause correctly

A teammate's change cannot quietly break accessibility.

---

## Where to find it
- Jira: [SCRUM project](https://luna0204.atlassian.net/jira/software/projects/SCRUM): epics SCRUM-5 to SCRUM-13, milestones SCRUM-52 to SCRUM-55, my work in SCRUM-20, 23, 39, 41, 44–46, 48, 57–59, 72, 76, 84 and 92–99.
- [PR #4](https://github.com/Luna020204/AggieWare/pull/4): `scripts/debug/microgame_launcher.gd` and `tools/check_microgames.gd`.
- `scripts/core/microgame_catalog.gd`.
- [PR #5](https://github.com/Luna020204/AggieWare/pull/5)–[#14](https://github.com/Luna020204/AggieWare/pull/14) and [#16](https://github.com/Luna020204/AggieWare/pull/16), merged through [PR #15](https://github.com/Luna020204/AggieWare/pull/15):
  - the build pipeline: `tools/build_web.sh`, `.github/workflows/web-build.yml`, `export_presets.cfg`
  - accessibility: `scripts/core/accessibility.gd`, `scripts/core/settings_store.gd`, `scripts/ui/settings_pause_menu.gd`
  - my games
- [PR #17](https://github.com/Luna020204/AggieWare/pull/17), [PR #18](https://github.com/Luna020204/AggieWare/pull/18): pixel-art redesigns.
- [PR #29](https://github.com/Luna020204/AggieWare/pull/29), [PR #31](https://github.com/Luna020204/AggieWare/pull/31): README.
- [PR #41](https://github.com/Luna020204/AggieWare/pull/41), [PR #43](https://github.com/Luna020204/AggieWare/pull/43): integration and the final lineup.
- [PR #44](https://github.com/Luna020204/AggieWare/pull/44), [PR #45](https://github.com/Luna020204/AggieWare/pull/45): transition card; final round and fireworks (`scripts/core/bike_transition.gd`, `scripts/ui/fireworks.gd`).
- `docs/DEVELOPER_GUIDE.md`, `docs/SCRUM-52-vertical-slice-checkpoint.md`, the Format & Design Standard PDF, and the key-art slide.

## How it works and one engineering choice
Every microgame is declared once in `MicrogameCatalog` with its scene, day, verb and instruction. The game flow, Practice mode and the debug launcher all create games from this list. `check_microgames.gd` loads every entry at all three difficulties and checks four things:
- the shared contract: the required signals, methods and properties
- that the clock does not run during the intro
- that the game times out
- that a win and a fail each report exactly once

`build_web.sh` runs this checker and every other test script before it exports. GitHub Actions runs the same script on every pull request. On manual runs it can publish to itch.io with butler.

My engineering choice was to make the format a contract that the tests enforce, not just a document. With 24 games from six people, a broken hook, a leaked audio stream or a wrong week entry fails CI before it reaches main, so reviews could focus on look and feel. I also turned off thread support in the web export, so itch.io can run the game without the cross-origin isolation headers that SharedArrayBuffer needs.

## Team connection
- Hongrui's `GameFlow` creates every round through my catalog.
- Leon's `MicrogameBase` and `NativeMicrogameSession` implement my format; his `docs/FORMAT_STANDARD.md` puts my standard into the framework.
- Every teammate's games went through my review and integration. I merged Leon's, Yutong's, Kyle's and Diego's games for the final lineup.
- The accessibility settings apply to every teammate's game through the shared time scale and input actions.

## What changed
- Kyle's audio PR (#30) failed CI with "resources still in use at exit". I reproduced it with the dummy audio driver. The cause was a jingle stream that was still loaded, so I added `AudioManager.stop_jingle()` on exit.
- `check_microgames` sometimes failed the same way. It now stops the music and waits 0.5 s before quitting, and passed 5 runs out of 5.
- While integrating #35, I found that a Godot re-save had removed Friday's `is_boss_gauntlet = true`. I restored it before merging.
- Running the full catalog took about 42 s against a 40 s limit in `test_presentation`, so I raised the limit to 120 s.
- Final playtesters said Canvas's text was hard to read. Most of its labels were 14 px, below the 21 px minimum. I raised every label to at least 21 px and widened the layout to fit ([PR #46](https://github.com/Luna020204/AggieWare/pull/46)).
- Playtesting replaced the dodge interstitial with the transition card, and the repeated Canvas round with the final submission and fireworks.
- On the final main, `tools/build_web.sh` passes every test script, including the crossing tests, and exports the web build.

## Sources and demo
My games' art comes from my own photos of campus and my own drawings, such as the Aggie Card design. I used Claude to turn them into pixel art. I did not draw the pixel art by hand. The results are the generator scripts in `tools/art/`, so no outside art packs are used. The AggiePixel and AggieMono fonts are also generated by scripts in `tools/art/`.

To demo:
1. Show the Jira board, the Format & Design Standard and the key-art slide with its QR code.
2. Run `bash tools/build_web.sh` to show the checker and the export.
3. Play Swipe Card from the debug launcher.
4. Press Escape and show remapping, hold-to-mash and timer assist.
5. Play the Friday Final Festival to "QUARTER OVER!".
