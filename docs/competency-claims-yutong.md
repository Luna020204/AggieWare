# Final Project Competency Claims — Yutong Guo

My main role on AggieWare was **Technical Artist**, with **Player Onboarding and Tutorial Design** as my sub-role. My work covered character animation, the asset import pipeline, tutorial behavior, Practice mode, four microgames, and supporting documentation.

This document includes all eight Jira tasks assigned to me. It distinguishes submitted implementations from features merged into the final game. Integration status reflects GitHub as checked on December 11, 2026; some Jira statuses and older comments have not been updated to match later merges.

## Complete Contribution Record

| Jira task | Work contributed | Evidence | Integration status |
| --- | --- | --- | --- |
| [SCRUM-22](https://luna0204.atlassian.net/browse/SCRUM-22) | Stretches pose-matching microgame, generated ARC artwork, difficulty scaling, tests, and lineup documentation | [PR #34](https://github.com/Luna020204/AggieWare/pull/34) | Merged; final lineup places it on Thursday, ARC Day |
| [SCRUM-33](https://luna0204.atlassian.net/browse/SCRUM-33) | State-driven player animation controller, difficulty-based animation speed, demo, tests, and integration documentation | [PR #2](https://github.com/Luna020204/AggieWare/pull/2) | Implementation submitted; PR remains open |
| [SCRUM-35](https://luna0204.atlassian.net/browse/SCRUM-35) | Asset folders, naming conventions, image/audio import settings, workflow, and licensing guidance | [PR #1](https://github.com/Luna020204/AggieWare/pull/1) | Merged; guidelines subsequently updated with team pixel-art conventions |
| [SCRUM-42](https://luna0204.atlassian.net/browse/SCRUM-42) | Monday tutorial with an explicit readiness step, control instructions, and a first-failure lives explanation | [PR #23](https://github.com/Luna020204/AggieWare/pull/23) | Implementation submitted; PR remains open |
| [SCRUM-43](https://luna0204.atlassian.net/browse/SCRUM-43) | Practice menu, game and difficulty selection, replay, and isolation from weekly progression | [PR #26](https://github.com/Luna020204/AggieWare/pull/26) | Merged |
| [SCRUM-69](https://luna0204.atlassian.net/browse/SCRUM-69) | Individual technical record describing roles, implementation, evidence, team connections, changes, and sources | [PR #38](https://github.com/Luna020204/AggieWare/pull/38), [PR #42](https://github.com/Luna020204/AggieWare/pull/42) | Merged, including the final Thursday lineup correction |
| [SCRUM-75](https://luna0204.atlassian.net/browse/SCRUM-75) | Position Lock and Shield Break, generated Kemper Hall artwork, difficulty scaling, tests, and review revisions | [PR #24](https://github.com/Luna020204/AggieWare/pull/24) | Merged |
| [SCRUM-83](https://luna0204.atlassian.net/browse/SCRUM-83) | ARC Rock Climbing, rotation/grab interaction, difficulty scaling, generated artwork, and tests | [PR #26](https://github.com/Luna020204/AggieWare/pull/26) | Merged |

## Competency Claims

| Competency | Domain | Level requested | Main evidence |
| --- | --- | --- | --- |
| Game Systems | Design | Developed | Animation state logic, four microgames, and Practice session management |
| Code Standards and Review | Software Engineering | Developed | Asset pipeline documentation, shared interfaces, regression tests, and technical review revisions |
| Versioning and Team Development | Software Engineering | Developed | Task-linked PRs, integration coordination, documentation, and accurate delivery-status reporting |
| Evaluation and Iteration | User Experience | Developed | Readability and presentation revisions, Practice mode, and the submitted Monday onboarding implementation |

## 1. Game Systems — Developed

### Character animation — SCRUM-33

In [PR #2](https://github.com/Luna020204/AggieWare/pull/2), I submitted a reusable animation controller for idle, biking, typing/mashing, success, and failure states. Repeated activity updates do not restart the current animation. Success and failure lock the outcome until reset, and difficulty affects animation playback speed.

The implementation includes a demo scene, original placeholder artwork, automated tests, and integration documentation. Its intended connection to the controllable character system remains pending. This is submitted programming work, not a feature already integrated into the final game.

### Four microgames — SCRUM-22, SCRUM-75, SCRUM-83

- **Position Lock:** Move a camera frame to keep a moving vessel enclosed continuously for 0.65 seconds. Escaping the frame resets progress; higher difficulty increases target motion.
- **Shield Break:** Aim and fire at a shield. Misses do not cause damage, and the required hit count increases across difficulty levels.
- **ARC Rock Climbing:** Rotate the climber and grab highlighted holds before time expires. Higher difficulty adds holds, increases swing, and narrows targets.
- **Stretches:** Drag highlighted limbs to match the coach’s pose. Difficulty increases the controlled limbs from two to four and tightens angular tolerance. Holding the required pose for 0.35 seconds wins.

These implementations are linked in [#24](https://github.com/Luna020204/AggieWare/pull/24), [#26](https://github.com/Luna020204/AggieWare/pull/26), and [#34](https://github.com/Luna020204/AggieWare/pull/34).

### Practice mode — SCRUM-43

Practice uses the existing `MicrogameCatalog` to instantiate a selected game at a selected difficulty. Players can replay or return to the menu without affecting weekly lives, score, or progression.

### Engineering choices

Stretches compares wrapped angular differences, so poses across the −π/π boundary are evaluated correctly. Its short continuous hold requirement prevents momentary alignment from immediately winning.

Practice uses a run token to reject callbacks from older sessions. Deferred cleanup checks that token again before removing a scene, protecting a newly started replay.

The animation controller changes sprite playback speed rather than global game time, keeping animation pacing separate from the rest of the game.

### Scope and limits

I reused the team’s shared lifecycle and catalog rather than authoring those systems. Stretches uses its own articulated pose rig; it does not currently reuse the unmerged SCRUM-33 animation controller. The microgames use three explicit difficulty tiers rather than adaptive difficulty.

## 2. Code Standards and Review — Developed

### Asset import pipeline — SCRUM-35

I documented asset organization, naming, image and audio import settings, and an import checklist in [the asset import guidelines](https://github.com/Luna020204/AggieWare/blob/main/docs/asset_import_guidelines.md).

The guidelines distinguish image import settings from display settings: lossless compression and disabled mipmaps are import choices, while nearest filtering is configured on the displaying node or a shared parent. They also cover audio looping, preserving asset-pack license files, crediting external sources, and excluding the generated `.godot/` cache.

Following Luna’s guidance, the document was updated to include the team’s generated-art workflow: Python/Pillow scripts, 256×144 backgrounds, 5× display, nearest filtering, and AggiePixel font sizes in multiples of seven.

### Applying technical review — SCRUM-75 and SCRUM-83

For #24, Luna requested a real Davis setting, generated pixel art, grid-aligned sprite movement, reduced HUD clutter, and unobstructed intro text. I revised the festival games to use a Kemper Hall workstation and addressed the remaining pixel-signage and shield-placement feedback. Her [approval review](https://github.com/Luna020204/AggieWare/pull/24#pullrequestreview-6126612050) confirms the fixes and passing checks.

For #26, I replaced the ARC sign’s default font with pixel glyphs and hid the HOLDS meter during the intro. Luna’s [follow-up review](https://github.com/Luna020204/AggieWare/pull/26#pullrequestreview-6126612508) confirms both corrections.

### Testing and maintainability

Dedicated tests accompany the festival games, Practice/Climbing, Stretches, animation controller, and onboarding submissions. They cover relevant outcomes, difficulty, input gating, pause, replay, and state transitions. Tests for open PRs demonstrate the submitted implementation; they do not establish integration into the final build.

### Engineering choice and limits

Reusing shared interfaces reduces duplicated lifecycle logic, while keeping original art generators alongside their output makes the asset workflow reproducible. My strongest review evidence is applying detailed feedback to my own submissions. I do not claim ownership of the team-wide review process or shared test framework.

## 3. Versioning and Team Development — Developed

### Task-based submissions

My work is traceable through Jira and separate PRs: asset guidelines (#1), animation (#2), onboarding (#23), festival games (#24), Practice/Climbing (#26), Stretches (#34), and the technical record and correction (#38 and #42).

PR descriptions and Jira updates identify implementation scope, validation, and outstanding review or integration work. The distinction matters because Jira marks some tasks complete even though their PRs remain open.

### Integration coordination

Several contributions touched shared catalog, weekly-pool, build, and test files. I followed the team’s requested sequence and revised my contributions as the lineup changed.

For Stretches, I supplied the requested Wednesday pool entry, catalog label, and README information. Luna [approved that revision](https://github.com/Luna020204/AggieWare/pull/34#pullrequestreview-6214460794) and then moved the ARC games together to Thursday during final integration. I updated my technical record in #42 to reflect the final arrangement.

### Technical documentation — SCRUM-69

My [individual technical record](https://github.com/Luna020204/AggieWare/blob/main/docs/individual-technical-record-yutong.md) documents my main role and sub-role, implementation locations, engineering choices, connections to teammates’ systems, review changes, and asset sources. It also distinguishes merged work from the animation and onboarding branches that remain open.

### Decision and limits

I maintained a distinction between my submitted changes and the final team integration. Luna led the combined integration and release work; I am claiming contribution-level versioning, documentation, and coordination rather than whole-team release ownership.

## 4. Evaluation and Iteration — Developed

### Monday onboarding — SCRUM-42

In [PR #23](https://github.com/Luna020204/AggieWare/pull/23), I submitted a Monday tutorial that waits for an explicit “I’M READY” action before starting gameplay and the timer. Canvas teaches dragging and submitting, Crossing displays current movement bindings, and the first failed tutorial round explains the remaining lives.

Teaching is enabled for the selected Monday rounds through their definitions. Automated tests cover readiness, input, pause, timing, life loss, and remapped controls.

This work supports my onboarding sub-role, but the PR remains open. No human novice playtest is claimed, and I do not present it as a shipped tutorial.

### Practice — SCRUM-43

Practice gives players a way to select and repeat a game at a chosen difficulty without risking their weekly progress. Tests check replay behavior and separation from week state. This supports learning through repetition, though I have not measured its effect on novice performance.

### Review-driven iteration — SCRUM-75, SCRUM-83, SCRUM-22

| Identified problem or request | Revision | Evidence |
| --- | --- | --- |
| Generic festival scenery did not match the campus setting | Replaced the starfield with a Kemper Hall workstation and generated pixel assets | #24 review and follow-up |
| Repeated control hints cluttered play; objects overlapped intro text | Simplified gameplay meters and repositioned objects | #24 approval |
| Sign lettering looked thin and blurry | Replaced default-font lettering with team pixel glyphs | #24 and #26 approvals |
| Climbing’s HOLDS meter appeared during the intro | Delayed the meter until gameplay | #26 approval |
| Stretches needed inclusion in the weekly lineup and documentation | Added the requested pool entry, catalog day, and README information; later corrected the technical record for Thursday | #34 and #42 |

### Evaluation and limits

These changes address specific problems identified through teammate playtesting and review. Automated tests provide additional evidence about behavior, but they do not replace usability observations. I am not claiming a formal external-user study or measured learning improvements.

## Sources and Collaboration

My game artwork uses generated/procedural assets and the team’s pixel-glyph conventions. Shared fonts, music, and other contributors’ assets retain their project credits. The asset guidelines explain how to record outside sources and licenses.

My games and Practice mode reuse shared systems developed by teammates. Luna supplied presentation guidance and led final integration. Those contributions are distinguished from my own tasks above.

## Assistance

I used OpenAI Codex to assist with code implementation, testing, and documentation.
