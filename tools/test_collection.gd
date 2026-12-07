extends SceneTree
## Collection integration checks. No test framework dependency.
## godot --headless --path . --script res://tools/test_collection.gd

const GAME_PATHS := {
	"stretches": "res://scenes/microgames/stretches.tscn",
	"position_lock": "res://scenes/microgames/position_lock.tscn",
	"shield_break": "res://scenes/microgames/shield_break.tscn",
	"rock_climbing": "res://scenes/microgames/rock_climbing.tscn",
	"canvas": "res://scenes/microgames/canvas.tscn",
	"schedule_builder": "res://scenes/microgames/schedule_builder.tscn",
	"stay_focused": "res://scenes/microgames/stay_focused.tscn",
	"gates": "res://scenes/microgames/gates.tscn",
	"crossing": "res://scenes/microgames/crossing.tscn",
	"variable_scope": "res://scenes/microgames/variable_scope.tscn",
	"swipe_card": "res://scenes/microgames/swipe_card.tscn",
	"stay_awake": "res://scenes/microgames/stay_awake.tscn",
	"microscope": "res://scenes/microgames/microscope.tscn",
	"commute": "res://scenes/microgames/commute.tscn",
	"roundabout": "res://scenes/microgames/roundabout.tscn",
	"exercise1": "res://scenes/microgames/exercise1.tscn",
	"motion_input": "res://scenes/microgames/motion_input.tscn",
	"textbooks": "res://scenes/microgames/textbooks.tscn",
	"basketball_hoop": "res://scenes/microgames/basketball_hoop.tscn",
	"avoid_scooter": "res://scenes/microgames/avoid_scooter.tscn",
	"hurdle_dash": "res://scenes/microgames/hurdle_dash.tscn",
	"batter_up": "res://scenes/microgames/batter_up.tscn",
	"attendence": "res://scenes/microgames/attendence.tscn",
	"sort": "res://scenes/microgames/sort.tscn",
}
const NATIVE_KINDS := ["variable_scope", "swipe_card", "stay_awake", "microscope"]
const DRIVER := preload("res://tools/microgame_test_driver.gd")
const PAUSE_SCRIPT := "res://scripts/ui/settings_pause_menu.gd"
const HUD_SCRIPT := "res://scripts/ui/game_hud.gd"
var checks := 0
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	await _run_suite(true)

func _run_suite(thorough: bool) -> void:
	# A script error must fail CI rather than leave an idle SceneTree running.
	create_timer(25.0, true).timeout.connect(func() -> void:
		push_error("Collection tests exceeded their deadline.")
		quit(1))
	if thorough:
		_test_input_contract()
		await _test_round_lifecycle()
		await _test_individual_mechanics()
		await _test_textbooks_and_basketball_hoop()
		await _test_avoid_scooter()
		await _test_custom_scene_instruction()
		await _test_native_host_lifecycle()
	await _test_day_pools()
	await _test_week_flow()
	await _test_friday_boss_gauntlet()
	await _test_failure_and_stale_callbacks()
	if thorough:
		await _test_crossing_pause_and_collision()
		await _test_bike_obstacles()
	print("Collection checks: %d; failures: %d" % [checks, failures])
	if failures == 0:
		print("COLLECTION_TESTS_OK" if thorough else "FLOW_SMOKE_OK")
	# Do not overwrite a failing assertion's exit status with a later quit(0).
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> bool:
	checks += 1
	if condition:
		print("PASS: " + message)
	else:
		failures += 1
		push_error("FAIL: " + message)
	return condition

func _test_input_contract() -> void:
	var actions: Variant = root.get_node("InputActions")
	var action: StringName = actions.ACTION_RIGHT
	var original := InputMap.action_get_events(action)
	InputMap.action_erase_events(action)
	var custom := InputEventKey.new()
	custom.physical_keycode = KEY_J
	InputMap.action_add_event(action, custom)
	actions._ensure_default_actions()
	var updated := InputMap.action_get_events(action)
	_check(updated.size() == 1 and updated[0] is InputEventKey and updated[0].physical_keycode == KEY_J, "Input bootstrap preserves customized bindings")
	_check(actions.action_label(action) == "J", "Custom physical key labels show J without engine-only suffixes")
	_check(actions.action_label(actions.ACTION_RETRY) == "R", "Default retry key label is the readable letter R")
	InputMap.action_erase_events(action)
	for event: InputEvent in original:
		InputMap.action_add_event(action, event)
	_check(InputMap.has_action(actions.ACTION_LEFT) and InputMap.has_action(actions.ACTION_PAUSE), "Shared movement and pause actions exist")

func _mount_game(kind: String, managed := true, intro_seconds := 0.0, difficulty := 0) -> Variant:
	var packed: PackedScene = load(GAME_PATHS[kind])
	if not _check(packed != null, "Load " + kind):
		return null
	var game: Variant
	if kind in NATIVE_KINDS and managed:
		var catalog: Script = load("res://scripts/core/microgame_catalog.gd")
		game = catalog.instantiate(catalog.find_by_scene(GAME_PATHS[kind]), difficulty)
	else:
		game = packed.instantiate()
		if not kind in NATIVE_KINDS:
			game.managed_by_flow = managed
			game.show_internal_timer = not managed
			game.prompt_seconds = intro_seconds
	game.difficulty = difficulty
	root.add_child(game)
	DRIVER.freeze(game)
	if intro_seconds <= 0.0:
		DRIVER.skip_intro(game)
	return game

func _game_body(game: Variant) -> Variant:
	return DRIVER.body(game)

func _tick_game(game: Variant, delta: float) -> void:
	DRIVER.tick(game, delta)

func _finish_game(game: Variant, success: bool, message := "TEST RESULT") -> void:
	DRIVER.finish(game, success, message)

func _mount_flow() -> Variant:
	var packed: PackedScene = load("res://scenes/core/game_flow.tscn")
	if not _check(packed != null, "Load collection flow"):
		return null
	var flow: Variant = packed.instantiate()
	flow.result_delay = 0.001
	# Advance result presentation and bike transitions deterministically.
	flow.bike_duration = 999.0
	root.add_child(flow)
	flow.set_process(false)
	return flow

func _prepare_round(flow: Variant) -> Variant:
	var game: Variant = flow._active_scene
	if not _check(is_instance_valid(game) and game.has_method("can_interact"), "Flow mounted a microgame"):
		return null
	DRIVER.freeze(game)
	DRIVER.skip_intro(game)
	return game

