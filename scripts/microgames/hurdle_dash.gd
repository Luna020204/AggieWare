extends "res://scripts/core/microgame_base.gd"

## ARC Hurdle Dash. One-button timing game using the shared microgame lifecycle.
const UI = preload("res://scripts/ui/microgame_ui.gd")
const WALK_FRAMES: Array[Texture2D] = [
	preload("res://assets/art/microgames/hurdle/Hurdle_runner1.png"),
	preload("res://assets/art/microgames/hurdle/Hurdle_runner2.png"),
]
const DURATIONS: Array[float] = [9.0, 8.0, 7.0]
const TARGETS: Array[int] = [3, 4, 5]
const SPEEDS: Array[float] = [390.0, 475.0, 560.0]
const SPAWN_GAPS: Array[Vector2] = [Vector2(1.0, 1.2), Vector2(0.75, 1.05), Vector2(0.55, 0.95)]
const RUNNER_X := 360.0
const GROUND_Y := 555.0
const RUNNER_SIZE := Vector2(200.0, 200.0)
const HURDLE_SIZE := Vector2(55.0, 100.0)
const JUMP_DURATION := 0.62
const JUMP_HEIGHT := 155.0

var art: Control
var timer: Label
var meter: Label
var hurdles: Array[float] = []
var hurdle_jump_states: Array[int] = [] 
var cleared := 0
var elapsed := 0.0
var spawn_clock := 0.0
var next_gap := 0.5
var jump_clock := 0.0
var jump_active := false
var jump_used := false
var stumble_clock := 0.0
var frame_clock := 0.0
var frame_index := 0
var rng := RandomNumberGenerator.new()

func get_round_seconds() -> float:
	return DURATIONS[difficulty]

func _build_ui() -> void:
	art = UI.pixel_canvas(self, _draw_scene)
	var header := UI.build_header(self, "HURDLE DASH", "PRESS %s TO JUMP OVER THE HURDLES!" % InputActions.action_label(InputActions.ACTION_MASH), show_internal_timer)
	timer = header.timer
	meter = UI.label(self, "", Vector2(30, 65), 21, UI.TEXT, Vector2(500, 25))

func _reset_game() -> void:
	rng.randomize()
	hurdles.clear()
	hurdle_jump_states.clear()
	cleared = 0
	elapsed = 0.0
	spawn_clock = 0.0
	next_gap = 0.25
	jump_clock = 0.0
	jump_active = false
	jump_used = false
	stumble_clock = 0.0
	frame_clock = 0.0
	frame_index = 0
	instruction_text = "PRESS %s TO JUMP!" % InputActions.action_label(InputActions.ACTION_MASH)
	_refresh()

func _update_intro_progress(_elapsed: float, _duration: float) -> void:
	if meter != null:
		meter.visible = _elapsed >= _duration

func _show_result(_success: bool, _message: String) -> void:
	if meter != null:
		meter.hide()

func _unhandled_input(event: InputEvent) -> void:
	if not can_interact():
		return
	var pressed := false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		pressed = true
	elif event.is_action_pressed(InputActions.ACTION_MASH):
		pressed = true
	if pressed:
		_try_jump()
		get_viewport().set_input_as_handled()

func _update_game(delta: float) -> void:
	elapsed += delta
	frame_clock += delta
	if frame_clock >= 0.25:
		frame_clock = fmod(frame_clock, 0.25)
		frame_index = (frame_index + 1) % WALK_FRAMES.size()
	if stumble_clock > 0.0:
		stumble_clock = maxf(0.0, stumble_clock - delta)
	if jump_active:
		jump_clock += delta
		if jump_clock >= JUMP_DURATION:
			jump_active = false
			jump_used = false
			jump_clock = 0.0
	spawn_clock += delta
	if cleared + hurdles.size() < TARGETS[difficulty] and spawn_clock >= next_gap:
		spawn_clock = 0.0
		hurdles.append(1320.0)
		hurdle_jump_states.append(0)
		var gap := SPAWN_GAPS[difficulty]
		next_gap = rng.randf_range(gap.x, gap.y)
	for i in range(hurdles.size() - 1, -1, -1):
		hurdles[i] -= SPEEDS[difficulty] * delta
		var distance := hurdles[i] - RUNNER_X
		if distance <= 30.0 and hurdle_jump_states[i] == 0:
			if jump_active:
				hurdle_jump_states[i] = 1
			else:
				hurdle_jump_states[i] = 2
		if distance <= 30.0 and distance >= -45.0:
			if not jump_active:
				hurdle_jump_states[i] = 2
		if distance < -45.0 and hurdle_jump_states[i] == 1:
			cleared += 1
			show_feedback("✓ CLEAN CLEAR!", UI.SUCCESS, 0.7)
			hurdles.remove_at(i)
			hurdle_jump_states.remove_at(i)
			if cleared >= TARGETS[difficulty]:
				_finish_round(true, "GREAT RUN!")
				return
			continue
		if distance < -70.0:
			stumble_clock = 0.35
			show_feedback("✗ MISSED THE HURDLE!")
			hurdles.remove_at(i)
			hurdle_jump_states.remove_at(i)
			continue
	_refresh()

