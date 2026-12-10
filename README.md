# AggieWare

**A week of tiny games at UC Davis.** Bike across campus, survive class, and reach the ECS 179 final. AggieWare is a fast microgame collection: each game lasts a few seconds, failing costs a life, and the pace rises as the week goes on. Every game is set somewhere real in Davis, such as Peet's, the lecture halls, the labs, the ARC and Kemper Hall.

ECS 179 (Game Development), UC Davis, Fall 2026.

| | |
| --- | --- |
| **Play in the browser** | _TODO: itch.io link (added when the final build is published)_ |
| **Final graded version** | _TODO: release tag and commit (set at the final build lock)_ |
| **Design document** | _TODO: `docs/DESIGN_DOCUMENT.md` (includes each member's Individual Technical Record)_ |
| **Press kit** | _TODO: link_ |
| **Trailer (1 min)** | _TODO: link_ |

## Run it locally

1. Install **Godot 4.7.2-stable** (standard edition). The project uses the GL Compatibility renderer.
2. Open Godot, choose **Import**, and select `project.godot` in this folder.
3. Press **F5** to play. The game runs at 1280 × 720.

To build the web version yourself, run `tools/build_web.ps1` (Windows) or `tools/build_web.sh` (macOS/Linux). This needs the Godot 4.7.2 export templates. The script runs every test, then exports to `build/web/` and packages `build/aggieware-web.zip`. To try the export, serve that folder over HTTP, e.g. `python -m http.server 8060` inside `build/web`, and open `http://127.0.0.1:8060/`.

## How to play

From the title screen, choose **Start Week** and pick a day. Each microgame shows its title and a one-line instruction first. Click or press a key to skip that intro. Then you have a few seconds to win.

- Each win earns 100 points and counts toward the day's goal.
- A loss or timeout costs one of your three lives. You keep the day's wins.
- At zero lives, the day restarts with full lives, and its score and wins reset.
- Clearing a day unlocks the next one. Unlocked days are saved.
- Games speed up as the week goes on.

| Day | Theme | Games | Wins to clear |
| --- | --- | --- | ---: |
| Monday | Tutorial | Canvas Upload → Campus Crossing (fixed order, easy) | 2 |
| Tuesday | Around Campus | Random: Schedule Builder, Swipe Card, Commute, Roundabout, Textbooks, Avoid E-scooter | 2 |
| Wednesday | Lecture Hall & Lab | Random: Stay Awake, Variable Not in Scope, Stay Focused, Logic Gates, Microscope, Attendance | 2 |
| Thursday | ARC Day | Random: ARC Rock Climbing, Basketball Hoop, Stretches, Hurdle Dash, Batter Up | 3 |
| Friday | Final Festival | Boss gauntlet at max difficulty: Position Lock → Shield Break → Exercise 1 → Motion Input → Mascot War → Canvas Final Upload (fixed order) | all |

On random days the next game never repeats the one you just played, as long as another game is in the pool.

**Practice** on the title screen lets you play any microgame at any difficulty without touching your lives, score or week progress.

### Microgames

| Microgame | Where | What you do | Made by |
| --- | --- | --- | --- |
| Canvas Upload / Final Upload | Canvas | Drag `FILE.ZIP` into the drop zone, then submit. On Friday it is the final project, `AGGIEWARE.ZIP`, and clearing it ends the quarter with fireworks | Hongrui Zhao |
| Campus Crossing | Campus roads | Dodge bikes and scooters to reach the flag | Zheng (Leon) Zhou |
| Schedule Builder | Registration | Wait for pass time, then register for every class | Hongrui Zhao |
| Swipe Card | Peet's Coffee | Find your Aggie card and swipe it at the right speed | Gaeun (Luna) Yu |
| Commute | Davis roads | Drive through traffic safely | Diego Beltran |
| Roundabout | Davis bike roundabout | Steer your bike through the roundabout | Diego Beltran |
| Textbooks | Campus Quad | Balance a tipping stack of textbooks left and right | Zheng (Leon) Zhou |
| Avoid E-scooter | Campus bike path | Dodge tracking e-scooters rushing down the path | Zheng (Leon) Zhou |
| Stay Awake | ECS 179 lecture hall | Click every Z before it reaches you | Gaeun (Luna) Yu |
| Variable Not in Scope | Lecture hall laptop | Click the declaration that fixes the build | Gaeun (Luna) Yu |
| Stay Focused | Exam room | Block distracting thoughts left and right | Hongrui Zhao |
| Logic Gates | Lab | Drag the right gate and inputs into the circuit | Hongrui Zhao |
| Microscope | Biology lab | Pan the slide and centre the Aggie bacteria | Gaeun (Luna) Yu |
| Attendance | Storer Hall lecture room | Hand out attendance codes to every student | Diego Beltran |
| ARC Rock Climbing | The ARC | Rotate and grab each highlighted hold | Yutong Guo |
| Basketball Hoop | The ARC | Move the basketball hoop left and right to catch shots | Zheng (Leon) Zhou |
| Stretches | The ARC | Drag limbs to match the coach and hold the pose | Yutong Guo |
| Hurdle Dash | ARC track | Press ACTION to jump over each hurdle | Kyle Groves |
| Batter Up | Dobbins Stadium | Press ACTION to swing when the pitch reaches the plate | Kyle Groves |
| Position Lock | Kemper Hall | Keep the vessel inside the camera frame | Yutong Guo |
| Shield Break | Kemper Hall | Aim at the shield and mash ACTION | Yutong Guo |
| Exercise 1 | ECS 179 Exercise 1 | Strike the boss at the right time | Diego Beltran |
| Motion Input | Mrak Hall (the upside-down Egghead) | Perform the inputs in sequence | Diego Beltran |
| Mascot War | Davis farm fields | Drag the cows and horses into their own pens | Diego Beltran |

## Controls

| Action | Keys |
| --- | --- |
| Move / aim | Arrow keys or WASD |
| Action (grab, fire, mash) | Space or Enter |
| Confirm / skip | Enter or Space, or click |
| Pause and settings | Escape |
| Retry (single-game testing only) | R |

Some games use the mouse instead. Stretches uses mouse dragging to rotate the highlighted limbs and match the coach; hold the matching pose briefly to win. Canvas Upload, Logic Gates and Swipe Card use drag and drop. Schedule Builder, Variable Not in Scope and Stay Awake use clicks. Stay Focused accepts either the mouse or left/right.

### Accessibility settings

Press **Escape** during play to open the settings:

- **Controls:** rebind any action. Conflicts show a warning, and **Reset keys** restores the defaults.
- **Hold instead of mash:** hold ACTION rather than tapping it repeatedly.
- **Timer assist:** +25% or +50% more real time per game.
- **Result symbols and low-time warning:** every result also appears as a word and a symbol, so it never relies on colour alone.

Settings are saved between sessions.

## Known problems

- **Sound:** there are win, lose, day-clear and game-over jingles, but no other sound effects inside the microgames yet.
- **Web audio:** browsers start audio only after your first click or key press.
- **Single-game testing:** Luna's four games (Swipe Card, Stay Awake, Variable Not in Scope, Microscope) are hosted through an adapter. When you open one of these scenes directly with F6, it keeps its own pause menu, and **R** retry and timer assist don't apply. Use the debug launcher for those features. In the full game they behave like every other microgame.
- **Content in progress:** several planned microgames are not started yet.

## Credits and licenses

| Name | Main role | Sub-role |
| --- | --- | --- |
| Gaeun (Luna) Yu | Technical Producer | Accessibility and Usability Design |
| Zheng (Leon) Zhou | Game Logic | Game Programming |
| Hongrui Zhao | User Interface and Input | TBD |
| Kyle Groves | Animation and Visuals | Music |
| Diego Beltran | Movement/Physics | Game Feel |
| Yutong Guo | Technical Artist | Player Onboarding and Tutorial Design |

**Art and fonts.** Everything was made by the team:
- The pixel art is generated by the Python scripts in `tools/art/` or drawn procedurally in code.
- The AggiePixel and AggieMono fonts are generated by `tools/art/gen_pixel_font.py` and `tools/art/gen_mono_font.py`.
- Campus Crossing layouts are fictional.

**Music and jingles.** By Kyle Groves, in `audio/music/`:
- Title music: an 8-bit arrangement of "Aggie Fight" composed and written by Larry Austin as performed by the University of California, Davis Marching Band, owned by the University of California, Davis (`8 bit aggienew.mp3`). 
- Gameplay music (`8 bit gameplay.mp3`).
- Jingles: win (`win.mp3`), lose (`lose.mp3`), day clear (`victory.mp3`) and game over (`gameover.mp3`).

**Exercise 1 art.** The Warrior and Bringer of Death sprites in `assets/art/microgames/Exercise1/` come from ECS 179 Exercise 1 and are used with the professor's permission. _TODO: add the original pack name, author and license._

**Engine.** [Godot Engine](https://godotengine.org) 4.7.2, MIT license.

Record the pack name, author, source link and license here for every outside asset you add. See the [asset import guidelines](docs/asset_import_guidelines.md).

## Individual competency claims

### Hongrui Zhao

#### Versioning and Team Development — Mastered

I opened [PR #3](https://github.com/Luna020204/AggieWare/pull/3) with the playable week, four microgames, and the shared HUD so the team could build on one integrated game. Luna played the full week and tested Stay Focused on Hard. She reported that the smoke-flow test passed on the reviewed commit and identified two gameplay issues that I followed up on. Stay Focused kept the same pace throughout the round, and the bike transition offered lanes without an obstacle to dodge. She merged the playable baseline and recorded the follow-ups as team tasks. [PR #3 review](https://github.com/Luna020204/AggieWare/pull/3#pullrequestreview-6008451382)

I handled SCRUM-89 and SCRUM-90 on separate branches. Each branch addressed one piece of review feedback and carried the integration checks for that change. The split gave the team a separate diff and test result for each change, with the collection suite checking how it fit into the playable week. Luna merged both follow-ups into `main`.

- **SCRUM-89 · Stay Focused.** I added a within-round spawn ramp that ends at 65% of the starting interval and kept the standard 9-, 8-, and 7-second round durations and existing miss limits. The integration check compared the first and last thirds of the round at each difficulty. The PR recorded 241 collection checks and 1,027 presentation checks with zero failures. [PR #19 and validation](https://github.com/Luna020204/AggieWare/pull/19)
- **SCRUM-90 · Bike transition.** I added lane obstacles, a clear dodge goal, and feedback for a collision. The clear route takes three seconds, and a collision adds 0.45 seconds while leaving score and lives to the game round. The checks covered a clean dodge, collision feedback, the delay, and exactly-once transition completion. The PR recorded 239 collection checks with zero failures. [PR #20 and validation](https://github.com/Luna020204/AggieWare/pull/20)

The November 23 technical record documents that the Godot import, smoke-flow check, collection checks, and presentation checks passed on the combined `main`. This checked that the two separately tested changes also worked together after integration. [Post-merge verification](https://github.com/Luna020204/AggieWare/pull/22)

I used codex help verify the PR records for this claim.

## For developers

- [Developer Guide](docs/DEVELOPER_GUIDE.md): debug launcher, editing the week, adding a microgame, running the tests and building
- [Format Standard](docs/FORMAT_STANDARD.md): the presentation rules every microgame follows
- [Architecture](docs/ARCHITECTURE.md), [Crossing Level Guide](docs/CROSSING_LEVEL_GUIDE.md), [Festival microgames](docs/festival_microgames.md), [Practice and climbing](docs/practice_and_climbing.md), [Stretches](docs/stretches.md)
- [Validation](docs/VALIDATION.md): recorded test results

| Folder | Contents |
| --- | --- |
| `scenes/core/`, `scripts/core/` | Week flow, shared microgame lifecycle, settings, input, audio |
| `scenes/microgames/`, `scripts/microgames/` | The microgames |
| `scenes/ui/`, `scripts/ui/` | Shared presentation, pause and settings UI |
| `scenes/debug/`, `scripts/debug/` | Microgame test launcher |
| `scenes/crossing/`, `addons/aggie_crossing/` | Campus Crossing levels and editor tools |
| `assets/`, `audio/`, `tools/art/` | Art, fonts, music and the scripts that generate them |
| `tools/`, `tests/` | Tests and build scripts |
| `docs/` | Design, authoring and historical records |

Historical records: the [original README](docs/AGGIEWARE_ORIGINAL_README.md), the [vertical-slice checkpoint](docs/SCRUM-52-vertical-slice-checkpoint.md) and [Hongrui's technical record](docs/individual-technical-record-hongrui.md).
