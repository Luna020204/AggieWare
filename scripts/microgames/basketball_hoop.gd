extends "res://scripts/core/microgame_base.gd"

## Move the UC Davis ARC basketball hoop left and right to catch arcing shots.
const UI := preload("res://scripts/ui/microgame_ui.gd")
const INK := Color("#14121a")
const DURATIONS: Array[float] = [9.0, 8.0, 7.0]
const TARGET_CATCHES: Array[int] = [3, 4, 5]
const HOOP_WIDTHS: Array[float] = [150.0, 125.0, 100.0]
const SPAWN_INTERVALS: Array[float] = [1.85, 1.35, 0.95]
const MAX_ACTIVE_BALLS: Array[int] = [1, 2, 3]
const FLIGHT_TIMES: Array[float] = [1.65, 1.35, 1.12]
const GRAVITIES: Array[float] = [680.0, 860.0, 1080.0]
const MISS_LIMITS: Array[int] = [3, 2, 2]

const HOOP_MIN_X := 130.0
const HOOP_MAX_X := 1150.0
const RIM_Y := 520.0
const FLOOR_Y := 655.0
const BALL_RADIUS := 22.0
const HOOP_SPEED := 740.0
const MAX_STEP := 1.0 / 120.0

var _hoop_x := 640.0
var _caught := 0
var _missed := 0
var _spawn_clock := 0.0
var _swish_timer := 0.0
var _elapsed := 0.0
var _balls: Array[Dictionary] = []
var _sparkles: Array[Dictionary] = []
var _art: Control
var _status_label: Label
var _timer_label: Label
var _rng := RandomNumberGenerator.new()


func get_round_seconds() -> float:
	return DURATIONS[clampi(difficulty, 0, 2)]


func _input(event: InputEvent) -> void:
	if can_interact() and event is InputEventMouseMotion:
		var local_mouse: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		_hoop_x = clampf(local_mouse.x, HOOP_MIN_X, HOOP_MAX_X)


func _build_ui() -> void:
	_rng.randomize()
	_art = UI.pixel_canvas(self, _draw_world)
	var header := UI.build_header(self, "BASKETBALL HOOP", "MOVE HOOP LEFT / RIGHT TO CATCH.", show_internal_timer)
	_timer_label = header.timer
	_status_label = UI.label(self, "", Vector2(30, 65), 14, UI.TEXT, Vector2(680, 20))


func _reset_game() -> void:
	var diff := clampi(difficulty, 0, 2)
	_hoop_x = 640.0
	_caught = 0
	_missed = 0
	_spawn_clock = maxf(0.0, SPAWN_INTERVALS[diff] - 0.25)
	_swish_timer = 0.0
	_elapsed = 0.0
	_balls.clear()
	_sparkles.clear()
	UI.set_status(_status_label, "")
	_update_status()
	_timer_label.text = "TIME %.1f" % _seconds_left
	_art.queue_redraw()


func spawn_ball_above_hoop() -> void:
	var origin := Vector2(_hoop_x, RIM_Y - 12.0)
	_balls.append({
		"pos": origin,
		"prev_pos": origin,
		"vel": Vector2(0.0, 360.0),
		"spin": 3.0,
		"angle": 0.0,
		"scored": false,
		"target_x": _hoop_x,
	})
	_art.queue_redraw()


func _spawn_ball() -> void:
	var diff := clampi(difficulty, 0, 2)
	var mode := _rng.randi_range(0, 2)
	var origin := Vector2.ZERO
	var target_x := _rng.randf_range(180.0, 1100.0)
	match mode:
		0:
			origin = Vector2(55.0, _rng.randf_range(260.0, 380.0))
			target_x = _rng.randf_range(250.0, 1080.0)
		1:
			origin = Vector2(1225.0, _rng.randf_range(260.0, 380.0))
			target_x = _rng.randf_range(200.0, 1030.0)
		_:
			origin = Vector2(_rng.randf_range(180.0, 1100.0), 140.0)
	var g := GRAVITIES[diff]
	var flight := FLIGHT_TIMES[diff] * _rng.randf_range(0.92, 1.08)
	if mode == 2:
		flight *= 0.85
	var vy := (RIM_Y - origin.y - 0.5 * g * flight * flight) / flight
	if vy < 0.0:
		var peak_y := origin.y - (vy * vy) / (2.0 * g)
		if peak_y < 85.0:
			flight *= 0.82
			vy = (RIM_Y - origin.y - 0.5 * g * flight * flight) / flight
	var vx := (target_x - origin.x) / flight
	_balls.append({
		"pos": origin,
		"prev_pos": origin,
		"vel": Vector2(vx, vy),
		"spin": _rng.randf_range(-5.0, 5.0),
		"angle": 0.0,
		"scored": false,
		"target_x": target_x,
	})


