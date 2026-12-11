# AggieWare

**A week of tiny games at UC Davis.** Bike across campus, survive class, and reach the ECS 179 final. AggieWare is a fast microgame collection: each game lasts a few seconds, failing costs a life, and the pace rises as the week goes on. Every game is set somewhere real in Davis, such as Peet's, the lecture halls, the labs, the ARC and Kemper Hall.

ECS 179 (Game Development), UC Davis, Fall 2026.

| | |
| --- | --- |
| **Play in the browser** | [luna0204.itch.io/aggieware](https://luna0204.itch.io/aggieware) |
| **Final graded version** | Release [`v1.0`](https://github.com/Luna020204/AggieWare/releases/tag/v1.0), commit [`90c1f77`](https://github.com/Luna020204/AggieWare/commit/90c1f77). This is the build on itch.io. Later commits on `main` change documentation only. |
| **Design document** | [Microgame Design Document](https://docs.google.com/document/d/17xNlQAjnPXnRjbPiKi4V15vJ7XvyFsQU2UNuY1-Iccg/edit?tab=t.0), [Format & Design Standard](docs/FORMAT_STANDARD.md), [Architecture](docs/ARCHITECTURE.md) |
| **Individual Technical Records** | [Luna](docs/individual-technical-record-luna.md), [Hongrui](docs/individual-technical-record-hongrui.md), [Kyle](docs/individual-technical-record-kyle.md), [Leon](docs/individual-technical-record-zheng.md), [Yutong](docs/individual-technical-record-yutong.md) |
| **Press kit** | [docs/PRESS_KIT.md](docs/PRESS_KIT.md) (description, features, screenshots, team) |
| **Trailer (1 min)** | [docs/press/aggieware-trailer.mp4](docs/press/aggieware-trailer.mp4) (58 s, recorded from the `v1.0` build) |
| **Playtesting** | [docs/PLAYTESTING.md](docs/PLAYTESTING.md) |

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

**Exercise 1 art.** The Warrior and Bringer of Death sprites in `assets/art/microgames/Exercise1/` come from ECS 179 Exercise 1 course materials and are used with the professor's permission. The original art is by Clembod ([clembod.itch.io](https://clembod.itch.io)).

**Engine.** [Godot Engine](https://godotengine.org) 4.7.2, MIT license.

Record the pack name, author, source link and license here for every outside asset you add. See the [asset import guidelines](docs/asset_import_guidelines.md).

## Individual competency claims

Some members keep their claims in separate files:

- [Luna (Gaeun Yu)](docs/competency-claims-luna.md)
- [Leon (Zheng Zhou)](docs/competency-claims-zheng.md)
- [Yutong Guo](docs/competency-claims-yutong.md)

Hongrui's, Kyle's, and Diego's claims follow below.

### Hongrui Zhao

#### Versioning and Team Development — Mastered

I opened [PR #3](https://github.com/Luna020204/AggieWare/pull/3) with the playable week, four microgames, and the shared HUD so the team could build on one integrated game. Luna played the full week and tested Stay Focused on Hard. She reported that the smoke-flow test passed on the reviewed commit and identified two gameplay issues that I followed up on. Stay Focused kept the same pace throughout the round, and the bike transition offered lanes without an obstacle to dodge. She merged the playable baseline and recorded the follow-ups as team tasks. [PR #3 review](https://github.com/Luna020204/AggieWare/pull/3#pullrequestreview-6008451382)

I handled SCRUM-89 and SCRUM-90 on separate branches. Each branch addressed one piece of review feedback and carried the integration checks for that change. The split gave the team a separate diff and test result for each change, with the collection suite checking how it fit into the playable week. Luna merged both follow-ups into `main`.

- **SCRUM-89 · Stay Focused.** I added a within-round spawn ramp that ends at 65% of the starting interval and kept the standard 9-, 8-, and 7-second round durations and existing miss limits. The integration check compared the first and last thirds of the round at each difficulty. The PR recorded 241 collection checks and 1,027 presentation checks with zero failures. [PR #19 and validation](https://github.com/Luna020204/AggieWare/pull/19)
- **SCRUM-90 · Bike transition.** I added lane obstacles, a clear dodge goal, and feedback for a collision. The clear route takes three seconds, and a collision adds 0.45 seconds while leaving score and lives to the game round. The checks covered a clean dodge, collision feedback, the delay, and exactly-once transition completion. The PR recorded 239 collection checks with zero failures. [PR #20 and validation](https://github.com/Luna020204/AggieWare/pull/20)

The November 23 technical record documents that the Godot import, smoke-flow check, collection checks, and presentation checks passed on the combined `main`. This checked that the two separately tested changes also worked together after integration. [Post-merge verification](https://github.com/Luna020204/AggieWare/pull/22)

I used codex help verify the PR records for this claim.

### Kyle Groves

#### Versioning and Team Development - Mastered

To help streamline our teams design process given our choice to divide our work into independent microgames, I created the initial rough depictions of how each microgame might be implemented with a set of fixed and consistent visuals that they would share, pictured in our [Initial Plan](https://docs.google.com/document/d/1BoU44H16zaN8v7FsU7HjTc198sba5DqRgL9o7QBUgIY/edit?tab=t.0) as well as a at the bottom of the eventual [Microgame Design Document](https://docs.google.com/document/d/17xNlQAjnPXnRjbPiKi4V15vJ7XvyFsQU2UNuY1-Iccg/edit?tab=t.0) which Diego and I created based off of our discussions to provide a more specific set of text guidelines for the team to follow in their implementation. (The cleaner designs with the black background were Diego's later microgame ideas that we used to fill out our catalogue after establishing exactly what we wanted to implement, my initial rough designs are the ones with the white backgrounds.) In this doc we outlined things such as the simplistic, usually one button or motion control scheme, universal timer display, consistent microgame timeframe, easy-medium-hard difficulty versions, and short header text to tell the player what to do which buttons to press to give our first set of microgames a basic structure to build on before the later implemented ones could use them as templates for the system. This kind of communication was incredibly crucial in making sure that the final product of our game felt cohesive under one style of design rather than feeling like a hodgepodge of disconnected ideas with different design intents.

#### Design Context - Mastered

In commit [45c6904](https://github.com/Luna020204/AggieWare/pull/28/changes/45c6904b87c6a5f825a2915f03922349019d7aec#diff-be608594d1709f6d84b756765af45f0a9aab3399e98bb8d2a83a708e7005fb55), my original audio manager implementation. In lines 15, 80-83, and 131-132 in scripts/core/audio_manager.gd I implemented the system that scales the 'intensity' of the music with the players progress within the given gameplay week, providing a sense of scaling intensity to the gameplay to compliment the system that increases the difficulty of each microgame. This concept is something I borrowed from the broader design contexts of a lot of games I've played, though the one that immediately comes to mind is the classic Mario timer. If you've ever played a traditional Mario game, you know that when the timer in the top left hits 100 seconds the music suddenly becomes much faster, a very unsubtle indicator that the player should hurry up. Pitched up and sped up music as such have a history of being associated with haste and heightened intensity, so my implementation of the progressively scaling music is meant to take advantage of that knowledge and create a passive growing sense of urgency within the player. Likewise, in commit [2dabfa3](https://github.com/Luna020204/AggieWare/pull/30/changes/2dabfa38fd0a258bb8a4e09a3fab270872db2cee) I added the jingles for microgame win, microgame loss, stage clear/victory, and game over into the audio library and their relevant locations in scripts/core/game_flow.gd. These similarly are adaptations I've gleaned from the larger design contexts of other games I've played. Taking Mario as an example again, jingles play when you take damage, eat a mushroom, clear the stage by grabbing the end flag, or getting a game over. These are classic feedback sounds that players are used to hearing as part of a game, so simply by adding a basic version of them here to correspond with player actions I'm able to take advantage of that context to provide something familiar and immediately recognizable as success or failure. As an additional note, though this is something harder to visualize with words, the context around what these types of music normally sound like is also hugely beneficial for conveying the emotion I want in my orchestrations. Victory and success are often characterized by brighter instrumentations and major keys, while failure or negative feedback often correspond to instruments with a darker tone and minor keys. The jingles I made take advantage of this precedent, with the victory and stage clear themes featuring the bright and high voice of the trumpet in the major key to elicit that familiar sound of triumph while the failure and game over jingles use the lower and darker trombone as the primary voice and are modulated in a minor key, allowing for an effective audio shorthand that clearly conveys the desired effect by taking advantage of the traits that are familiar to our ear because they are often used within that same context.

#### Interaction design - Mastered

The largest part of my role in this project was in the creation and implementation of the audio. In commit [2dabfa3](https://github.com/Luna020204/AggieWare/pull/30/changes/2dabfa38fd0a258bb8a4e09a3fab270872db2cee) I added the audio files for the music and jingles the games uses in audio/music and altered scripts/core/game_flow.gd to implement each of the newly added jingles into their respective contexts, creating haptic feedback for the player whenever they won or lost a minigame as well as a larger fanfare of celebration or defeat when they cleared a whole day or received a game over. The jingles in particular were hugely important to the overall feel of the game, popping in intermittently between the chaos of each minigame to provide a small tangible reward or discouragement for success or failure. This small bit of juice felt hugely impactful in each of my playtests for making the game more fun to play as a whole, with the jingles providing an impactful way of giving direct feedback to the player about their performance when combining with the text and other visual elements that are baked into the core loops present in each microgame. Additionally, another core component of this interactivity in audio comes from commit [45c6904](https://github.com/Luna020204/AggieWare/pull/28/changes/45c6904b87c6a5f825a2915f03922349019d7aec#diff-be608594d1709f6d84b756765af45f0a9aab3399e98bb8d2a83a708e7005fb55), my original audio manager implementation. In lines 15, 80-83, and 131-132 in scripts/core/audio_manager.gd I implemented the system that scales the 'intensity' of the music with the players progress within the given gameplay week, providing a sense of scaling intensity to the gameplay to compliment the system that increases the difficulty of each microgame. This small touch also proved very effective in creating a sense of urgency in the game, since even if the player were to find a later section not particularly difficult the heightened stress within the soundtrack serves as a function to make them feel more engaged and invested, since their progress through the game, and thus their interaction with the systems, corresponds with the escalating urgency of the audio.

#### Debugging and Testing - Developed

Over the course of my project implementation I addressed several bugs and unintended functions of my work. In commit [e80bd41](https://github.com/Luna020204/AggieWare/pull/30/changes/e80bd418c92d170ea79295329647d4f1f5d4a7e6) I created new implementation in my audio manager code to fix a bug that made the gameplay music continue playing over the game over and stage clear jingles when it was supposed to be silent. I did this by adjusting the functions of the _play_sage_clear, _play_game_over and _play_jingle functions, hard coding the gameplay music to stop when each of them played and only resume after they had completed or not resume at all in the case of a game over, which was easier to implement. 

#### Game Design Reasoning - Mastered

In commit [](https://github.com/Luna020204/AggieWare/pull/39/changes/32624c7948860219958544476e4116b85bb46474) I iterated on the initial simplified implementation of my batter up microgame by adding more complexity and scaling difficulty to its harder variations. In this commit I added variance to the speed of the pitch meant to throw off the player which would have further increased variance at higher difficulties, as well as implemented a 30% chance for the pitch to be thrown at an inverted angle from the normal animation, further increasing the visual complexity. The general design of the game overall was to be very pick up and play, with each microgame meant to not be incredibly challenging as they're each a small part of a broader game that the player won't spend individual time on. At the same time, it is important that each game still feel noteworthy and unique, and that's why this change in implementation is important. There are many microgames in our catalogue that are similar single button presses or timing checks, so the most important thing when it came to how I wanted to revise batter_up was around its theming. These changes were done in equal parts to make the game more difficult and interesting but also to make it feel more like baseball, the thing it's trying to evoke. Different ball speeds, changing angles, etc. While not perfectly emulating the game, these small changes performed a big role in transforming the microgame into a valid and noteworthy approximation. The player's net experience is mostly unchanged, but now they come away from it feeling like they've hit a curveball or a changeup rather than just having pressed a button at the right time.

#### Evaluation and Iteration - Developed

In commit [](https://github.com/Luna020204/AggieWare/pull/39/changes/32624c7948860219958544476e4116b85bb46474) I iterated on the initial simplified implementation of my batter up microgame by adding more complexity and scaling difficulty to its harder variations. In this commit I added variance to the speed of the pitch meant to throw off the player which would have further increased variance at higher difficulties, as well as implemented a 30% chance for the pitch to be thrown at an inverted angle from the normal animation, further increasing the visual complexity. While the initial implementation of the game was functional, it felt stiff and unfun. This iteration solidified my already functional implementation by turning the microgame into a genuinely fun and somewhat challenging experience rather than a very predictable timing simulator. 

### Diego Beltran

#### Design Context - Mastered
  When designing the microgames that my team would implement, my biggest source of inspiration, as our project "AggieWare" would imply, was WarioWare. As such, I spent meaningful time the decisions that went into the design of a WarioWare microgame before meeting with the time to outline a standard implementation guideline that our microgames should follow. From my observations and playtests, WarioWare microgames are incredibly quick, on average being 4-5 seconds long, only requiring one input (which is displayed to the player so they know roughly how to play), and the gameplay of the microgame is understandable at a glance. So to adapt this design context into AggieWare, I decided to make some changes. These microgames are too micro, which works for WarioWare, whose games contain 100-200 microgames each, but if I applied that directly into the microgame design of AggieWare, we would've had very little meat on the bones of the game, especially if we only kept to the 25 microgames that I drafted up personally for the team to use.
  So when adapting this context into Aggie, when designing the team's microgames, I made the decision that the pace of the microgames would be a bit slower than WarioWare's. The theme of the microgames were all meant to reflect some aspect of UCD life, be it based on extracurriculars, daily life, or majors at UCD. This was done so that the mechanics of a microgame could be made understandable to the player. For example, the microgame Textbooks has a student holding stack of textbooks stumbling back and forth, the player can intuit to use the arrow keys to fix the student's balance based on the design of the scenario. The visuals told the player the story of the microgame and provided the intuition to use the arrow keys to help the student balance. The timer being longer than WarioWare's 4-5 seconds, allowed the microgame to be more challenging to the player, requiring the player to prove themselves by balancing the textbooks longer. As I mentioned earlier, this is beneficial since it maintains the spirit of a microgame, but the slightly longer timer challenges the player more, and cause result in the player losing, driving up more playtime as they retry to hopefully do better than their last attempt. Had we committed to a timer as short as 4-5 seconds, this microgame would be significantly easier and more of a footnote in the player's mind. If the timer was too long, a microgame could get annoying for the player to play through, especially if they're playing through week system which would require playing multiple microgames in a row, making a failure far more punishing to the player since they have to play through long microgames. Thus, I think the pace I envisioned when designing the microgames for AggieWare was a perfect pace for adapting this context into our final project. 

#### Game Design Reasoning - Mastered
  When thinking about how I would do the game design for the microgames, my main thought process was how would I design group of microgames, which are simple by nature, to feel distinct from one another? I decided that I was take full advantage of our control scheme, to draft up microgames taking advantage of the possible control styles while keeping the microgames simple, and challenging the player through scaling the microgame with the different difficulties. My thought process and design for the microgames can be seen in the following documents: [Microgames](https://docs.google.com/document/d/17xNlQAjnPXnRjbPiKi4V15vJ7XvyFsQU2UNuY1-Iccg/edit?usp=sharing), [Microgames 2 & Control Styles](https://docs.google.com/document/d/1to7Cuza-7SMoUYW2jeZO1eHNzwSiUuEu26NDdSrL1OQ/edit?usp=sharing) and [Microgame Dev 2](https://drive.google.com/file/d/1c87Baai9I6F8Hi9Z3xue5vzWw1KPLy_F/view?usp=sharing).
  My reasoning was to design and categorize microgames by their control schemes, with those control schemes being keyboard based ones like using WASD, Mashing a key, timing an input at the right time, using WASD + mash, using the arrow keys to wiggle, using the mouse to click, using the mouse to click and drag, using the mouse to swipe, etc. By doing this, I would testing the player using the full breadth of the controls they had available to them. The original idea was for the earlier minigames to use the more rudimentary control styles such as just WASD, or just a mouse click in order to ease the player into the gameplay of AggieWare, while gradually introducing harder controls and ways to use said controls as they progress deeper into the week. 
  For example, using the microgames I had to code into the final project I can illustrate what I mean. Roundabout is a simple microgame using WASD, simply taking the bike around a circle. Then Commute also uses WASD, but introduces obstacles with other cars that result in game overs if the player the hits them. That is an escalation of the control scheme since Roundabout is an earlier microgame also in a vehicle, so the player when they see Commute should know to use WASD, and now is challenged to weave through obstacles while they're being pushed by the camera. The microgame Attendance, is a later microgame, that is a WASD + Mash/Action input game. Now the player is using WASD for movement like Roundabout and Commute, but now is required to mash to hand out attendance codes to students. This also adds an additional resource management layer by having a limited quantity of codes. So this later microgame is using WASD for movement, requiring some precision from the player to shoot the codes, requires some resource management to prevent spam, and has to be down by the timer's end. My other 3 microgames tackled control schemes other teammembers handled. Exercise 1 is a timed input microgame, requiring the player to hit the action button at the right time. Unlike other timed microgames, this is one-time chance, challenging the player to get it right right-away. Mascot War acts somewhat like the final boss, and is hardest click and drag game. Previous microgames involved the use the mouse to click or drag things, but Mascot War makes a hectic situation that requires the player to click and drag the spawning cows and horses into their own respective zones, forcing the player to have good spatial awareness and think quickly before the timer This evolution of control scheme as the game progresses was my idea when planning the microgames. I think it'd make a worse experience had all the microgames used the same control schemes since it feel more monotaneous and boring. It also required this sort of escalation because keeping it super simple would lead to a boring experience. 
  Even with the microgames following this philosophy of evolving the controls alongside player experience, more variety was added through the difficulty system, which would assign a difficulty to the microgame depending on how late in the level pool they appear. Each one of my implemented microgames, particularly the ones meant to appear in later levels feature a difference to keep the player on their toes. For example, Mascot War's spawn rates change from 1 spawn at game start (easy) -> 1 spawn at game start and 1 spawn 2s into the game (50% chance to spawn a batch of 1 or 2 mascots, medium) -> 1 spawn at game start and 1 spawn 2s into the game and 1 spawn 4s into the game (75% for a spawn to be a batch of 2 mascots, 25% to only be a batch of 1). This challenged the player in a familiar way, not introducing new mechanics, but tightening the gameplay to force to player to act skillfully.
  I believe that all together, this made a very dynamic feeling progression my microgames and the microgames my teammates implementing using my microgame concepts. Without considering all of this, the microgames could've felt very hollow and lacking on their own.

#### Versioning and Team Development - Mastered
To kickstart the project after the Initial Plan, I organized to assemble the team to finalize the details of our microgames and overall game plan. Through our team's discussions, which mainly led by Kyle and I, we decided upon the general rules our microgames and system will follow. We established universally the control scheme that microgames must use, the timer for the microgames, how simple microgames should be, difficulty scale for each microgame, and each level being themed towards a specific day/activities for microgames. I took a step further, inspired by Kyle's storyboard for a mock-up microgame in the Initial Plan, to conceptualize and sketch out 25 microgames so the team can divide the work easily between ourselves and have a start pointing for programming the microgames. By doing this, the team was able to have a consistent standard for what a microgame should be, and were all able to get started implementing the games into the projectile. This was important to get done and addressed early, otherwise we could've ended up with various design philosophies clashing resulting in a workflow and game that felt disjointed. The design document containing Kyle and I's guidelines for a microgame and the concept/story board for the microgames can be found in the [Microgames](https://docs.google.com/document/d/17xNlQAjnPXnRjbPiKi4V15vJ7XvyFsQU2UNuY1-Iccg/edit?usp=sharing) design document.
  Additionally, like the rest of the time, I created branches off of main to develop our microgames independently of each other to prevent any sort of code conflicts which had to adhere to Luna's smokescreen tests in order to qualify to be merged into the main branch of the project, where I made edits to my branches when needed to fulfil the standards that we agreed upon.

#### Evaluation and Iteration - Developed
  When implementing the microgames I was assigned to code, Roundabout, Commute, Exercise1, Motion Input, Mascot War and Attendance, I had to make various changes upon playtests and pushes to my branch. Mascot War in my team notoriously had difficulty issues regard spawn rates, so I had go through several iterations trying to balance it as a difficult final microgame but making it fair to player on bad luck spawns and bounces. Exercise 1 was initially too simple for a final week game, so with feedback I decided to speed up the Bringer's attack, make the Warrior's attack a fail if not timed correctly, and added a mix-up to the Bringer's charge involving a jump which is reactable enough to swing at, but does mix up the timing. Across all the microgames, less specifically, but I did have to undergo various code rewrites when I found things not working as intended, such as Attendance's students spawning outside of range, or the hitboxes of the cars in Commute having unfair feeling ranges.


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
