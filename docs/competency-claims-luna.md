# Final Project Competency Claims — Gaeun (Luna) Yu

My role was Producer, with Accessibility and Usability Design as my sub-role. These are my four claims for AggieWare. The [technical record](individual-technical-record-luna.md) gives an overview of my work, and the [full record](individual-technical-record-luna-full.md) has every detail. Code links point to commit [`90c1f77`](https://github.com/Luna020204/AggieWare/tree/90c1f77) on `main`.

| # | Competency | Level requested | Main evidence |
| --- | --- | --- | --- |
| 1 | Versioning and Team Development | Mastered | Repository, branch and PR process, CI merge gate, and integration of 24 games from six people |
| 2 | Code Standards and Review | Mastered | A written standard enforced by a checker, and 26 specific reviews on 17 teammates' PRs |
| 3 | Engine Usage | Developed | Timer assist via `Engine.time_scale`, InputMap remapping saved with `ConfigFile`, pause handling, and the web export |
| 4 | Evaluation and Iteration | Developed | Playtest problems traced to changes in #44, #45, #46 and #50 |

---

## 1. Versioning and Team Development — Mastered

**Course description:** "Use Git and an explicit team process to coordinate reliable development."

**Evidence**
- I created the repository and the first Godot project, and pinned everyone to one engine version ([`0fb8cb3`](https://github.com/Luna020204/AggieWare/commit/0fb8cb3), [`b7f6b9a`](https://github.com/Luna020204/AggieWare/commit/b7f6b9a)). I wrote the branching rules (SCRUM-48), and all work went through pull requests.
- CI acts as the merge gate. [`tools/build_web.sh`](https://github.com/Luna020204/AggieWare/blob/90c1f77/tools/build_web.sh) runs every test script before it exports, and [`.github/workflows/web-build.yml`](https://github.com/Luna020204/AggieWare/blob/90c1f77/.github/workflows/web-build.yml) runs the same script on every PR ([PR #10](https://github.com/Luna020204/AggieWare/pull/10), merged through [#15](https://github.com/Luna020204/AggieWare/pull/15)).
- When several PRs edited the same data files, I integrated them on one branch instead of merging them one at a time. [PR #41](https://github.com/Luna020204/AggieWare/pull/41) merged #32, #34, #36, #37 and #38 and rebuilt `default_week.tres` and the catalog once ([`015bd37`](https://github.com/Luna020204/AggieWare/commit/015bd37)). [PR #43](https://github.com/Luna020204/AggieWare/pull/43) did the same for #35, #39 and #40 ([`e3ca10c`](https://github.com/Luna020204/AggieWare/commit/e3ca10c)).
- When a teammate's PR was blocked by `main`, I merged `main` into their branch and fixed the cause:
  - the conflicts between #24 and #26 ([`48aa88a`](https://github.com/Luna020204/AggieWare/commit/48aa88a))
  - the harness that could not run Diego's four Node2D games in #25 ([`b63ea08`](https://github.com/Luna020204/AggieWare/commit/b63ea08))
  - the audio leak that failed CI in Kyle's #30 ([`09d4873`](https://github.com/Luna020204/AggieWare/commit/09d4873))
- I planned the order of merges in my reviews, for example asking for #24, #26, #25 and #28 to rebase after #27 ([review on #27](https://github.com/Luna020204/AggieWare/pull/27#pullrequestreview-6126647115)).
- In Jira I wrote 95 issues, 9 epics and 4 milestones (SCRUM-5 to 13 and SCRUM-52 to 55), and kept due dates, owners and status current.

**Decisions and evaluation**
- *Integration branch instead of sequential merges.* Five PRs all rewrote `default_week.tres`, which Godot re-serializes on every save. Merging them one at a time would have meant five rounds of conflicts in a generated file. Merging them together let me rebuild the file once and run the whole test suite on the combined result.
- *Reading generated diffs, not trusting them.* While integrating #35, I found that a Godot re-save had removed Friday's `is_boss_gauntlet = true`. I kept `main`'s week and game-flow files and dropped the re-save changes ([`e3ca10c`](https://github.com/Luna020204/AggieWare/commit/e3ca10c)).
- *Result.* Every game reached `main` through a reviewed PR with green CI. The final `main` passes every test script and exports the web build that is on itch.io.
- *Limits.* Some PRs waited days for review in the last week, because many games landed at once. Earlier review deadlines would have spread the load more evenly.

---

## 2. Code Standards and Review — Mastered

**Course description:** "Write understandable code and give or use technically specific review feedback."

**Evidence**
- *The standard.* I wrote the *AggieWare Microgame Format & Design Standard v1.0* (SCRUM-93) and [`docs/DEVELOPER_GUIDE.md`](https://github.com/Luna020204/AggieWare/blob/90c1f77/docs/DEVELOPER_GUIDE.md). Together they define the flow every game follows, the pixel and font sizes, and how to add and test a game.
- *The standard enforced in code.* [`tools/check_microgames.gd`](https://github.com/Luna020204/AggieWare/blob/90c1f77/tools/check_microgames.gd) loads every catalog entry at all three difficulties. It checks four things: the required signals and methods, that the clock waits during the intro, that the game times out, and that the result is reported exactly once ([PR #4](https://github.com/Luna020204/AggieWare/pull/4)). [`MicrogameCatalog.validate`](https://github.com/Luna020204/AggieWare/blob/90c1f77/scripts/core/microgame_catalog.gd) names each missing signal, so a failure tells the author what to fix.
- *Reviews.* I posted 26 written reviews on 17 teammates' PRs: #1, #2, #3, #15, #24–#27 and #32–#40. Each one says what I ran, what works, and what must change. Examples:
  - [#15](https://github.com/Luna020204/AggieWare/pull/15#pullrequestreview-6009187639): requested changes to match the format, then [approved](https://github.com/Luna020204/AggieWare/pull/15#pullrequestreview-6009688783) after checking out `9d5512b` and confirming each suite's test count.
  - [#24](https://github.com/Luna020204/AggieWare/pull/24#pullrequestreview-6066528428): played both games and ran `test_festival` (48 checks). I then re-checked twice until the sign used pixel glyphs and the shield cleared the intro title ([approval](https://github.com/Luna020204/AggieWare/pull/24#pullrequestreview-6126612050)).
  - [#32](https://github.com/Luna020204/AggieWare/pull/32#pullrequestreview-6187054366): asked for a 21 px status line, the correct catalog day and arcs snapped to the 5 px grid, then confirmed each one ([approval](https://github.com/Luna020204/AggieWare/pull/32#pullrequestreview-6214460709)).
  - [#2](https://github.com/Luna020204/AggieWare/pull/2#pullrequestreview-6008555280): approved after running the PR's own test merged with current `main`, so the approval covered integration, not just the branch.
  - [#35](https://github.com/Luna020204/AggieWare/pull/35#pullrequestreview-6214461183), [#39](https://github.com/Luna020204/AggieWare/pull/39#pullrequestreview-6214461269) and [#40](https://github.com/Luna020204/AggieWare/pull/40#pullrequestreview-6214461374): ran all 12 test scripts with the other open PRs, and asked for the shared ACTION key, correct spelling and catalog days.
- *Using review on my own code.* When Leon's #15 changed the shared lifecycle, I updated my own games to pass his native-game checks ([`939e331`](https://github.com/Luna020204/AggieWare/commit/939e331), [`28da4c0`](https://github.com/Luna020204/AggieWare/commit/28da4c0)).

**Decisions and evaluation**
- *A contract, not only a document.* With 24 games from six people, a written standard alone would drift. Putting the hook rules in a checker meant broken hooks failed CI before review. My reviews could then focus on what a test cannot judge: layout, readability and setting.
- *Reproduce before judging.* I pulled and played each game, and ran the tests merged with the other open PRs. Some problems only appeared in combination, such as #27 setting a Friday lineup that other open PRs also changed.
- *Result.* Every game in the final build follows the same intro, HUD and result flow, and passes the checker at all three difficulties.
- *Limits.* The checker covers the lifecycle contract, not visual rules such as minimum font size. Those still depended on my reviews. The Canvas 14 px labels reached the final build and were only fixed after playtesting (#46).

---

## 3. Engine Usage — Developed

**Course description:** "Use Godot's architecture and services appropriately when implementing gameplay."

**Evidence**
- *Global time scale for timer assist.* [`Accessibility`](https://github.com/Luna020204/AggieWare/blob/90c1f77/scripts/core/accessibility.gd) sets `Engine.time_scale` only while a round plays and restores it afterwards. Timers, tweens and physics in every game slow evenly without any per-game code. The checker verifies that the scale is 1.0 during the intro and 1.5 during play ([`check_microgames.gd`](https://github.com/Luna020204/AggieWare/blob/90c1f77/tools/check_microgames.gd)).
- *InputMap and saved settings.* [`settings_store.gd`](https://github.com/Luna020204/AggieWare/blob/90c1f77/scripts/core/settings_store.gd) rebinds actions through `InputMap`, warns about conflicting keys, and saves settings with `ConfigFile`. A `bindings_changed` signal lets the UI refresh ([`2297e96`](https://github.com/Luna020204/AggieWare/commit/2297e96)).
- *Pause.* [`SettingsPauseMenu`](https://github.com/Luna020204/AggieWare/blob/90c1f77/scripts/ui/settings_pause_menu.gd) uses `PROCESS_MODE_ALWAYS`, so it keeps working while the tree is paused.
- *Pixel rendering.* [`microgame_ui.gd`](https://github.com/Luna020204/AggieWare/blob/90c1f77/scripts/ui/microgame_ui.gd) draws on a 256×144 canvas shown at 5x with `TEXTURE_FILTER_NEAREST`, so the art stays sharp.
- *Web export.* [`export_presets.cfg`](https://github.com/Luna020204/AggieWare/blob/90c1f77/export_presets.cfg) sets `variant/thread_support=false`.
- *Resource checks.* The catalog uses `ResourceLoader.exists` to catch a missing scene before a round starts.

**Decisions**
- *`Engine.time_scale` instead of a per-game option.* A per-game option would have needed changes from six people, and new games could skip it. A global scale covers every game, but it would also slow the intro and result text. So I set it only between the round's start and end signals.
- *No threads in the web build.* Threaded Godot web builds need cross-origin isolation headers for `SharedArrayBuffer`, and itch.io does not send them by default. Turning threads off let the game run in the browser on itch.io.
- *Limits.* Music tempo follows the same scale. A game that measured time with the system clock instead of the engine would not slow down, so this design depends on games using Godot timers and `delta`.

---

## 4. Evaluation and Iteration — Developed

**Course description:** use playtesting to identify problems and revise the game.

**Evidence: problem → change → result**

| Problem seen in play | Change | PR |
| --- | --- | --- |
| In my first full-flow test, the dodge game ended too fast and never got harder. The bike interstitial had nothing to dodge, and scenes did not look like Davis. | Wrote a review and opened Jira follow-ups, including the Davis-style redesign assigned to Kyle | [review on #3](https://github.com/Luna020204/AggieWare/pull/3#pullrequestreview-6008451382) |
| The dodge interstitial between games confused players and slowed the week | Replaced it with a 1.5-second "NEXT UP" card showing lives and score | [#44](https://github.com/Luna020204/AggieWare/pull/44) |
| Friday's last Canvas round looked the same as Monday's, so the week had no ending | Made it the team's `AGGIEWARE.ZIP` submission, followed by "QUARTER OVER!" and fireworks | [#45](https://github.com/Luna020204/AggieWare/pull/45) |
| Final playtesters said Canvas text was hard to read; most labels were 14 px | Raised every label to at least 21 px and widened the layout | [#46](https://github.com/Luna020204/AggieWare/pull/46) |
| Mascot War Hard was unwinnable on a trackpad; Roundabout gave no hint to exit at the bottom | Sorted the feedback by owner and handed both to Diego, who made those games. I reviewed and merged his fix and rebuilt the web build. | [#50](https://github.com/Luna020204/AggieWare/pull/50) |

- In my own games, playtests moved Swipe Card's instruction from a top text box to a centered prompt. They also moved the speed bar under the timer and added the wallet, so players must find the right card ([`a988ca5`](https://github.com/Luna020204/AggieWare/commit/a988ca5)).
- I tuned the week from internal playtests after each integration (SCRUM-97): default rounds of 9, 8 and 7 s, wins per day, a 1.0x to 1.18x speed-up, and a fixed Friday gauntlet.

**Decisions and evaluation**
- *Fix by ownership.* On the night before the presentation, I fixed the Canvas readability problem myself, because it belongs to my usability sub-role. I gave the balance and exit-marker problems to the person who wrote those games. Both fixes landed in the presentation build.
- *Limits.* The planned outside playtest with recorded forms (SCRUM-47) was not completed. The findings above come from internal team playtests and from final testers' messages, not from structured observation forms. I did not run a formal retest of #44–#46 with new players. That is why I request Developed, not Mastered.

---

**Assistance.** I used Claude Code as a learning assistant to help me understand unfamiliar programming concepts and study game programming together. I also used AI assistance in preparing this competency claims document.
