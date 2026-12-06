extends "res://scripts/core/microgame_base.gd"

## ARC Batter Up. One-button pitch timing using the shared microgame lifecycle.
const UI = preload("res://scripts/ui/microgame_ui.gd")
const BATTER_TEXTURE: Texture2D = preload("res://assets/art/microgames/swipe_card/student_walk_0.png")
const PITCHER_TEXTURE: Texture2D = preload("res://assets/art/microgames/swipe_card/student_walk_1.png")

const DURATIONS: Array[float] = [9.0, 8.0, 7.0]
const PITCH_COUNTS: Array[int] = [3, 4, 5]
const HIT_TARGETS: Array[int] = [2, 3, 4]
const PITCH_SPEEDS: Array[float] = [690.0, 830.0, 980.0]
const COUNTDOWNS: Array[Vector2] = [
	Vector2(0.80, 1.10),
	Vector2(0.55, 0.75),
	Vector2(0.40, 0.60),
]

const PITCH_START := Vector2(340, 390)
const HIT_POINT := Vector2(875.0, 475.0)
const BATTER_RECT := Rect2(900.0, 390.0, 190.0, 190.0)
const PITCHER_RECT := Rect2(225, 335, 155, 155)
const HIT_WINDOW := 0.115
const PITCH_MISS_X := 1050.0
const PITCH_SPEED_VARIANCE := Vector2(0.78, 1.22)
const ALT_PITCH_CHANCE := 0.30
const HIT_ZONE_HALF_HEIGHT := 62.5

var art: Control
var timer: Label
var meter: Label

var elapsed := 0.0
var countdown := 0.0
var pitch_active := false
var pitch_elapsed := 0.0
var pitch_position := PITCH_START
var pitch_index := 0
var pitches_resolved := 0
var hits := 0
var pitch_swing_used := false
var swing_clock := 0.0
var rng := RandomNumberGenerator.new()
var pitch_speed := 690.0
var pitch_curve_direction := 1.0


func get_round_seconds() -> float:
	return DURATIONS[difficulty]


func _build_ui() -> void:
	art = UI.pixel_canvas(self, _draw_scene)
	var header := UI.build_header(self, "BATTER UP", "PRESS ACTION TO HIT!", show_internal_timer)
	timer = header.timer
	meter = UI.label(self, "", Vector2(30.0, 65.0), 14, UI.TEXT, Vector2(500.0, 25.0))


func _reset_game() -> void:
	rng.randomize()
	elapsed = 0.0
	countdown = rng.randf_range(COUNTDOWNS[difficulty].x, COUNTDOWNS[difficulty].y)
	pitch_active = false
	pitch_elapsed = 0.0
	pitch_position = PITCH_START
	pitch_index = 0
	pitches_resolved = 0
	hits = 0
	pitch_swing_used = false
	swing_clock = 0.0
	instruction_text = "PRESS %s TO HIT!" % InputActions.action_label(InputActions.ACTION_JUMP)
	_refresh()


func _update_intro_progress(_elapsed: float, duration: float) -> void:
	if meter != null:
		meter.visible = _elapsed >= duration


func _show_result(_success: bool, _message: String) -> void:
	if meter != null:
		meter.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not can_interact():
		return
	var pressed: bool = false
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		pressed = mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed
	if event.is_action_pressed(InputActions.ACTION_JUMP):
		pressed = true
	if pressed:
		_try_swing()
		get_viewport().set_input_as_handled()


func _update_game(delta: float) -> void:
	elapsed += delta
	if swing_clock > 0.0:
		swing_clock = maxf(0.0, swing_clock - delta)

	if not pitch_active:
		countdown -= delta
		if countdown <= 0.0 and pitch_index < PITCH_COUNTS[difficulty]:
			_launch_pitch()
	else:
		pitch_elapsed += delta
		var flight_time := (HIT_POINT.x - PITCH_START.x) / pitch_speed
		var t := clampf(pitch_elapsed / flight_time, 0.0, 1.5)

		pitch_position.x = PITCH_START.x + pitch_speed * pitch_elapsed
		pitch_position.y = (
			lerpf(PITCH_START.y, HIT_POINT.y, minf(t, 1.0))
			+ sin(minf(t, 1.0) * PI) * 65.0 * pitch_curve_direction
		)

		if pitch_position.x > PITCH_MISS_X:
			_resolve_pitch(false, "✗ STRIKE!")

	_refresh()

