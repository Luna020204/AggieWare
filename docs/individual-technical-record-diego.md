# Individual Technical Record — Diego Beltran
**Role and Contribution.** My main role was supposed to be Game Feel, but I ended up filling the roles of Game Designer and Gameplay Programmer. My largest contribution is the 25 microgames that I drafted up and conceptualized, which I shared with the team. These microgames were used to divide up work between ourselves as programmers and the first batch were all implemented into the game. From there, I implemented 6 of the microgames, 2 of which came from a different batch of microgames I designed. Those microgames were Roundabout, Commute, Exercise 1, Motion Input, Attendance, and Mascot War

**Where to find it.** My microgames that I implemented can be found under their names in scripts/microgames and scenes/microgames, plus additional scripts and scenes for them in scripts/commute, scripts/exercise1, scripts/attendance, scripts/motion_input, scripts/sort, scenes/attendance and scenes/sort. Their assets which I hand made except for Exercise 1 can be found in /assets/art/microgames in the folders attendance, commute, motion_input, roundabout, and sort respectively. Note here Mascot War is internally referred to as Sort since it was reworked.

**How it works.** Each microgame works differently.
**Roundabout.** Control the bike with WASD, navigate correctly around the roundabout to where the arrow directs you. Running out of time is a loss.
**Commute.** Control the aggie car with WASD to move the car between incoming traffic. If a car hits you, it is a game over. Surviving until the end of the timer is how you win.
**Exercise 1.** The player must press the mash action at the right time when the Bringer is in front of the Warrior to win. Mistiming the input is an automatic loss, and so is the timer running out of time.
**Motion Input.** The player must input the sequence of arrows before the timer runs out of time to win.
**Attendance.** The player controls the teacher who must WASD to navigate between rows, and the mash button to shoot out attendance codes. The player must pass out codes to all students before the timer is up in order to win.
**Mascot War.** The player must use the mouse to click and drag to sort the cows and the horses into separate areas. If a cow or horse is not in their correct zone by the end of the timer, it is a loss.

**Team Connection.** My microgame storyboards were used as the basis for almost all microgames implemented into the project, except for Campus Crossing. I used the MicrogameBase class and the shared input, settings, intro/result mechanisms that were implemented as the rest of the team. I also contributed to the Microgame Catalog and added my microgames to the week system.

**Changes and Verification.** Review feedback from Luna was considered when implementing changes across my microgames in order to fit the style that Luna laid out in the style guide, and to pass the smokescreen tests Luna implemented to ensure code quality.