func _update_game(delta: float) -> void:
	_timer_label.text = "TIME %.1f" % _seconds_left
	var direction := InputActions.get_strength(InputActions.ACTION_RIGHT) - InputActions.get_strength(InputActions.ACTION_LEFT)
	var remaining := maxf(delta, 0.0)
	var diff := clampi(difficulty, 0, 2)
	while remaining > 0.0 and not _ended:
		var step := minf(remaining, MAX_STEP)
		remaining -= step
		_elapsed += step
		_swish_timer = maxf(0.0, _swish_timer - step)
		_hoop_x = clampf(_hoop_x + direction * HOOP_SPEED * step, HOOP_MIN_X, HOOP_MAX_X)
		_step_spawner(step, diff)
		_step_balls(step, diff)
		_step_sparkles(step)
		if _ended:
			return
	_art.queue_redraw()


func _step_spawner(step: float, diff: int) -> void:
	_spawn_clock += step
	if _balls.is_empty():
		var min_clock := SPAWN_INTERVALS[diff] - 0.35
		if _spawn_clock < min_clock:
			_spawn_clock = min_clock
	while _spawn_clock >= SPAWN_INTERVALS[diff]:
		_spawn_clock -= SPAWN_INTERVALS[diff]
		if _balls.size() < MAX_ACTIVE_BALLS[diff]:
			_spawn_ball()


func _step_balls(step: float, diff: int) -> void:
	var g := GRAVITIES[diff]
	var half_rim := HOOP_WIDTHS[diff] * 0.5
	var index := _balls.size() - 1
	while index >= 0:
		var ball: Dictionary = _balls[index]
		var prev_pos: Vector2 = ball["pos"]
		var vel: Vector2 = ball["vel"]
		vel.y += g * step
		var pos: Vector2 = prev_pos + vel * step
		ball["prev_pos"] = prev_pos
		ball["pos"] = pos
		ball["vel"] = vel
		ball["angle"] = float(ball["angle"]) + float(ball["spin"]) * step

		if not bool(ball["scored"]) and vel.y > 0.0 and prev_pos.y <= RIM_Y and pos.y >= RIM_Y:
			var denom := maxf(pos.y - prev_pos.y, 0.0001)
			var t := clampf((RIM_Y - prev_pos.y) / denom, 0.0, 1.0)
			var cross_x := lerpf(prev_pos.x, pos.x, t)
			var dist := absf(cross_x - _hoop_x)
			if dist <= half_rim - BALL_RADIUS * 0.25:
				ball["scored"] = true
				_caught += 1
				_swish_timer = 0.35
				_spawn_swish_sparkles()
				_update_status()
				if _caught >= TARGET_CATCHES[diff]:
					_art.queue_redraw()
					_finish_round(true, "SWISH! ALL CAUGHT!")
					return
			elif dist <= half_rim + BALL_RADIUS * 0.65:
				var push_dir := 1.0 if cross_x >= _hoop_x else -1.0
				vel.y = -absf(vel.y) * 0.45
				vel.x = push_dir * maxf(absf(vel.x) * 0.7, 160.0)
				pos.y = RIM_Y - 2.0
				ball["vel"] = vel
				ball["pos"] = pos

		if not bool(ball["scored"]) and pos.y >= FLOOR_Y:
			_balls.remove_at(index)
			_missed += 1
			_update_status()
			if _missed >= MISS_LIMITS[diff]:
				_art.queue_redraw()
				_finish_round(false, "MISSED TOO MANY!")
				return
			show_feedback("MISSED SHOT!", UI.REJECT, 0.8)
		elif bool(ball["scored"]) and pos.y > RIM_Y + 95.0:
			_balls.remove_at(index)
		index -= 1


func _spawn_swish_sparkles() -> void:
	for i: int in 6:
		var angle := float(i) * TAU / 6.0
		_sparkles.append({
			"pos": Vector2(_hoop_x, RIM_Y + 22.0),
			"vel": Vector2(cos(angle), sin(angle)) * 140.0,
			"life": 0.35,
		})