func _launch_pitch() -> void:
	pitch_active = true
	pitch_elapsed = 0.0
	pitch_position = PITCH_START
	pitch_index += 1
	pitch_swing_used = false

	pitch_speed = PITCH_SPEEDS[difficulty] * rng.randf_range(
		PITCH_SPEED_VARIANCE.x,
		PITCH_SPEED_VARIANCE.y
	)

	pitch_curve_direction = -1.0 if rng.randf() < ALT_PITCH_CHANCE else 1.0

	art.queue_redraw()


func _try_swing() -> void:
	if swing_clock > 0.0:
		return
	if not pitch_active:
		show_feedback("WAIT FOR THE PITCH!")
		return
	if pitch_swing_used:
		return

	pitch_swing_used = true
	swing_clock = 0.28

	var time_to_plate := (HIT_POINT.x - pitch_position.x) / pitch_speed
	var inside_timing := absf(time_to_plate) <= HIT_WINDOW
	var inside_height := absf(pitch_position.y - HIT_POINT.y) <= HIT_ZONE_HALF_HEIGHT

	if inside_timing and inside_height:
		_resolve_pitch(true, "✓ SOLID HIT!")
	elif time_to_plate > HIT_WINDOW:
		_resolve_pitch(false, "✗ TOO EARLY!")
	else:
		_resolve_pitch(false, "✗ TOO LATE!")

func _resolve_pitch(was_hit: bool, message: String) -> void:
	if not pitch_active:
		return
	pitch_active = false
	pitches_resolved += 1
	if was_hit:
		hits += 1
	show_feedback(message, UI.SUCCESS if was_hit else UI.REJECT, 0.75)
	if pitches_resolved >= PITCH_COUNTS[difficulty]:
		var success := hits >= HIT_TARGETS[difficulty]
		var result_message := "YOU GOT %d HITS!" % hits if success else "ONLY %d HITS. KEEP PRACTICING!" % hits
		_finish_round(success, result_message)
	else:
		countdown = rng.randf_range(COUNTDOWNS[difficulty].x, COUNTDOWNS[difficulty].y)


func _refresh() -> void:
	if timer == null or meter == null:
		return
	timer.text = "TIME %.1f" % _seconds_left
	meter.text = "HITS %d / %d     PITCH %d / %d" % [
		hits, HIT_TARGETS[difficulty], pitches_resolved, PITCH_COUNTS[difficulty]
	]
	art.queue_redraw()




