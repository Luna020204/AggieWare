# Playtesting

This page sums up the outside playtesting of AggieWare and the changes the team made because of it. Testers are listed by number only. The observation forms keep the testers' names and are shared with the instructors on request, not in this public repository.

## What we recorded

| | |
| --- | --- |
| Outside testers recorded | **12** |
| Observed in person | 4 (Tester 1 and Tester 2 observed by Luna, Tester 11 and Tester 12 observed by Yutong) |
| Written feedback | 8 (Tester 3 to Tester 10), sent to the team Discord after playing |
| Goal from the project guide | 10 outside testers |

## Observed sessions

### Tester 1 (UC Davis student, not on the team)

Played the full week, Monday to Friday, on a desktop computer. Observed by Luna on December 7, 2026.

- **Enjoyed:** Microscope was the favorite game. The tester also liked the Davis setting (campus buildings, cows) and found it fun that student life at Davis had been turned into a game.
- **Struggled:** Mascot War was the hardest game.
- **Confused:** Each game expects the player to work out the action right away. The tester said figuring this out quickly is part of the fun.

### Tester 2 (not on the team)

Played the full week, Monday to Friday, on a laptop. Observed by Luna on December 7, 2026.

- **Enjoyed:** Campus Crossing was hard after one missed timing, but retrying felt fun and the difficulty felt right. Restarting the day after losing all lives added tension. The fast pace kept the game from getting boring.
- **Confused:** The scooter-dodging screen between games looked like an unfinished game, not a transition. Friday's last Canvas round looked the same as Monday's, so the week did not feel like it ended.

### Tester 11 and Tester 12 (observed by Yutong)

Full observation forms: [Tester 11](playtests/yutong-tester-1.md), [Tester 12](playtests/yutong-tester-2.md). Yutong numbered them 1 and 2 in the forms. The forms paraphrase what each tester said and mark unrecorded questions as "Not recorded".

- **Enjoyed:** Both testers found the game fun and wanted to see the ending.
- **Struggled:** The countdown felt fast, so it was easy to run out of time. Playing without a mouse was harder.
- **Confused:** Some prompts did not make the required action clear.

## Written feedback from the team Discord

Testers 3 to 10 played on their own and sent their feedback to the team Discord. Their own words are quoted below, lightly trimmed.

### Tester 3

> I think the concept is pretty fun, especially since it's based on Davis. I did feel like the Stay Focused game was a little too easy though. Even on hard it felt pretty much the same throughout the round. Also, I wasn't really sure what I was supposed to do during the biking part lol. I kept switching lanes but nothing happened. Would be cool to see more actual Davis locations too!

### Tester 4

> I played a few rounds and overall I really like it! My only thing is that the biking section between every microgame gets kinda repetitive after a while. I found myself just waiting for the next game to start. Maybe make it shorter? It would also be nice to see what game is coming up next.

### Tester 5 (laptop)

> The Canvas minigame is actually hilarious, it looks so much like the real thing. Some of the text is kinda hard to read though, especially with the timer going down. I spent most of my first attempt trying to figure out which file I was supposed to submit. Making the text bigger would definitely help.

### Tester 6

> Okay the Stay Awake game is way too relatable LMAO. I really like how you guys incorporated different parts of being a Davis student. The Peet's and Canvas games were probably my favorites. I was kinda expecting something bigger at the end though, especially after getting through Friday. It would be funny if the last assignment was submitting this game itself or something. Like actually finishing the quarter.

### Tester 7 (trackpad)

> Overall difficulty feels pretty good imo. Each game has a bit of a learning curve but usually I get it after a few tries. Mascot War on hard is lowkey brutal on a trackpad though. Sometimes there's just way too many animals coming out at once and I can't keep up. Maybe lower the max spawn by one? I still think it should be challenging since it's one of the last games.

### Tester 8

> The roundabout game confused me a little. I kept going around thinking I just had to survive until the timer ended, then realized I was supposed to leave the roundabout lol. Maybe add an arrow pointing toward the exit at the bottom? Other than that I think the controls felt pretty good. The bike games are very Davis.

### Tester 9 (rarely plays games)

> Some of the games were stressful because by the time I figured out what I needed to do I only had like 2 seconds left. Switching between mouse and keyboard also took some getting used to. Having an option to give yourself a little more time or practice each game separately would be really nice. I like that the games are short though, makes me want to keep trying.

### Tester 10