func _dispose(node: Node) -> void:
	root.get_node("GameState").resume_game()
	if is_instance_valid(node):
		if node.scene_file_path == "res://scenes/core/game_flow.tscn":
			await DRIVER.dispose_flow(node)
			return
		node.queue_free()
	await process_frame

func _wait_result(flow: Variant) -> void:
	if flow.state == flow.FlowState.RESULT and is_instance_valid(flow._active_scene):
		_tick_game(flow._active_scene, 1.5)
	await process_frame

func _finish_bike(flow: Variant) -> void:
	if not _check(flow.state == flow.FlowState.TRANSITION, "Bike transition is present"):
		return
	var bike: Variant = flow._active_scene
	bike.set_process(false)
	_check(bike.lives == flow.lives and bike.score == flow.score, "Bike receives score and lives")
	bike._finish_transition()
	_check(flow.state == flow.FlowState.PLAYING, "Bike starts the next round")

func _test_round_lifecycle() -> void:
	var game: Variant = _mount_game("canvas", false, 0.25)
	if game == null:
		return
	await process_frame
	_check(not game.can_interact(), "Intro prompt blocks game input")
	var initial_time: float = game.get_seconds_left()
	game._on_submit_pressed()
	game._process(0.1)
	_check(not game._ended and is_equal_approx(game.get_seconds_left(), initial_time), "Intro consumes no round time")
	game._process(0.2)
	_check(game.can_interact(), "Round becomes interactive after the prompt")
	_check(_count_script(game, PAUSE_SCRIPT) == 1, "Standalone game has one pause overlay")
	var outcomes: Array[bool] = []
	game.round_completed.connect(func(success: bool) -> void: outcomes.append(success))
	game._finish_round(false, "Test loss")
	game._finish_round(true, "Duplicate completion")
	game._process(0.2)
	_check(outcomes == [false], "Base emits one result even after duplicate completion")
	_check(is_equal_approx(game.get_seconds_left(), initial_time), "Finished round stops its countdown")
	game.prompt_seconds = 0.0
	game._start_round()
	_check(game.can_interact() and is_equal_approx(game.get_seconds_left(), initial_time) and game._files.size() == 2, "Standalone retry resets state, timer, and cards")
	await _dispose(game)
	for kind: String in GAME_PATHS:
		var timed: Variant = _mount_game(kind)
		if timed == null:
			continue
		var results: Array[bool] = []
		timed.round_completed.connect(func(success: bool) -> void: results.append(success))
		_game_body(timed)._seconds_left = 0.005
		_tick_game(timed, 0.01)
		var expected: bool = kind in ["stay_focused", "stay_awake", "commute", "textbooks", "avoid_scooter"]  # survival games win at the deadline
		_check(timed.is_round_finished() and results == [expected], kind + " resolves its deadline correctly")
		_finish_game(timed, not expected, "Duplicate deadline")
		_check(results.size() == 1, kind + " emits one deadline result")
		await _dispose(timed)

func _test_individual_mechanics() -> void:
	var canvas: Variant = _mount_game("canvas")
	if canvas != null:
		_drop_canvas(canvas, canvas._files[1])
		_check(canvas._placed_file == null and not canvas._ended, "Canvas rejects the decoy upload")
		_win_canvas(canvas)
		_check(canvas._ended, "Canvas upload and submit wins")
		canvas._on_submit_pressed()
		_check(canvas._ended, "Hosted Canvas cannot restart from its result button")
		await _dispose(canvas)
	var schedule: Variant = _mount_game("schedule_builder")
	if schedule != null:
		schedule._register(0)
		_check(schedule._registered == 0, "Schedule rejects registration before opening")
		schedule._seconds_left = schedule._round_seconds - schedule.OPEN_DELAY
		schedule._register(0)
		schedule._register(0)
		_check(schedule._registered == 1, "Schedule cannot register a class twice")
		for index: int in schedule._buttons.size():
			schedule._register(index)
		_check(schedule._ended and schedule._registered == schedule._buttons.size(), "Registering every class wins")
		await _dispose(schedule)
	var focus: Variant = _mount_game("stay_focused")
	if focus != null:
		focus._spawn_thought()
		focus._thoughts[0].position = focus._shield.position
		focus._process(0.01)
		_check(focus._blocked == 1, "Focus shield intercepts a thought")
		focus._spawn_thought()
		focus._thoughts[0].position = Vector2(0, 610)
		focus._process(0.01)
		_check(focus._missed == 1 and not focus._ended, "One missed thought does not end the round")
		for attempt: int in focus.MISS_LIMITS[focus.difficulty]:
			if focus._ended:
				break
			focus._spawn_thought()
			focus._thoughts[0].position = Vector2(0, 610)
			focus._process(0.01)
		_check(focus._ended and focus._missed == focus.MISS_LIMITS[focus.difficulty], "Focus loses at its distraction limit")
		await _dispose(focus)
	await _test_focus_ramp()
	var gates: Variant = _mount_game("gates")
	if gates != null:
		for card: Button in gates._cards:
			if card.get_meta("kind") == "GATE" and card.get_meta("value") != gates._gate_name:
				_drop_gate(gates, card)
				break
		_check(not gates._placed.has("GATE") and not gates._ended, "Logic Gates rejects an incorrect gate")
		_win_gates(gates)
		_check(gates._ended, "Matching gate and inputs completes the circuit")
		await _dispose(gates)

func _test_focus_ramp() -> void:
	for difficulty: int in 3:
		var game: Variant = _mount_game("stay_focused", true, 0.0, difficulty)
		if game == null:
			continue
		var spawns := [0, 0, 0]
		var step: float = game.get_round_duration() / 180.0
		for tick: int in 180:
			_tick_game(game, step)
			spawns[tick / 60] += game._thoughts.size()
			# Clear each spawn so this measures pacing without a random miss ending the round.
			for thought: Control in game._thoughts.duplicate():
				game._remove_thought(thought)
		_check(spawns[2] > spawns[0], "Focus difficulty %d spawns more thoughts in the last third (%d) than the first (%d)" % [difficulty, spawns[2], spawns[0]])
		_tick_game(game, 0.01)
		_check(game._ended and game._missed == 0, "Focus difficulty %d completes at its standard duration without artificial misses" % difficulty)
		await _dispose(game)