func _step_sparkles(step: float) -> void:
	var i := _sparkles.size() - 1
	while i >= 0:
		var sp: Dictionary = _sparkles[i]
		sp["life"] = float(sp["life"]) - step
		if float(sp["life"]) <= 0.0:
			_sparkles.remove_at(i)
		else:
			sp["pos"] = Vector2(sp["pos"]) + Vector2(sp["vel"]) * step
		i -= 1


func _update_status() -> void:
	var diff := clampi(difficulty, 0, 2)
	_status_label.text = "CAUGHT %d / %d   MISSED %d / %d" % [_caught, TARGET_CATCHES[diff], _missed, MISS_LIMITS[diff]]


func _on_timeout() -> void:
	var diff := clampi(difficulty, 0, 2)
	if _caught >= TARGET_CATCHES[diff]:
		_finish_round(true, "SWISH! ALL CAUGHT!")
	else:
		_finish_round(false, "NEEDED %d CATCHES!" % TARGET_CATCHES[diff])


func _update_intro_progress(elapsed: float, duration: float) -> void:
	_status_label.visible = duration <= 0.0 or elapsed >= duration


func _show_result(_success: bool, _message: String) -> void:
	_status_label.hide()
	_art.queue_redraw()


func _draw_world() -> void:
	var diff := clampi(difficulty, 0, 2)
	_draw_arc_gym()
	_draw_hoop_stand(HOOP_WIDTHS[diff])
	for ball: Dictionary in _balls:
		_draw_ball(ball)
	for sp: Dictionary in _sparkles:
		var p: Vector2 = sp["pos"]
		_art.draw_rect(Rect2(p - Vector2(5.0, 5.0), Vector2(10.0, 10.0)), Color("#ffbf00"))


func _draw_arc_gym() -> void:
	# Upper gym wall
	_art.draw_rect(Rect2(0, 0, 1280, 480), Color("#1d2f44"))
	for panel: int in 8:
		_art.draw_rect(Rect2(panel * 160, 0, 5, 480), Color("#273f59"))

	# High ARC clerestory windows
	for w: int in 4:
		var wx := 95.0 + float(w) * 290.0
		_art.draw_rect(Rect2(wx, 45, 190, 80), INK)
		_art.draw_rect(Rect2(wx + 5, 50, 180, 70), Color("#38667d"))
		_art.draw_rect(Rect2(wx + 5, 50, 180, 15), Color("#6394a6"))
		_art.draw_rect(Rect2(wx + 90, 50, 10, 70), INK)

	# UC Davis Aggie Blue & Gold banners
	for b: int in 3:
		var bx := 215.0 + float(b) * 380.0
		_art.draw_rect(Rect2(bx, 150, 90, 120), INK)
		_art.draw_rect(Rect2(bx + 5, 155, 80, 110), Color("#022851"))
		_art.draw_rect(Rect2(bx + 15, 175, 60, 15), Color("#ffbf00"))
		_art.draw_rect(Rect2(bx + 25, 205, 40, 35), Color("#ffbf00"))

	# Gym bleachers along lower wall
	_art.draw_rect(Rect2(0, 350, 1280, 130), Color("#25374a"))
	for row: int in 4:
		var ry := 365.0 + float(row) * 28.0
		_art.draw_rect(Rect2(0, ry, 1280, 12), Color("#6b7f91") if row % 2 == 0 else Color("#4e6275"))
		_art.draw_rect(Rect2(0, ry + 12, 1280, 5), INK)

	# Maple hardwood court floor
	_art.draw_rect(Rect2(0, 480, 1280, 240), Color("#c58b4b"))
	_art.draw_rect(Rect2(0, 480, 1280, 10), INK)
	for plank: int in 6:
		var py := 500.0 + float(plank) * 35.0
		_art.draw_rect(Rect2(0, py, 1280, 5), Color("#a86e34"))
	# Aggie Blue painted key & center markings
	_art.draw_rect(Rect2(440, 520, 400, 165), Color("#022851"))
	_art.draw_rect(Rect2(440, 520, 400, 165), Color("#ffbf00"), false, 5.0)
	# Pixel-snapped 5 px court arc matching the 5x pixel art style
	var prev_cell := Vector2(-1.0, -1.0)
	for step_i: int in 141:
		var a := lerpf(PI, TAU, float(step_i) / 140.0)
		var cell := Vector2(roundf((640.0 + cos(a) * 260.0) / 5.0) * 5.0, roundf((620.0 + sin(a) * 260.0) / 5.0) * 5.0)
		if cell != prev_cell:
			_art.draw_rect(Rect2(cell, Vector2(5.0, 5.0)), Color("#f2ede0"))
			prev_cell = cell


