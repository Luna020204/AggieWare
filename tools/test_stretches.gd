extends SceneTree
var failures := 0
var outcomes: Array[bool] = []
func _initialize() -> void: run.call_deferred()
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func click(game: Control, at: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = at
	event.pressed = pressed
	game._gui_input(event)
func drag(game: Control, at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	game._gui_input(event)
func run() -> void:
	var entry: Dictionary = MicrogameCatalog.ENTRIES[MicrogameCatalog.find_index("stretches")]
	check(entry.get("day") == "Wed", "Catalog lists Wednesday")
	var week = load("res://scenes/core/default_week.tres")
	var placements := 0
	for stage in week.stages:
		for definition in stage.games:
			if definition.id == &"stretches":
				placements += 1
				check(stage.title == "WEDNESDAY" and stage.randomize_games, "Stretches belongs to Wednesday random pool")
				check(definition.scene_path == entry.scene, "Week and Practice use the same scene")
	check(placements == 1, "Stretches appears exactly once in the week")
	for tier in 3:
		var game = MicrogameCatalog.instantiate(entry, tier)
		root.add_child(game)
		game.set_process(false)
		outcomes.clear()
		game.round_completed.connect(func(success: bool): outcomes.append(success))
		check(game.get_round_seconds() == 9-tier, "Difficulty duration")
		check(game.matched == 0 and not game.meter.visible, "Unsolved start and hidden intro meter")
		click(game, game.endpoint(0), true)
		check(game.dragging == -1, "Intro rejects drag")
		game.skip_intro()
		check(game.meter.visible, "Meter appears during play")
		click(game, Vector2(40, 600), true)
		check(game.dragging == -1, "Background does not select limb")
		click(game, game.endpoint(0), true)
		check(game.dragging == 0, "Select hand")
		root.get_node("GameState").pause_game()
		var before: float = game.get_seconds_left()
		game._process(1.0)
		check(game.get_seconds_left() == before and game.dragging == -1, "Pause freezes timer and clears drag")
		root.get_node("GameState").resume_game()
		for i in game.COUNTS[tier]:
			click(game, game.endpoint(i), true)
			check(game.dragging == i, "Each active limb is selectable")
			var target: Vector2 = game.PLAYER + game.PIVOTS[i] + Vector2.from_angle(game.targets[i]) * game.LENGTH
			drag(game, target)
			click(game, target, false)
			check(game.is_matched(i), "Mouse drag matches target angle")
		game._process(0.2)
		check(outcomes.is_empty(), "Pose requires stable hold")
		game._process(0.2)
		check(outcomes == [true], "All-tier match wins exactly once")
		click(game, game.endpoint(0), true)
		check(game.dragging == -1, "Result rejects input")
		game._process(20)
		check(outcomes == [true], "Timeout cannot duplicate success")
		game._start_round()
		game.skip_intro()
		outcomes.clear()
		game._process(20)
		check(outcomes == [false], "Unmatched timeout fails")
		game._start_round()
		check(game.matched == 0 and game.hold == 0 and game.dragging == -1, "Replay resets pose")
		game.angles[0] = game.targets[0] + TAU
		check(game.is_matched(0), "Angles wrap at full turn")
		game.angles[0] += deg_to_rad(game.TOLERANCES[tier] + 1)
		check(not game.is_matched(0), "Outside angular tolerance fails")
		game.queue_free()
		await process_frame
	if failures == 0: print("STRETCHES_OK")
	quit(failures)