func _test_textbooks_and_basketball_hoop() -> void:
	var actions: Variant = root.get_node("InputActions")
	for difficulty: int in 3:
		var idle_books: Variant = _mount_game("textbooks", true, 0.0, difficulty)
		if idle_books != null:
			_check(idle_books._books.size() == idle_books.BOOK_COUNTS[difficulty], "Textbooks difficulty %d scales book stack (%d)" % [difficulty, idle_books._books.size()])
			var idle_results: Array[bool] = []
			idle_books.round_completed.connect(func(success: bool) -> void: idle_results.append(success))
			var saw_gust := false
			for tick: int in 180:
				if idle_books._ended:
					break
				_tick_game(idle_books, 0.05)
				if idle_books._gust_warn > 0.0 or idle_books._gust_timer > 0.0:
					saw_gust = true
			_check(idle_results == [false] and idle_books._toppled, "Untouched Textbooks stack topples at difficulty %d" % difficulty)
			if difficulty >= 1:
				var gust_books: Variant = _mount_game("textbooks", true, 0.0, difficulty)
				if gust_books != null:
					var gust_seen := false
					for tick: int in 70:
						if gust_books._ended:
							break
						var steer_action: StringName = actions.ACTION_LEFT if gust_books._angle > 0.0 else actions.ACTION_RIGHT
						Input.action_press(steer_action)
						_tick_game(gust_books, 0.05)
						Input.action_release(steer_action)
						if gust_books._gust_warn > 0.0 or gust_books._gust_timer > 0.0:
							gust_seen = true
					_check(gust_seen or saw_gust, "Textbooks difficulty %d triggers wind gusts" % difficulty)
					await _dispose(gust_books)
			await _dispose(idle_books)

	var balanced_books: Variant = _mount_game("textbooks", true, 0.0, 1)
	if balanced_books != null:
		var balanced_results: Array[bool] = []
		balanced_books.round_completed.connect(func(success: bool) -> void: balanced_results.append(success))
		for tick: int in 170:
			if balanced_books._ended:
				break
			var steer_action: StringName = actions.ACTION_LEFT if balanced_books._angle > 0.02 else (actions.ACTION_RIGHT if balanced_books._angle < -0.02 else &"")
			if steer_action != &"":
				Input.action_press(steer_action)
			_tick_game(balanced_books, 0.05)
			if steer_action != &"":
				Input.action_release(steer_action)
		_check(balanced_results == [true] and not balanced_books._toppled, "Counter-steering keeps Textbooks balanced until timeout")
		await _dispose(balanced_books)

	var hoop_probe: Variant = load(GAME_PATHS["basketball_hoop"]).instantiate()
	var expected_widths: Array[float] = [150.0, 125.0, 100.0]
	_check(
		hoop_probe.HOOP_WIDTHS == expected_widths,
		"Basketball Hoop shrinks rim width across difficulties"
	)
	hoop_probe.free()
	var hoop_win: Variant = _mount_game("basketball_hoop", true, 0.0, 1)
	if hoop_win != null:
		var win_results: Array[bool] = []
		hoop_win.round_completed.connect(func(success: bool) -> void: win_results.append(success))
		for catch_i: int in hoop_win.TARGET_CATCHES[1]:
			hoop_win.spawn_ball_above_hoop()
			_tick_game(hoop_win, 0.1)
		_check(win_results == [true] and hoop_win._caught == hoop_win.TARGET_CATCHES[1], "Catching target shots wins Basketball Hoop")
		await _dispose(hoop_win)

	var hoop_miss: Variant = _mount_game("basketball_hoop", true, 0.0, 0)
	if hoop_miss != null:
		var miss_results: Array[bool] = []
		hoop_miss.round_completed.connect(func(success: bool) -> void: miss_results.append(success))
		hoop_miss._balls.clear()
		for miss_i: int in hoop_miss.MISS_LIMITS[0]:
			if hoop_miss._ended:
				break
			hoop_miss._balls.append({
				"pos": Vector2(200.0, hoop_miss.FLOOR_Y - 2.0),
				"prev_pos": Vector2(200.0, hoop_miss.FLOOR_Y - 10.0),
				"vel": Vector2(0.0, 300.0),
				"spin": 0.0,
				"angle": 0.0,
				"scored": false,
				"target_x": 200.0,
			})
			_tick_game(hoop_miss, 0.05)
		_check(miss_results == [false] and hoop_miss._missed == hoop_miss.MISS_LIMITS[0], "Missing shot limit loses Basketball Hoop")
		await _dispose(hoop_miss)

	var hoop_timeout: Variant = _mount_game("basketball_hoop", true, 0.0, 0)
	if hoop_timeout != null:
		var timeout_results: Array[bool] = []
		hoop_timeout.round_completed.connect(func(success: bool) -> void: timeout_results.append(success))
		hoop_timeout._seconds_left = 0.005
		_tick_game(hoop_timeout, 0.01)
		_check(timeout_results == [false], "Basketball Hoop timeout with zero catches fails")
		await _dispose(hoop_timeout)
func _test_avoid_scooter() -> void:
	# Difficulty scaling check (faster scooters, tighter tracking, more simultaneous scooters).
	var probe: Variant = load(GAME_PATHS["avoid_scooter"]).instantiate()
	_check(
		probe.SCOOTER_SPEEDS[0] < probe.SCOOTER_SPEEDS[1] and probe.SCOOTER_SPEEDS[1] < probe.SCOOTER_SPEEDS[2]
		and probe.TRACK_SPEEDS[0] < probe.TRACK_SPEEDS[1] and probe.TRACK_SPEEDS[1] < probe.TRACK_SPEEDS[2]
		and probe.MAX_ACTIVE_SCOOTERS[0] < probe.MAX_ACTIVE_SCOOTERS[1] and probe.MAX_ACTIVE_SCOOTERS[1] < probe.MAX_ACTIVE_SCOOTERS[2],
		"Avoid E-scooter scales speed, tracking, and simultaneous scooters across difficulties"
	)
	probe.free()

	# Tracking + dodging + timeout win check.
	var dodge_game: Variant = _mount_game("avoid_scooter", true, 0.0, 1)
	if dodge_game != null:
		var outcomes: Array[bool] = []
		dodge_game.round_completed.connect(func(ok: bool) -> void: outcomes.append(ok))
		dodge_game._scooters.clear()
		dodge_game._spawn_clock = -99.0
		dodge_game._player_x = 760.0
		dodge_game.spawn_scooter_at(500.0, 140.0, 460.0, 0.0)
		var start_x: float = float(dodge_game._scooters[0]["x"])
		for _t: int in 12:
			_tick_game(dodge_game, 0.04)
		_check(not dodge_game._scooters.is_empty() and float(dodge_game._scooters[0]["x"]) > start_x + 30.0, "Tracking e-scooter steers toward the pedestrian")
		# Juke left after the scooter commits so it passes cleanly and increments dodged count.
		dodge_game._player_x = 340.0
		for _t: int in 35:
			if dodge_game._ended:
				break
			_tick_game(dodge_game, 0.04)
		_check(not dodge_game._ended and dodge_game._dodged >= 1, "Dodging a committed e-scooter increments dodged count without failing")
		dodge_game._scooters.clear()
		dodge_game._seconds_left = 0.005
		_tick_game(dodge_game, 0.01)
		_check(dodge_game.is_round_finished() and outcomes == [true], "Surviving Avoid E-scooter until timeout wins once")
		await _dispose(dodge_game)

	# Direct hit failure check.
	var hit_game: Variant = _mount_game("avoid_scooter", true, 0.0, 0)
	if hit_game != null:
		var outcomes: Array[bool] = []
		hit_game.round_completed.connect(func(ok: bool) -> void: outcomes.append(ok))
		hit_game._scooters.clear()
		hit_game._spawn_clock = -99.0
		hit_game._player_x = 640.0
		hit_game.spawn_scooter_at(640.0, 480.0, 500.0, 0.0)
		for _t: int in 15:
			if hit_game._ended:
				break
			_tick_game(hit_game, 0.04)
		_check(hit_game.is_round_finished() and outcomes == [false] and hit_game._hit, "Collision with an e-scooter ends Avoid E-scooter with a loss")
		await _dispose(hit_game)