func _draw_hoop_stand(hoop_width: float) -> void:
	var half := hoop_width * 0.5
	var sway := sin(_elapsed * 26.0) * 10.0 if _swish_timer > 0.0 else 0.0

	# Wheeled portable ARC hoop base & stanchion behind the backboard
	_art.draw_rect(Rect2(_hoop_x - 15.0, RIM_Y + 55.0, 30.0, 115.0), INK)
	_art.draw_rect(Rect2(_hoop_x - 10.0, RIM_Y + 60.0, 20.0, 105.0), Color("#4c5c6b"))
	_art.draw_rect(Rect2(_hoop_x - 50.0, FLOOR_Y - 10.0, 100.0, 25.0), INK)
	_art.draw_rect(Rect2(_hoop_x - 45.0, FLOOR_Y - 5.0, 90.0, 15.0), Color("#022851"))
	_art.draw_circle(Vector2(_hoop_x - 30.0, FLOOR_Y + 15.0), 10.0, INK)
	_art.draw_circle(Vector2(_hoop_x + 30.0, FLOOR_Y + 15.0), 10.0, INK)

	# Backboard behind the rim
	var board_w := hoop_width + 45.0
	var board_rect := Rect2(_hoop_x - board_w * 0.5, RIM_Y - 85.0, board_w, 80.0)
	_art.draw_rect(Rect2(board_rect.position - Vector2(5, 5), board_rect.size + Vector2(10, 10)), INK)
	_art.draw_rect(board_rect, Color("#eef3f7"))
	_art.draw_rect(board_rect, Color("#022851"), false, 5.0)
	_art.draw_rect(Rect2(_hoop_x - 30.0, RIM_Y - 45.0, 60.0, 40.0), Color("#ffbf00"), false, 5.0)

	# White diamond-mesh net
	var net_bottom := RIM_Y + 60.0
	var top_left := Vector2(_hoop_x - half + 10.0, RIM_Y + 5.0)
	var top_right := Vector2(_hoop_x + half - 10.0, RIM_Y + 5.0)
	var bot_left := Vector2(_hoop_x - half * 0.55 + sway, net_bottom)
	var bot_right := Vector2(_hoop_x + half * 0.55 + sway, net_bottom)
	for s: int in 5:
		var t := float(s) / 4.0
		var p_top := top_left.lerp(top_right, t)
		var p_bot := bot_left.lerp(bot_right, t)
		_art.draw_line(p_top, p_bot, Color("#eef3f7"), 5.0)
	_art.draw_line(top_left.lerp(bot_left, 0.45), top_right.lerp(bot_right, 0.45), Color("#c9d8dd"), 5.0)
	_art.draw_line(top_left.lerp(bot_left, 0.78), top_right.lerp(bot_right, 0.78), Color("#c9d8dd"), 5.0)

	# Bright orange rim
	var rim_color := Color("#ffd166") if _swish_timer > 0.0 else Color("#e86a2c")
	_art.draw_rect(Rect2(_hoop_x - half - 5.0, RIM_Y - 5.0, hoop_width + 10.0, 15.0), INK)
	_art.draw_rect(Rect2(_hoop_x - half, RIM_Y, hoop_width, 10.0), rim_color)


func _draw_ball(ball: Dictionary) -> void:
	var pos: Vector2 = ball["pos"]
	var angle: float = float(ball["angle"])
	# Subtle shadow on court below the ball
	var height_ratio := clampf((FLOOR_Y - pos.y) / 500.0, 0.0, 1.0)
	var shadow_w := lerpf(38.0, 14.0, height_ratio)
	_art.draw_rect(Rect2(pos.x - shadow_w * 0.5, FLOOR_Y + 10.0, shadow_w, 8.0), Color(0.08, 0.07, 0.1, 0.45))

	# Pixel basketball
	_art.draw_circle(pos, BALL_RADIUS + 4.0, INK)
	_art.draw_circle(pos, BALL_RADIUS, Color("#e86a2c"))
	_art.draw_circle(pos + Vector2(-5.0, -5.0), BALL_RADIUS * 0.45, Color("#f48c42"))
	var axis_x := Vector2(cos(angle), sin(angle)) * (BALL_RADIUS - 3.0)
	var axis_y := Vector2(-sin(angle), cos(angle)) * (BALL_RADIUS - 3.0)
	_art.draw_line(pos - axis_x, pos + axis_x, INK, 4.0)
	_art.draw_line(pos - axis_y, pos + axis_y, INK, 4.0)