func _draw_scene() -> void:
	# Sky and distant stadium.
	art.draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color("#8fc8d1"))
	art.draw_rect(Rect2(0.0, 185.0, 1280.0, 145.0), Color("#536b78"))

	# Stadium seating.
	for row in range(4):
		var y := 205.0 + float(row) * 27.0
		art.draw_rect(
			Rect2(0.0, y, 1280.0, 20.0),
			Color("#344b5a") if row % 2 == 0 else Color("#405b68")
		)
		for x in range(20):
			var seat_x := float(x) * 68.0 + float(row % 2) * 34.0
			art.draw_rect(
				Rect2(seat_x, y + 4.0, 24.0, 12.0),
				Color("#d5b46a") if x % 3 == 0 else Color("#8299a0")
			)

	# Outfield grass.
	art.draw_rect(Rect2(0.0, 315.0, 1280.0, 405.0), Color("#4f914b"))

	# Alternating grass sections.
	for i in range(6):
		var x := float(i) * 230.0
		art.draw_rect(
			Rect2(x, 315.0, 115.0, 405.0),
			Color("#579b52")
		)

	# Infield dirt: broad perspective area connecting mound to home plate.
	art.draw_colored_polygon(PackedVector2Array([
		Vector2(150.0, 390.0),
		Vector2(430.0, 355.0),
		Vector2(1040.0, 500.0),
		Vector2(1280.0, 720.0),
		Vector2(0.0, 720.0)
	]), Color("#b98b60"))

	# Pitcher's mound.
	art.draw_ellipse_placeholder if false else null
	art.draw_circle(Vector2(300.0, 445.0), 82.0, Color("#c99b6b"))
	art.draw_circle(Vector2(300.0, 438.0), 65.0, Color("#d3a779"))

	# Home plate area.
	art.draw_circle(Vector2(875.0, 555.0), 105.0, Color("#c99b6b"))
	art.draw_circle(Vector2(875.0, 555.0), 82.0, Color("#d3a779"))

	# Home plate.
	art.draw_colored_polygon(PackedVector2Array([
		Vector2(850.0, 548.0),
		Vector2(900.0, 548.0),
		Vector2(900.0, 570.0),
		Vector2(875.0, 590.0),
		Vector2(850.0, 570.0)
	]), Color("#fff4d6"))

	# Pitcher and batter placeholders.
	art.draw_texture_rect(PITCHER_TEXTURE, PITCHER_RECT, false)
	art.draw_texture_rect(BATTER_TEXTURE, BATTER_RECT, false)

	# Strike zone.

	var hit_zone_half_width := (
		PITCH_SPEEDS[0]
		* PITCH_SPEED_VARIANCE.y
		* HIT_WINDOW
		* 0.6
	)

	var hit_zone := Rect2(
		HIT_POINT.x - hit_zone_half_width,
		HIT_POINT.y - HIT_ZONE_HALF_HEIGHT,
		hit_zone_half_width * 2.0,
		HIT_ZONE_HALF_HEIGHT * 2.0
	)

	art.draw_rect(hit_zone, Color("#ffffff", 0.12))
	art.draw_rect(hit_zone, Color("#ffffff", 0.85), false, 3.0)

	# Bat animation.
	var bat_start := Vector2(990.0, 475.0)
	var bat_end := Vector2(920.0, 415.0)
	if swing_clock > 0.0:
		var progress := 1.0 - swing_clock / 0.28
		var angle := lerpf(-0.75, 0.8, progress)
		bat_end = bat_start + Vector2(cos(angle), sin(angle)) * 105.0

	art.draw_line(bat_start, bat_end, Color("#6b3f24"), 15.0)
	art.draw_line(bat_start, bat_end, Color("#d8a35d"), 8.0)

	# Ball.
	if pitch_active:
		art.draw_circle(pitch_position, 15.0, Color("#f8f4e8"))
		art.draw_arc(pitch_position, 15.0, 0.0, TAU, 24, Color("#d7d0c4"), 2.0)
		art.draw_line(
			pitch_position + Vector2(-8.0, -5.0),
			pitch_position + Vector2(8.0, 5.0),
			Color("#c95b58"),
			2.0
		)
		art.draw_line(
			pitch_position + Vector2(-8.0, 5.0),
			pitch_position + Vector2(8.0, -5.0),
			Color("#c95b58"),
			2.0
		)

	# Scoreboard
	art.draw_rect(Rect2(1010.0, 55.0, 220.0, 90.0), Color("#022851"))
	art.draw_rect(Rect2(1018.0, 63.0, 204.0, 74.0), Color("#14121a"))
	
	var scoreboard_font := ThemeDB.fallback_font
	var scoreboard_text := "GO AGS!"
	var font_size := 30

	var text_width := scoreboard_font.get_string_size(
		scoreboard_text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size
	).x

	art.draw_string(
		scoreboard_font,
		Vector2(1118.0 - text_width / 2.0, 109.0),
		scoreboard_text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		Color("#ffdf00")
	)