func _try_jump() -> void:
	if jump_active or stumble_clock > 0.0:
		return

	jump_active = true
	jump_clock = 0.0
	jump_used = false
	art.queue_redraw()

func _refresh() -> void:
	if timer == null or meter == null:
		return
	timer.text = "TIME %.1f" % _seconds_left
	meter.text = "CLEARED %d / %d" % [cleared, TARGETS[difficulty]]
	art.queue_redraw()

func _draw_scene() -> void:
	# ARC track
	art.draw_rect(Rect2(0, 0, 1280, 720), Color("#8bb6c5"))
	art.draw_rect(Rect2(0, 0, 1280, 300), Color("#9ccbd2"))
	for cloud_x in [130, 510, 930, 1160]:
		art.draw_rect(Rect2(cloud_x, 125, 95, 20), Color("#d6e5d8"))
		art.draw_rect(Rect2(cloud_x + 25, 105, 55, 20), Color("#d6e5d8"))
	art.draw_rect(Rect2(0, 390, 1280, 165), Color("#527b4e"))
	art.draw_rect(Rect2(0, 555, 1280, 165), Color("#b45d49"))
	art.draw_rect(Rect2(0, 555, 1280, 12), Color("#f0d7a0"))
	for lane in range(4):
		var y := 585 + lane * 32
		art.draw_line(Vector2(0, y), Vector2(1280, y), Color("#e8b69a"), 4.0)
	for mark in range(9):
		var x := fposmod(float(mark * 180) - elapsed * SPEEDS[difficulty] * 0.35, 1440.0) - 80.0
		art.draw_rect(Rect2(x, 635, 75, 7), Color("#f0d7a0"))
	# Runner in a fixed lane while the track and hurdles move 
	var lift := 0.0
	if jump_active:
		var t := clampf(jump_clock / JUMP_DURATION, 0.0, 1.0)
		lift = sin(t * PI) * JUMP_HEIGHT
	var runner_y := GROUND_Y - RUNNER_SIZE.y - lift
	if stumble_clock > 0.0:
		runner_y += 15.0
	var runner_rect := Rect2(Vector2(RUNNER_X - RUNNER_SIZE.x * 0.5, runner_y), RUNNER_SIZE)
	art.draw_texture_rect(WALK_FRAMES[frame_index], runner_rect, false)
	for hurdle_x in hurdles:
		var left := hurdle_x - HURDLE_SIZE.x * 0.5
		var top := GROUND_Y - HURDLE_SIZE.y
		# hurdle
		art.draw_rect(Rect2(left + 5, top + 10, 9, HURDLE_SIZE.y - 10), Color("#14121a"))
		art.draw_rect(Rect2(left + 42, top + 10, 9, HURDLE_SIZE.y - 10), Color("#14121a"))
		art.draw_rect(Rect2(left, top, HURDLE_SIZE.x, 13), Color("#14121a"))
		art.draw_rect(Rect2(left + 3, top + 3, HURDLE_SIZE.x - 6, 7), Color("#ffbf00"))
		art.draw_rect(Rect2(left + 8, top + 13, 4, HURDLE_SIZE.y - 13), Color("#e8e0c8"))
		art.draw_rect(Rect2(left + 45, top + 13, 4, HURDLE_SIZE.y - 13), Color("#e8e0c8"))
	# Finish line
	art.draw_rect(Rect2(1110, 300, 8, 255), Color("#14121a"))
	for row in 3:
		for col in 2:
			var shade := Color.WHITE if (row + col) % 2 == 0 else Color("#022851")
			art.draw_rect(Rect2(1118 + col * 22, 305 + row * 22, 22, 22), shade)
