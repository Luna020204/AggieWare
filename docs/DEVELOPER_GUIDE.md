# AggieWare Developer Guide

How to test, extend and build AggieWare. For players and graders, start with the [README](../README.md).

## Debug launcher

Open `scenes/debug/microgame_launcher.tscn` and press F6. Select a game and difficulty, choose 0.5×–2× test speed, then launch. Clearing the **Prompt** checkbox skips an existing introduction for quick tests; Scope and Microscope already have no native introduction. Timer assist combines with test speed only during active play. **STOP** returns early; normal completion returns after the result interval without adding a second result banner.

```sh
godot --path . res://scenes/debug/microgame_launcher.tscn -- --microgame=swipe --difficulty=2 --speed=1.5
```

`scripts/core/microgame_catalog.gd` lists every game and their host metadata. Its factory accepts the common host protocol or wraps a native game in `NativeMicrogameSession`. The catalog supplies launcher availability; the WeekPlan separately controls the main game's order.

## Edit the week

Open `scenes/core/game_flow.tscn`, select **GameFlow**, and expand **Week Plan**. Its resource is `scenes/core/default_week.tres`.

- `WeekPlan.Stages` contains ordered day resources.
- Each `StageDefinition` has a **Title**, **Theme**, **Games**, **Randomize Games** and **Required Wins**. Enable randomization to draw from the pool after every attempt. Zero required wins defaults to the list length. Ordered days play the entire list in order.
- Each `MicrogameDefinition` sets **Id**, **Title**, **Prompt**, **Scene Path**, **Difficulty**, and **Round Seconds Override**. Zero uses the game's normal duration. A nonzero override applies to framework games; preserved native games retain their authored duration and issue a warning instead.

To add a round, extend a day's Games array, create a `MicrogameDefinition`, and assign a microgame scene path. Reorder the arrays to change the sequence. Save the resource and test with F5. Use **Make Unique** before changing duplicated resources independently. Keep at least one round per day. The flow waits for the result presentation before moving on or clearing the day at its win goal.

## Author crossing levels

Open `scenes/crossing/campus_intro.tscn` in Godot's 2D editor, or save a copy of `scenes/crossing/blank_template.tscn`. The enabled **Aggie Crossing Level Tools** plugin provides the **Campus Tools** dock and lane **Traffic Schedule** Inspector.

Place native road, obstacle, pickup, Start, and Goal nodes. A lane exposes **Direction**, **Default Speed**, **Cycle Seconds**, and **Events**. Each vehicle event sets its type, spawn time, and optional speed override. With a zero override, bicycles use the lane speed and scooters use **1.5×** that speed. Nonzero overrides are exact speeds. Vehicles move horizontally; the student can move in four directions toward the goal at the top.

Play fills the screen with the authored campus, using pixel student, bicycle, scooter, pickup, and obstacle sprites, crosswalks, trees, flowers, and library-side scenery. TIME, crossing progress, and inventory remain small unboxed indicators; pause and independent retry use the shared controls. The full-screen runtime mapping preserves fixed sprite proportions and leaves the native editor grid, object placement, and simulation geometry unchanged.

Use **Validate**, then F6 to play the authored layout. To include it in the collection:

1. Save the layout under `scenes/crossing/`.
2. Save a copy of `scenes/microgames/crossing.tscn` as its playable wrapper.
3. Set the wrapper root's **Level Scene** to the authored layout.
4. Assign that wrapper's path to a week-plan game definition.
5. Set difficulty or a duration override, save, and test F5.

Initial Variables and item Properties remain available to extensions. `scripts/crossing/game_hooks.gd` supplies variables, signals, item handlers, and vehicle registration; `extensions/crossing/coffee_pickup.gd` demonstrates a custom pickup. See the [Crossing Level Guide](CROSSING_LEVEL_GUIDE.md) for full authoring and interchange instructions.

## Add a microgame

For a new framework game, create a full-rect `Control` scene with a script extending `MicrogameBase`. This section applies to framework games, not to the preserved Luna source files.

