# Individual Technical Record — Gaeun (Luna) Yu

**Role and contribution.** My main role is Producer, and my sub-role is Accessibility and Usability Design. I created the repository and the Jira project, and wrote 95 issues, 9 epics and 4 milestones. I designed the microgame format and documented it in the *Format & Design Standard v1.0* PDF, `docs/DEVELOPER_GUIDE.md` and the README. I posted 26 reviews on 17 teammates' PRs, integrated the final lineup of 24 games, and tuned difficulty from playtests. I coordinated each teammate on Discord, made the presentation's key-art slide with a QR code to the game, and shipped the web build to itch.io. I built the shared `MicrogameCatalog`, the hook checker, the CI and web-export pipeline, and the accessibility settings. Every item is detailed in the [full record](individual-technical-record-luna-full.md).

**My microgames.** I made Swipe Card (Tuesday) and Stay Awake, Variable Not in Scope and Microscope (Wednesday). Each uses a real UC Davis place and the same walk-in intro (`scripts/ui/walk_in_intro.gd`): one student walks into Peet's, the lecture hall or the lab, a click skips it, and the round clock waits until it ends.
- *Swipe Card:* find the Aggie Card in a wallet and swipe it at the right speed. Hard adds a look-alike license, a 550–1400 px/s window and a moving reader.
- *Stay Awake:* click each Z before it reaches a drowsy student in the ECS 179 hall. Z's spawn faster (every 1.1 s down to 0.55 s) and get smaller.
- *Variable Not in Scope:* click the line that declares the missing variable. The trap options (`int Y`, a missing semicolon, `itn`) need AggieMono, a lower-case pixel font I made.
- *Microscope:* pan a slide to find the gold "Aggie bacteria". On Hard the slide grows to 2000×1500, with 16 look-alikes.

**Week and difficulty.** I organized the 24 games into five themed days and rebalanced them when they became uneven; the ARC games became Thursday's "ARC Day". From internal playtests I set default rounds of 9, 8 and 7 s, the wins needed per day (2 on Tuesday and Wednesday, 3 on Thursday), a 1.0x to 1.18x speed-up across the week, and a fixed-order Friday gauntlet.

**Where to find it.**
- Jira: [SCRUM](https://luna0204.atlassian.net/jira/software/projects/SCRUM), epics SCRUM-5 to 13, milestones SCRUM-52 to 55.
- [PR #4](https://github.com/Luna020204/AggieWare/pull/4): `scripts/core/microgame_catalog.gd`, `tools/check_microgames.gd` and `scripts/debug/microgame_launcher.gd`.
- [PR #5](https://github.com/Luna020204/AggieWare/pull/5)–[#16](https://github.com/Luna020204/AggieWare/pull/16), merged through [#15](https://github.com/Luna020204/AggieWare/pull/15):
  - build: `tools/build_web.sh`, `.github/workflows/web-build.yml`, `export_presets.cfg`
  - accessibility: `scripts/core/accessibility.gd`, `settings_store.gd`, `scripts/ui/settings_pause_menu.gd`
  - usability: `scripts/ui/instruction_prompt.gd`, `microgame_overlay.gd`, `walk_in_intro.gd`
  - my four games, with art scripts in `tools/art/`
- [PR #17](https://github.com/Luna020204/AggieWare/pull/17) and [#18](https://github.com/Luna020204/AggieWare/pull/18): pixel-art redesigns. [PR #29](https://github.com/Luna020204/AggieWare/pull/29) and [#31](https://github.com/Luna020204/AggieWare/pull/31): README.
- [PR #41](https://github.com/Luna020204/AggieWare/pull/41) and [#43](https://github.com/Luna020204/AggieWare/pull/43): integration. [PR #44](https://github.com/Luna020204/AggieWare/pull/44)–[#46](https://github.com/Luna020204/AggieWare/pull/46): fixes from playtesting.
- `docs/DEVELOPER_GUIDE.md`, `docs/SCRUM-52-vertical-slice-checkpoint.md`, the Format & Design Standard PDF and the key-art slide.

**How it works and one engineering choice.** Each microgame is declared once in the catalog. The game flow, Practice mode and the launcher all build rounds from that list. `check_microgames.gd` loads every entry at all three difficulties and checks four things: the shared contract, that the clock waits during the intro, that the game times out, and that the result is reported exactly once. `build_web.sh` runs it with every other test before exporting, and GitHub Actions runs the same script on each PR. I also turned off thread support in the web export, so itch.io runs the game without cross-origin isolation headers.

My engineering choice was to make the format a contract that tests enforce, not just a document. With 24 games from six people, a broken hook or a leaked audio stream fails CI before it reaches main, so reviews could focus on look and feel.

In my sub-role, timer assist is one global time scale. `Accessibility.microgame_time_scale()` sets `Engine.time_scale` only while a round plays. This slows all 24 games evenly, including teammates' games that never mention accessibility, and the intro and result text keep normal speed. Remapping with conflict warnings, hold instead of mash, symbol result cues and saved settings complete the menu. `smoke_accessibility.gd` checks them in CI. I also wrote usability rules into the shared format, so they apply to every game: one instruction under 35 characters, shown big and then gone, never a text box; click to skip the intro; only the timer and essential meters on screen; text at multiples of 7, with 21 px as the floor; one shared ACTION key; results as centered text; and a transition card with lives and score between rounds.

**Team connection.** Hongrui's `GameFlow` creates every round through my catalog. Leon's `MicrogameBase` implements my format. Every teammate's game went through my review and integration. When teammates' PRs were blocked, I fixed them so work kept moving:
- an audio leak in Kyle's #30
- test-harness support for Diego's four Node2D games in #25
- conflicts between #24 and #26

**What changed.**
- Kyle's #30 failed CI with "resources still in use at exit". A jingle stream was still loaded, so I stop it on exit. `check_microgames` failed the same way at times; it now stops the music first and passed 5 of 5 runs.
- A Godot re-save in #35 had removed Friday's boss-gauntlet flag. I caught it during integration and restored it.
- The full catalog took about 42 s against a 40 s test limit, so I raised the limit to 120 s.
- Playtests showed that the dodge interstitial confused players, so I replaced it with a 1.5-second transition card (#44).
- Friday's Canvas round repeated Monday's. It became the team's `AGGIEWARE.ZIP` submission, with fireworks (#45).
- Final playtesters found Canvas hard to read. Its 14 px labels are now at least 21 px (#46).
- I handed Mascot War balance and the Roundabout exit marker to Diego, who made both games.

**Sources and demo.** My games' art comes from my own photos of campus and my own drawings, such as the Aggie Card design. I used Claude to turn them into pixel art. I did not draw the pixel art by hand. The results are the generator scripts in `tools/art/`, so no outside art packs are used. The AggiePixel and AggieMono fonts are also generated by scripts in `tools/art/`. For the demo:
1. Run `bash tools/build_web.sh` to show the checker.
2. Play Swipe Card from the launcher.
3. Press Escape to show timer assist and remapping.
4. Finish the Friday Final Festival at "QUARTER OVER!".