> The card swiping one took me a couple tries to figure out haha. At first I thought I just had to drag the card through the reader as fast as possible. Didn't even notice the speed bar until my second attempt. Once I figured it out it was pretty satisfying tho. Maybe make the instructions a little more obvious.

## Changes made because of playtesting

| Finding | Change |
| --- | --- |
| Mascot War is the hardest game (Tester 1). | [PR #50](https://github.com/Luna020204/AggieWare/pull/50): hard-mode spawns lowered from up to 3 animals at once to up to 2. |
| The screen between games looked like an unfinished game (Tester 2). | [PR #44](https://github.com/Luna020204/AggieWare/pull/44): replaced with a short "NEXT UP" card showing the next game, lives and score. |
| Friday's last round repeated Monday's game (Tester 2). | [PR #45](https://github.com/Luna020204/AggieWare/pull/45): the week now ends by submitting AggieWare.zip, then "QUARTER OVER!" with fireworks. |
| Players must read each game's action fast (Tester 1). | No change. This is the intended microgame format, and the tester enjoyed it. |
| Stay Focused felt the same from start to end, even on hard (Tester 3). | [PR #19](https://github.com/Luna020204/AggieWare/pull/19): thoughts appear faster as the round goes on, ending at 65% of the starting interval. |
| The biking part had no clear goal (Tester 3). | [PR #20](https://github.com/Luna020204/AggieWare/pull/20): obstacles and a shown dodge goal. Later replaced by the NEXT UP card below. |
| More real Davis locations (Tester 3). | Campus scenery in Campus Crossing ([PR #15](https://github.com/Luna020204/AggieWare/pull/15)) and a lab building walk-in for Microscope ([PR #17](https://github.com/Luna020204/AggieWare/pull/17)). |
| The biking break between games felt repetitive; show the next game (Tester 4). | [PR #44](https://github.com/Luna020204/AggieWare/pull/44): a 1.5-second NEXT UP card with the next game, lives and score. |
| Canvas text was hard to read under the timer (Tester 5). | [PR #46](https://github.com/Luna020204/AggieWare/pull/46): Canvas text raised to a 21 px minimum, with larger headings and drop area. |
| Friday should end with something bigger, like submitting this game (Tester 6). | [PR #45](https://github.com/Luna020204/AggieWare/pull/45): the last round submits AggieWare.zip, then "QUARTER OVER!" and fireworks. |
| Mascot War on hard spawns too many animals for a trackpad (Tester 7). | [PR #50](https://github.com/Luna020204/AggieWare/pull/50): at most 2 animals at once instead of 3, still hard. |
| Unclear that the Roundabout goal is to exit (Tester 8). | [PR #50](https://github.com/Luna020204/AggieWare/pull/50): an arrow at the bottom exit. |
| Needed more time, and a way to practice single games (Tester 9). | The game offers +25% / +50% Timer Assist in settings and Practice mode ([PR #26](https://github.com/Luna020204/AggieWare/pull/26)), which lets players try any game without losing lives. |
| Swipe Card's speed bar and instructions were easy to miss (Tester 10). | Commit [a988ca5](https://github.com/Luna020204/AggieWare/commit/a988ca5): a big title and instruction now show in the center before the round, and only the timer and the swipe speed meter stay on screen. |
| The countdown felt fast, and some prompts were unclear (Testers 11, 12). | Partly covered by existing options: +25% / +50% Timer Assist in settings, and the one-line instruction shown before every game. No new change before the deadline; the forms propose reviewing time limits and rewriting unclear prompts. |
| Harder to play without a mouse (Testers 11, 12). | Keyboard actions can be rebound in settings. Drag games still need a mouse or trackpad. No new change before the deadline; the forms propose comparing mouse and trackpad play. |

## Other fixes made during development (no tester record)

These fixes are listed for completeness. We have no tester record for them.

| Problem the change addressed | Change |
| --- | --- |
| The Exercise 1 boss timing was easy to predict. | [PR #50](https://github.com/Luna020204/AggieWare/pull/50): the boss leaps instead of running half the time. |
| Pixel art looked blurry. | [PR #25](https://github.com/Luna020204/AggieWare/pull/25): Nearest texture filtering. |
| After a loss, the same game could come right back. | [PR #27](https://github.com/Luna020204/AggieWare/pull/27): the next draw skips the previous game when it can. |
| Gameplay music and the end-of-day jingle overlapped. | [PR #30](https://github.com/Luna020204/AggieWare/pull/30): music stops before the jingle plays. |