func _test_day_pools() -> void:
	var flow: Variant = _mount_flow()
	if flow == null:
		return
	flow.week_plan = flow.week_plan.duplicate(true)
	var stage: StageDefinition = flow.week_plan.stages[1]
	stage.required_wins = 4
	var first := stage.games[0]
	var other := stage.games[1]
	stage.games.assign([first, first.duplicate(), other])
	_check(stage.next_game(0, first.scene_path) == 2, "Exclude every variant of the previous scene")
	stage.games.assign([first])
	_check(stage.next_game(1, first.scene_path) == 0, "Single-game pool remains playable")
	stage.games.append(other)
	flow._start_stage(1)
	var previous: String = stage.games[flow.current_round].scene_path
	var first_speed: float = flow._active_scene.playback_speed
	for success: bool in [false, true, true, true, true]:
		var wins_before: int = flow.day_wins
		var game: Variant = _prepare_round(flow)
		DRIVER.finish(game, success)
		game.round_completed.emit(success)
		_check(flow.state == flow.FlowState.RESULT and flow.day_wins == wins_before + int(success), "Only the first winning result advances the goal")
		await _wait_result(flow)
		if flow.day_wins < stage.win_goal():
			var preview: String = flow._active_scene.next_prompt
			_finish_bike(flow)
			var current: MicrogameDefinition = stage.games[flow.current_round]
			_check(current.scene_path != previous and current.title == preview, "Bike previews the exact draw; wins and losses avoid repeats")
			previous = current.scene_path
			if flow.day_wins > 0:
				_check(flow._active_scene.playback_speed > first_speed, "Day progress increases play speed")
	_check(flow.state == flow.FlowState.STAGE_CLEAR and flow.lives == 2 and flow.score == 400, "Four wins from a two-game pool clear after one loss")
	await _dispose(flow)


func _test_week_flow() -> void:
	var flow: Variant = _mount_flow()
	if flow == null:
		return
	var cleared: Array[int] = []
	flow.stage_cleared.connect(func(day: int) -> void: cleared.append(day))
	var store: Node = root.get_node("SettingsStore")
	store.highest_unlocked_day = 0
	flow._show_stage_select()
	_check(flow._stage_buttons[1].disabled, "New week locks Tuesday")
	flow._start_stage(1)
	_check(flow.state == flow.FlowState.STAGE_SELECT, "Locked day cannot start from selection")
	flow._start_stage(0)
	if not _check(flow.week_plan.stages.size() == 5 and flow.week_plan.stages[0].games.size() == 2, "Default week includes two Monday games and five days"):
		await _dispose(flow)
		return
	var completed := 0
	var saw_crossing := false
	for day: int in flow.week_plan.stages.size():
		var stage: Variant = flow.week_plan.stages[day]
		for wins: int in stage.win_goal():
			_check(flow.state == flow.FlowState.PLAYING and flow.current_stage == day and flow.day_wins == wins, "Correct day and round are active")
			var game: Variant = _prepare_round(flow)
			if game == null:
				await _dispose(flow)
				return
			_check(game.managed_by_flow and game.show_internal_timer == game.uses_native_hud(), "Host owns microgame navigation and timer")
			_check(is_instance_valid(flow._hud) and _count_script(flow, HUD_SCRIPT) == 1, "Exactly one shared HUD is mounted")
			_check(_count_script(flow, PAUSE_SCRIPT) == 1, "Exactly one shared pause overlay is mounted")
			var kind: String = stage.games[flow.current_round].scene_path.get_file().get_basename()
			if not stage.randomize_games:
				_check(flow.current_round == wins, "Teaching and finale follow authored order")
			if day == 0:
				_check(kind == ["canvas", "crossing"][wins], "Monday teaches Canvas before Crossing")
			if day == 4:
				if wins + 1 == stage.win_goal():
					_check(stage.games[flow.current_round].id == &"canvas_final", "Friday saves the authored final upload for last")
				_check(game.difficulty == 2, "Friday runs at the hardest tier")
			saw_crossing = saw_crossing or kind == "crossing"
			_win_game(kind, game)
			_check(game.is_round_finished(), kind + " wins through its game mechanic")
			completed += 1
			_check(flow.state == flow.FlowState.RESULT, "Completion immediately enters result state")
			game.round_completed.emit(true)
			_check(flow.score == completed * 100 and flow.lives == 3, "Success updates score exactly once")
			await _wait_result(flow)
			if wins + 1 < stage.win_goal():
				_check(cleared.size() == day, "Day remains open until all of its games finish")
				_finish_bike(flow)
			else:
				_check(flow.state == flow.FlowState.STAGE_CLEAR, "Finishing every game clears the day")
				_check(store.highest_unlocked_day == mini(day + 1, 4), "Only the next day unlocks")
				flow._advance_after_clear()
				if day + 1 < flow.week_plan.stages.size():
					_finish_bike(flow)
	var expected_wins := 0
	for stage: StageDefinition in flow.week_plan.stages:
		expected_wins += stage.win_goal()
	_check(saw_crossing and completed == expected_wins and expected_wins >= 10, "Complete week reaches all required wins including Crossing")
	_check(cleared == [0, 1, 2, 3, 4] and flow.state == flow.FlowState.TITLE, "Friday returns to title with each day cleared once")
	await _dispose(flow)

