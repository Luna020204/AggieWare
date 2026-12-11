# Playtesting

This page sums up the outside playtesting of AggieWare and the changes the team made because of it. Testers are listed by number only. The filled-in observation forms keep the testers' names and are shared with the instructors on request, not in this public repository.

## What we recorded

| | |
| --- | --- |
| Observation forms completed | **2** (Tester 1 and Tester 2) |
| Goal from the project guide | 10 outside testers, one form each |
| Other feedback | Teammates reported that several fixes came from people they had play the game during development. No observation form was recorded for those sessions, so they are listed separately below and are not counted as forms. |

We did not reach 10 recorded forms. We list only the sessions we can back up.

## Recorded sessions

### Tester 1 (UC Davis student, not on the team)

Played the full week, Monday to Friday, on a desktop computer. Observed by Luna on December 7, 2026.

- **Enjoyed:** Microscope was the favorite game. The tester also liked the Davis setting (campus buildings, cows) and found it fun that student life at Davis had been turned into a game.
- **Struggled:** Mascot War was the hardest game.
- **Confused:** Each game expects the player to work out the action right away. The tester said figuring this out quickly is part of the fun.

### Tester 2 (not on the team)

Played the full week, Monday to Friday, on a laptop. Observed by Luna on December 7, 2026.

- **Enjoyed:** Campus Crossing was hard after one missed timing, but retrying felt fun and the difficulty felt right. Restarting the day after losing all lives added tension. The fast pace kept the game from getting boring.
- **Confused:** The scooter-dodging screen between games looked like an unfinished game, not a transition. Friday's last Canvas round looked the same as Monday's, so the week did not feel like it ended.

## Changes made because of the recorded sessions

| Finding | Change |
| --- | --- |
| Mascot War is the hardest game (Tester 1). | [PR #50](https://github.com/Luna020204/AggieWare/pull/50): hard-mode spawns lowered from up to 3 animals at once to up to 2. |
| The screen between games looked like an unfinished game (Tester 2). | [PR #44](https://github.com/Luna020204/AggieWare/pull/44): replaced with a short "NEXT UP" card showing the next game, lives and score. |
| Friday's last round repeated Monday's game (Tester 2). | [PR #45](https://github.com/Luna020204/AggieWare/pull/45): the week now ends by submitting AggieWare.zip, then "QUARTER OVER!" with fireworks. |
| Players must read each game's action fast (Tester 1). | No change. This is the intended microgame format, and the tester enjoyed it. |

## Other feedback-driven changes (reported by teammates, no form recorded)

These changes were made by teammates who said they came from player feedback during development. The problem column is taken from what each pull request fixes.

| Problem the change addressed | Change |
| --- | --- |
| Players could not tell which way to leave the Roundabout. | [PR #50](https://github.com/Luna020204/AggieWare/pull/50): arrow marker at the exit. |
| The Exercise 1 boss timing was easy to predict. | [PR #50](https://github.com/Luna020204/AggieWare/pull/50): the boss leaps instead of running half the time. |
| Pixel art looked blurry. | [PR #25](https://github.com/Luna020204/AggieWare/pull/25): Nearest texture filtering. |
| Stay Focused stayed equally easy for the whole round. | [PR #19](https://github.com/Luna020204/AggieWare/pull/19): thoughts appear faster as the round goes on. |
| After a loss, the same game could come right back. | [PR #27](https://github.com/Luna020204/AggieWare/pull/27): the next draw skips the previous game when it can. |
| Gameplay music and the end-of-day jingle overlapped. | [PR #30](https://github.com/Luna020204/AggieWare/pull/30): music stops before the jingle plays. |
| Players wanted to practice one game without losing lives. | [PR #26](https://github.com/Luna020204/AggieWare/pull/26): Practice mode on the title menu. |