| Hook / API | Responsibility |
| --- | --- |
| `get_round_seconds()` | Difficulty-specific active duration; normally 9 / 8 / 7 |
| `_build_ui()` | Build the pixel world and interactive objects once |
| `_reset_game()` | Restore a fresh attempt |
| `_update_game(delta)` | Advance active gameplay |
| `_on_timeout()` | Choose the outcome at the deadline |
| `_show_result(success, message)` | Cancel drags/tweens and disable controls; presentation belongs to the base |
| `_finish_round(success, message)` | Finish once and start shared result feedback |
| `show_feedback(message, color)` | Temporary central feedback for an incorrect or intermediate action |
| `can_interact()` | Gate input during introduction, pause, expiry, or completion |
| `_update_intro_progress(elapsed, duration)` | Optional establishing-scene animation or meter visibility |
| `_on_pause_changed(paused)` | Cancel transient interaction when needed |

The base owns `_ready`, `_process`, `_start_round`, `_finish_round`, introductions, results, timer assistance, and standalone pause/retry. Keep those lifecycle methods inherited. `_seconds_left` and `_round_seconds` describe active game time. The base bounds the final update to the remaining duration.

For framework games, hosts set `managed_by_flow`, `show_internal_timer`, `game_title`, `instruction_text`, `difficulty`, `duration_override`, `playback_speed`, and `result_seconds` before adding the scene. `round_completed(success)` reserves score/lives immediately; **`result_finished()`** permits navigation only after the feedback fade. `time_changed(left, total)` updates the shared timer. Framework games never route themselves or add another hosted pause/intro/result overlay. Preserved native games instead keep their own presentation and expose their original signals through the external adapter.

Use `MicrogameUI` for new framework fonts, shadows, labels, transparent buttons, and pixel canvases. Use `CardDrag` for drag/drop geometry. To integrate an existing authored game, preserve its script and scene. The catalog factory wraps a native `Control` with `round_completed`, `time_changed`, `get_round_seconds()`, `difficulty` and `show_internal_timer` in `scripts/core/native_microgame_session.gd`; no inheritance or presentation rewrite is required. Add an entry to `MicrogameCatalog` for launcher testing, and optionally add a WeekPlan entry for F5. See [Architecture](ARCHITECTURE.md).

## Verify and build

From the project directory, replace `godot` with your Godot 4.7.2 executable:

```sh
godot --headless --editor --path . --import --quit
godot --headless --path . --script res://tools/test_collection.gd
godot --headless --path . --script res://tools/test_input_routes.gd
godot --headless --path . --script res://tools/test_presentation.gd
godot --headless --path . --script res://tools/check_microgames.gd
godot --headless --path . --script res://tools/smoke_accessibility.gd
godot --headless --path . --script res://tools/test_music_tempo.gd
godot --headless --path . --script res://tools/smoke_variable_scope.gd
godot --headless --path . --script res://tools/smoke_new_microgames.gd
godot --headless --path . --script res://tools/test_festival.gd
godot --headless --path . --script res://tools/test_practice_climbing.gd
godot --headless --path . --script res://tests/crossing/test_framework.gd
godot --headless --editor --path . scenes/crossing/campus_intro.tscn -- --test-native-editor
```

`tools/smoke_flow.gd` is the smaller flow subset. `tools/capture_collection.gd` requires a graphics renderer and produces review captures. `tests/crossing/generate_samples.gd` intentionally replaces the supplied sample layouts; use it only when rebuilding those examples. Recorded results and limits belong in [Validation](VALIDATION.md).

`tools/build_web.ps1` or `tools/build_web.sh` runs the checks and exports the Web preset to `build/web/`, then packages `build/aggieware-web.zip`. Godot 4.7.2 export templates are required. The GitHub workflow builds pull requests and configured release events. Local publishing requires `-Publish` / `--publish`; itch.io publishing requires the configured `BUTLER_API_KEY` secret and `ITCH_TARGET` destination. Build scripts and templates are separate from evidence that an export was successfully validated.