func _test_friday_boss_gauntlet() -> void:
	var flow: Variant = _mount_flow()
	if flow == null:
		return
	flow.week_plan = flow.week_plan.duplicate(true)
	var friday: StageDefinition = flow.week_plan.stages[4]
	_check(friday.is_boss_gauntlet and not friday.randomize_games, "Friday is configured as an ordered boss gauntlet")
	_check(friday.games.size() == 6 and friday.win_goal() == 6 and friday.games[5].id == &"canvas_final", "Friday keeps the 6-round Final Festival sequence ending in Canvas Final Upload")
	friday.randomize_games = true
	_check(not flow.week_plan.validate().is_empty(), "WeekPlan rejects a randomized boss gauntlet")
	friday.randomize_games = false
	var expected_kinds := ["position_lock", "shield_break", "exercise1", "motion_input", "sort", "canvas"]
	flow._start_stage(4)
	for round_idx: int in 6:
		_check(flow.current_round == round_idx and flow.day_wins == round_idx, "Boss gauntlet follows strict authored order at round %d" % round_idx)
		var game: Variant = _prepare_round(flow)
		_check(game.difficulty == 2 and is_equal_approx(game.playback_speed, 1.18), "Boss gauntlet round %d runs at hard difficulty and max speed" % round_idx)
		if round_idx == 1:
			DRIVER.finish(game, false)
			await _wait_result(flow)
			_check(flow._active_scene.header_text.contains("FINAL FESTIVAL"), "Boss gauntlet bike transition shows Final Festival header")
			_finish_bike(flow)
			_check(flow.current_round == 1 and flow.day_wins == 1 and flow.lives == 2, "Loss in boss gauntlet retries the same round")
			game = _prepare_round(flow)
		var kind: String = friday.games[flow.current_round].scene_path.get_file().get_basename()
		_check(kind == expected_kinds[round_idx], "Boss gauntlet round %d mounts %s" % [round_idx, expected_kinds[round_idx]])
		_win_game(kind, game)
		await _wait_result(flow)
		if round_idx < 5:
			var preview: String = flow._active_scene.next_prompt
			_check(preview == friday.games[round_idx + 1].title, "Boss gauntlet bike previews the next authored round")
			if round_idx == 4:
				_check(flow._active_scene.header_text.contains("FINAL ROUND"), "Boss gauntlet bike marks the finale transition")
			_finish_bike(flow)
	_check(flow.state == flow.FlowState.STAGE_CLEAR and flow._header_label.text == "WEEK CLEAR!", "Clearing the boss gauntlet shows WEEK CLEAR!")
	flow._advance_after_clear()
	_check(flow.state == flow.FlowState.TITLE, "Boss gauntlet clear returns to title")
	await _dispose(flow)

func _test_custom_scene_instruction() -> void:
	# A newly authored scene is valid without a debug-catalog entry.
	var source: PackedScene = load(GAME_PATHS["canvas"])
	var custom: Variant = source.instantiate()
	var instruction := "PLACE THE ASSIGNMENT FILE."
	custom.instruction_text = instruction
	var packed := PackedScene.new()
	var pack_result := packed.pack(custom)
	custom.free()
	if not _check(pack_result == OK, "Pack a custom microgame fixture"):
		return
	var scene_path := "user://validation_custom_canvas_%d.tscn" % OS.get_process_id()
	if not _check(ResourceSaver.save(packed, scene_path) == OK, "Save a custom microgame outside the catalog"):
		return
	var flow: Variant = _mount_flow()
	if flow != null:
		flow.week_plan = flow.week_plan.duplicate(true)
		flow.week_plan.stages[0].games[0].scene_path = scene_path
		flow._start_stage(0)
		var game: Variant = flow._active_scene
		_check(game.instruction_text == instruction and game._intro_view.instruction_label.text == instruction, "WeekPlan preserves scene-authored instructions when the scene is absent from the debug catalog")
		await _dispose(flow)
	_check(DirAccess.remove_absolute(ProjectSettings.globalize_path(scene_path)) == OK, "Remove the temporary custom microgame fixture")

func _test_native_host_lifecycle() -> void:
	var catalog: Script = load("res://scripts/core/microgame_catalog.gd")
	var flow: Variant = _mount_flow()
	if flow == null:
		return
	flow.week_plan = flow.week_plan.duplicate(true)
	# Native games are supported in an authored WeekPlan, not only the launcher.
	for kind: String in NATIVE_KINDS:
		flow.week_plan.stages[1].games.resize(1)
		flow.week_plan.stages[1].required_wins = 1
		flow.week_plan.stages[1].games[0].scene_path = GAME_PATHS[kind]
		flow._start_stage(1)
		var session: Variant = flow._active_scene
		DRIVER.freeze(session)
		var native: Variant = _game_body(session)
		_check(session.uses_native_hud() and native.get_script().resource_path == "res://scripts/microgames/%s.gd" % kind, kind + " is hosted through its unchanged native implementation")
		_check(_count_script(flow, PAUSE_SCRIPT) == 1 and _count_script(flow, HUD_SCRIPT) == 1, kind + " has exactly one host pause overlay and one hidden host HUD")
		flow._hud._process(0.0)
		_check(not flow._hud.visible and native.show_internal_timer, kind + " retains its native timer without a duplicate host timer")
		var full: float = session.get_round_seconds()
		var has_intro := kind in ["swipe_card", "stay_awake", "microscope", "variable_scope"]
		_check(is_equal_approx(session.get_intro_seconds(), 3.2 if has_intro else 0.0) and session.is_playing() != has_intro, kind + " retains its authored intro policy")
		DRIVER.skip_intro(session)
		_tick_game(session, 0.1)
		_check(session.can_interact() and is_equal_approx(session.get_seconds_left(), full - 0.1), kind + " advances only its native countdown")
		var before_pause: float = session.get_seconds_left()
		root.get_node("GameState").pause_game()
		_tick_game(session, 0.5)
		_check(is_equal_approx(session.get_seconds_left(), before_pause) and not session.can_interact(), kind + " freezes during the shared pause")
		root.get_node("GameState").resume_game()
		if kind == "variable_scope":
			await _check_scope_font(native, "Week flow")
		var results: Array[bool] = []
		session.round_completed.connect(func(success: bool) -> void: results.append(success))
		var expected_score: int = flow.score + 100
		_win_game(kind, session)
		_check(results == [true] and flow.state == flow.FlowState.RESULT and flow.score == expected_score, kind + " forwards one mechanic win into the collection")
		native.round_completed.emit(true)
		_check(results == [true] and flow.score == expected_score, kind + " ignores duplicate native completion")
		var accepted_card_position: Vector2 = native._card.position if kind == "swipe_card" else Vector2.ZERO
		root.get_node("GameState").pause_game()
		_tick_game(session, 2.0)
		_check(flow.state == flow.FlowState.RESULT, kind + " holds native results while paused")
		if kind == "swipe_card":
			_check(native._card.position == accepted_card_position, "Pausing a successful Swipe result preserves the accepted card position")
		root.get_node("GameState").resume_game()
		_tick_game(session, 1.0)
		_check(flow.state == flow.FlowState.RESULT, kind + " does not truncate its native readable result interval")
		_tick_game(session, 0.5)
		_check(flow.state == flow.FlowState.STAGE_CLEAR, kind + " advances once after the native result completes")
	await _dispose(flow)
	# Relaunching reconstructs native game state; native scripts do not promise
	# that changing difficulty in place rebuilds their authored scene objects.
	var launcher: Variant = load("res://scenes/debug/microgame_launcher.tscn").instantiate()
	root.add_child(launcher)
	for difficulty: int in [0, 2, 0, 1]:
		launcher.launch(catalog.find_index("swipe"), difficulty, 2)
		var session: Variant = launcher._active
		DRIVER.freeze(session)
		DRIVER.skip_intro(session)
		var native: Variant = _game_body(session)
		var ids: Array = native._cards.map(func(card: TextureRect) -> String: return native.card_id(card))
		_check(ids.size() == difficulty + 2 and ids.count("aggie") == 1, "Swipe relaunch rebuilds the correct wallet at difficulty %d" % difficulty)
		native.begin_drag(native._card.position + native.CARD_SIZE * 0.5)
		_check(native._dragging, "Swipe enters an active drag before relaunch")
	launcher.launch(catalog.find_index("scope"), 2, 2)
	DRIVER.freeze(launcher._active)
	await _check_scope_font(_game_body(launcher._active), "Launcher")
	var session: Variant = launcher._active
	var obsolete: Variant = session.native_game
	var old_token: int = launcher._run_token
	session.restart_round()
	DRIVER.freeze(session)
	obsolete.round_completed.emit(true)
	obsolete.time_changed.emit(-9.0, 99.0)
	launcher._on_result_finished(old_token - 1)
	_check(launcher._running and not session.is_round_finished() and is_equal_approx(session.get_seconds_left(), session.get_round_seconds()), "Native restart ignores old game results, clock updates, and host callbacks")
	_check(obsolete.get_parent() == null and session.native_game != obsolete, "Native restart detaches the old implementation immediately")
	await _dispose(launcher)

func _check_scope_font(hosted: Variant, context: String) -> void:
	var standalone: Variant = load(GAME_PATHS["variable_scope"]).instantiate()
	root.add_child(standalone)
	standalone.set_process(false)
	var actual: Font = hosted._choice_buttons[0].get_theme_font("font")
	var expected: Font = standalone._choice_buttons[0].get_theme_font("font")
	# PR #18: Scope uses AggieMono, a pixel monospace font with lower case,
	# because `int y` vs `int Y` must stay distinguishable.
	_check(actual == expected and actual.resource_path == "res://assets/fonts/aggie_mono.fnt" and actual.resource_path != "res://assets/fonts/aggie_pixel.fnt", context + " preserves Scope's case-sensitive standalone choice font")
	_check(hosted._code_label.get_theme_font("normal_font").resource_path == "res://assets/fonts/aggie_mono.fnt", context + " preserves the monospace code font")
	for field: String in ["_status_label", "_timer_label"]:
		var label: Label = hosted.get(field)
		var raw: Label = standalone.get(field)
		_check(label.get_theme_font("font") == raw.get_theme_font("font") and label.get_theme_color("font_shadow_color") == raw.get_theme_color("font_shadow_color") and label.get_theme_constant("shadow_offset_x") == raw.get_theme_constant("shadow_offset_x") and label.get_theme_constant("shadow_offset_y") == raw.get_theme_constant("shadow_offset_y"), context + " isolates native %s typography from the host theme" % field)
	await _dispose(standalone)

func _test_failure_and_stale_callbacks() -> void:
	var flow: Variant = _mount_flow()
	if flow == null:
		return
	flow._start_stage(0)
	var old_game: Variant = _prepare_round(flow)
	var old_token: int = flow._run_token
	flow._start_stage(1)
	var current_timer_text: String = flow._hud._timer_label.text
	old_game.round_completed.emit(true)
	old_game.time_changed.emit(-900.0, 900.0)
	old_game.result_finished.emit()
	flow._on_round_completed(true, old_token)
	_check(flow.state == flow.FlowState.PLAYING and flow.current_stage == 1 and flow.score == 0 and flow.lives == 3, "Replaced game cannot report a late result")
	_check(flow._hud._timer_label.text == current_timer_text, "Replaced game cannot overwrite the new HUD timer")
	_check(old_game.get_parent() == null, "Replaced content detaches immediately")
	flow._start_stage(0)
	_win_canvas(_prepare_round(flow))
	flow._start_stage(1)
	await _wait_result(flow)
	_check(flow.state == flow.FlowState.PLAYING and flow.current_stage == 1, "Old result timer cannot replace a new scene")
	flow.score = 0
	flow.lives = 3
	flow._start_stage(0)
	for loss: int in 3:
		var game: Variant = _prepare_round(flow)
		game._finish_round(false, "Test failure")
		game.round_completed.emit(false)
		_check(flow.lives == 2 - loss and flow.score == 0, "Failure removes exactly one life")
		await _wait_result(flow)
		if loss < 2:
			_finish_bike(flow)
	_check(flow.state == flow.FlowState.GAME_OVER, "Three failures end the week")
	flow._retry_stage()
	_check(flow.state == flow.FlowState.PLAYING and flow.lives == 3 and flow.score == 0 and flow.current_round == 0, "Retry resets lives, score, and day progress")
	var state_node: Variant = root.get_node("GameState")
	_prepare_round(flow)._finish_round(false, "Pause during result")
	state_node.pause_game()
	await _wait_result(flow)
	_check(flow.state == flow.FlowState.RESULT and flow.lives == 2, "Pause holds the result timer without consuming another life")
	state_node.resume_game()
	await _wait_result(flow)
	if _check(flow.state == flow.FlowState.TRANSITION, "Resuming a result continues into its transition"):
		var bike: Variant = flow._active_scene
		bike.set_process(false)
		bike._process(0.1)
		var bike_elapsed: float = bike._elapsed
		var bike_position: Vector2 = bike._bike.position
		state_node.pause_game()
		bike._process(0.2)
		await process_frame
		_check(is_equal_approx(bike._elapsed, bike_elapsed) and bike._bike.position == bike_position, "Pause freezes bike transition time and movement")
		state_node.resume_game()
		bike._process(0.1)
		_check(bike._elapsed > bike_elapsed, "Resume continues the bike transition")
		flow._start_stage(1)
		bike.transition_finished.emit("")
		_check(flow.state == flow.FlowState.PLAYING and flow.current_stage == 1, "Replaced bike cannot advance the new round")
	await _dispose(flow)

func _test_crossing_pause_and_collision() -> void:
	var game: Variant = _mount_game("crossing", false)
	if game == null:
		return
	await process_frame
	var state_node: Variant = root.get_node("GameState")
	var actions: Variant = root.get_node("InputActions")
	var initial_x: float = game.simulation.player.x
	Input.action_press(actions.ACTION_RIGHT)
	game._process(0.1)
	Input.action_release(actions.ACTION_RIGHT)
	_check(game.simulation.player.x > initial_x, "Crossing supports horizontal movement through shared actions")
	var before_long_frame: float = game.get_seconds_left()
	var simulation_before: float = game.simulation.elapsed
	game._process(0.75)
	_check(is_equal_approx(before_long_frame - game.get_seconds_left(), 0.75) and is_equal_approx(game.simulation.elapsed - simulation_before, 0.75), "Crossing traffic and shared countdown consume the same long frame")
	if not _check(not game.simulation.vehicles.is_empty(), "Crossing spawns authored traffic"):
		await _dispose(game)
		return
	var seconds: float = game.get_seconds_left()
	var elapsed: float = game.simulation.elapsed
	var position: Vector2 = game.simulation.player
	var car_position: Vector2 = game.simulation.vehicles[0].position
	state_node.pause_game()
	Input.action_press(actions.ACTION_RIGHT)
	game._process(0.1)
	await process_frame
	Input.action_release(actions.ACTION_RIGHT)
	_check(paused and state_node.is_paused, "Pause state and scene tree agree")
	_check(is_equal_approx(game.get_seconds_left(), seconds) and is_equal_approx(game.simulation.elapsed, elapsed), "Pause freezes both shared timer and simulation clock")
	_check(game.simulation.player == position and game.simulation.vehicles[0].position == car_position, "Pause freezes player and traffic")
	state_node.resume_game()
	game._process(0.1)
	_check(game.get_seconds_left() < seconds and game.simulation.elapsed > elapsed, "Resume advances the existing round")
	var outcomes: Array[bool] = []
	game.round_completed.connect(func(success: bool) -> void: outcomes.append(success))
	game.hooks.variables["shields"] = 0
	game.simulation.invulnerable = 0.0
	game.simulation.vehicles[0].position = game.simulation.player
	game.simulation.vehicles[0].previous = game.simulation.player
	game.simulation.vehicles[0].speed = 0.0
	game._process(0.01)
	game._process(0.2)
	_check(game.simulation.state == "crashed" and game._ended and outcomes == [false], "Traffic collision reports exactly one loss to the host contract")
	await _dispose(game)

func _test_bike_obstacles() -> void:
	var packed: PackedScene = load("res://scenes/core/bike_transition.tscn")
	if not _check(packed != null, "Load bike transition with obstacles"):
		return
	var dodge: Variant = packed.instantiate()
	dodge.managed_by_flow = true
	root.add_child(dodge)
	dodge.set_process(false)
	_check(dodge._obstacles.size() == 1 and dodge._goal_label.text.contains("DODGE") and dodge._goal_label.text.contains("UP / DOWN"), "Bike begins with a visible obstacle and goal")
	dodge._set_lane(2)
	dodge._process(1.5)
	_check(dodge._stumbles == 0 and dodge._obstacles.size() == 3, "Switching lanes dodges the first scooter (hits %d, obstacles %d)" % [dodge._stumbles, dodge._obstacles.size()])
	dodge._set_lane(1)
	dodge._process(1.5)
	dodge._process(0.01)
	_check(dodge._stumbles == 0 and dodge._finished, "Switching back dodges the paired obstacles and reaches class (hits %d, finished %s)" % [dodge._stumbles, str(dodge._finished)])
	await _dispose(dodge)
	var hit: Variant = packed.instantiate()
	hit.managed_by_flow = true
	root.add_child(hit)
	hit.set_process(false)
	var finishes: Array[String] = []
	hit.transition_finished.connect(func(path: String) -> void: finishes.append(path))
	hit._process(1.4)
	_check(hit._stumbles == 1 and hit._stumble_left > 0.0 and hit._status_label.text.contains("STUMBLE") and hit._bike.modulate != Color.WHITE, "Hitting a scooter visibly stumbles the bike once")
	var elapsed: float = hit._elapsed
	hit._process(0.1)
	_check(is_equal_approx(hit._elapsed, elapsed), "Stumble delays arrival progress")
	hit._process(4.0)
	_check(hit._finished and finishes.size() == 1 and hit.lives == 3 and hit.score == 0, "Bike completes once after the stumble without changing round lives or score")
	await _dispose(hit)

func _win_game(kind: String, session: Variant) -> void:
	var game: Variant = _game_body(session)
	match kind:
		"position_lock":
			for frame in 100:
				if game._ended:
					break
				game.camera = game.vessel
				game._process(0.01)
		"shield_break":
			game.gun_x = game.target_x
			for shot in game.REQUIRED_HITS[game.difficulty]:
				game.fire()
		"canvas": _win_canvas(game)
		"schedule_builder":
			game._seconds_left = game._round_seconds - game.OPEN_DELAY
			for index: int in game._buttons.size():
				game._register(index)
		"stay_focused":
			for thought: Control in game._thoughts.duplicate():
				game._remove_thought(thought)
			game._seconds_left = 0.005
			game._process(0.01)
		"gates": _win_gates(game)
		"variable_scope":
			for choice: Button in game._choice_buttons:
				if choice.get_meta("correct", false):
					game._choose(choice)
					break
		"stay_awake":
			for z: Button in game._zs.duplicate():
				game.pop_z(z)
			game._seconds_left = 0.005
			game._process(0.01)
		"stretches":
			for i in session.COUNTS[session.difficulty]:
				var press := InputEventMouseButton.new()
				press.button_index = MOUSE_BUTTON_LEFT
				press.pressed = true
				press.position = session.endpoint(i)
				session._gui_input(press)
				var motion := InputEventMouseMotion.new()
				motion.button_mask = MOUSE_BUTTON_MASK_LEFT
				motion.position = session.PLAYER + session.PIVOTS[i] + Vector2.from_angle(session.targets[i]) * session.LENGTH
				session._gui_input(motion)
				press.pressed = false
				press.position = motion.position
				session._gui_input(press)
			session._process(0.4)
		"rock_climbing":
			while not session.is_round_finished():
				session.angle = (session.holds[session.reached+1] - session.holds[session.reached]).angle() + PI/2
				session.cooldown = 0.0
				session.try_latch()
		"microscope":
			game.camera = game._target_pos
			game.confirm()
		"swipe_card": _win_swipe(game)
		"crossing":
			game.simulation.vehicles.clear()
			game.simulation.schedules.clear()
			var data: Script = load("res://scripts/crossing/level_data.gd")
			game.simulation.player = data.cell_center(game.simulation.level.goal) + Vector2(0, 20)
			var actions: Variant = root.get_node("InputActions")
			Input.action_press(actions.ACTION_UP)
			game._process(0.1)
			Input.action_release(actions.ACTION_UP)
		# Node2D scenes (SCRUM-21/24): each wins through the game's own handler.
		"commute":
			# Surviving the drive until time runs out is the win.
			game._on_timeout()
		"roundabout":
			# Reaching the exit area is the win.
			game._on_area_2d_body_entered(game.Player)
		"exercise1":
			# Strike with ACTION once the boss is in range.
			var warrior: Variant = game.get_node("World/Warrior")
			warrior.can_move = true
			warrior.is_boss_in_range = true
			var actions: Variant = root.get_node("InputActions")
			Input.action_press(actions.ACTION_MASH)
			warrior._physics_process(0.0)
			Input.action_release(actions.ACTION_MASH)
		"motion_input":
			# Completing the input sequence fires the fireball.
			game.success()
		"textbooks":
			# Surviving until time runs out wins.
			game._on_timeout()
		"basketball_hoop":
			for catch_i: int in game.TARGET_CATCHES[game.difficulty]:
				if game._ended:
					break
				game.spawn_ball_above_hoop()
				_tick_game(game, 0.1)
		"avoid_scooter":
			game._scooters.clear()
			game._seconds_left = 0.005
			game._process(0.01)
		"hurdle_dash":
			_win_hurdle_dash(session, game)
		"batter_up":
			_win_batter_up(session, game)
		"attendence":
			if not game.game_started:
				game.configure_game()
				game.game_started = true
			for student in game.world.get_children():
				if student.has_signal("code_obtained"):
					student.code_obtained.emit()
			game._update_game(0.0)
		"sort":
			game.draggable_1_in_area = 0
			game.draggable_2_in_area = 0
			for draggable in game.world.get_children():
				if draggable.is_in_group("draggable_1"):
					game._on_drag_1_area_body_entered(draggable)
				elif draggable.is_in_group("draggable_2"):
					game._on_drag_2_area_body_entered(draggable)
			game._update_game(0.0)
		_: _check(false, "Unknown game mechanic: " + kind)

func _win_swipe(game: Variant) -> void:
	var window: Vector2 = game.get_speed_window()
	var speed := (window.x + window.y) * 0.5
	var card: TextureRect = game._card
	var y: float = game._scanner.position.y + game._scanner.size.y * 0.5
	var start := Vector2(game.card_home(card).x + game.CARD_SIZE.x * 0.5, y)
	game.begin_drag(card.position + game.CARD_SIZE * 0.5, card)
	card.position = start - game.CARD_SIZE * 0.5
	game._drag_offset = game.CARD_SIZE * 0.5
	var left: float = game._scanner.position.x
	var right: float = left + game._scanner.size.x
	var usec := 1000000
	var x: float = start.x
	for step_index: int in 200:
		if not game._dragging or x > right + 40.0:
			break
		game.drag_to(Vector2(x, y), usec)
		x += 20.0
		if x >= left:
			usec += int(20.0 / speed * 1000000.0)
	game.release()

func _left_press() -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = Vector2(5, 5)
	return event

func _drop_canvas(game: Variant, card: Control) -> void:
	game._on_file_gui_input(_left_press(), card)
	card.global_position = game._drop_zone.global_position + (game._drop_zone.size - card.size) * 0.5
	game._finish_drag()

func _win_canvas(game: Variant) -> void:
	for card: Control in game._files:
		if card.get_meta("is_target", false):
			_drop_canvas(game, card)
			break
	game._on_submit_pressed()
	
func _win_hurdle_dash(session: Variant, game: Variant) -> void:
	game.spawn_clock = 0.0
	game.next_gap = 999.0

	for hurdle in game.TARGETS[game.difficulty]:
		if session.is_round_finished():
			break

		game.jump_active = true
		game.jump_clock = 0.0
		game.hurdles.append(game.RUNNER_X + 30.0)
		game.hurdle_jump_states.append(0)

		for frame in 30:
			if session.is_round_finished() or game.cleared > hurdle:
				break
			_tick_game(session, 0.01)

		game.jump_active = false
		game.jump_clock = 0.0
func _win_batter_up(session: Variant, game: Variant) -> void:
	for pitch in game.PITCH_COUNTS[game.difficulty]:
		if session.is_round_finished():
			break
		game.pitch_active = true
		game.pitch_position = game.HIT_POINT
		game.pitch_swing_used = false # Reset for each simulated pitch.
		game.swing_clock = 0.0
		game._try_swing()

func _drop_gate(game: Variant, card: Button) -> void:
	game._on_card_input(_left_press(), card)
	var zone: Control = game._zones[card.get_meta("kind")]
	card.global_position = zone.global_position + (zone.size - card.size) * 0.5
	game._finish_drag()

func _win_gates(game: Variant) -> void:
	for card: Button in game._cards:
		if card.get_meta("kind") != "GATE" or card.get_meta("value") == game._gate_name:
			_drop_gate(game, card)

func _count_script(node: Node, path: String) -> int:
	var count := 0
	var script: Script = node.get_script()
	if script != null and script.resource_path == path:
		count += 1
	for child: Node in node.get_children():
		count += _count_script(child, path)
	return count
