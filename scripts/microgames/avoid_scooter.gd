extends "res://scripts/core/microgame_base.gd"

## Dodge tracking e-scooters rushing down a UC Davis campus bike path until time runs out.
const UI := preload("res://scripts/ui/microgame_ui.gd")
const INK := Color("#14121a")
const DURATIONS: Array[float] = [9.0, 8.0, 7.0]
const SCOOTER_SPEEDS: Array[float] = [390.0, 470.0, 560.0]
const TRACK_SPEEDS: Array[float] = [185.0, 265.0, 345.0]
const LOCK_Y: Array[float] = [365.0, 410.0, 450.0]
const SPAWN_INTERVALS: Array[float] = [1.75, 1.25, 0.88]
const MAX_ACTIVE_SCOOTERS: Array[int] = [1, 2, 3]
const TELEGRAPH_SECONDS: Array[float] = [0.42, 0.34, 0.26]

const PATH_LEFT := 250.0
const PATH_RIGHT := 1030.0
const PLAYER_MIN_X := 300.0
const PLAYER_MAX_X := 980.0
const PLAYER_Y := 585.0
const PLAYER_SPEED := 640.0
const PLAYER_HALF_W := 24.0
const PLAYER_HALF_H := 26.0
const SCOOTER_HALF_W := 22.0
const SCOOTER_HALF_H := 38.0
const MAX_STEP := 1.0 / 120.0

const SCOOTER_COLORS: Array[Color] = [
	Color("#35c9b8"),
	Color("#ffbf00"),
	Color("#e86a2c"),
]

var _player_x := 640.0
var _player_lean := 0.0
var _elapsed := 0.0
var _road_scroll := 0.0
var _spawn_clock := 0.0
var _dodged := 0
var _hit := false
var _hit_dir := 1.0
var _scooters: Array[Dictionary] = []
var _whooshes: Array[Dictionary] = []
var _art: Control
var _status_label: Label
var _timer_label: Label
var _rng := RandomNumberGenerator.new()


func get_round_seconds() -> float:
	return DURATIONS[clampi(difficulty, 0, 2)]


func _input(event: InputEvent) -> void:
	if can_interact() and event is InputEventMouseMotion:
		var local_mouse: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		var next_x := clampf(local_mouse.x, PLAYER_MIN_X, PLAYER_MAX_X)
		_player_lean = clampf((next_x - _player_x) / 18.0, -1.0, 1.0)
		_player_x = next_x


func _build_ui() -> void:
	_rng.randomize()
	_art = UI.pixel_canvas(self, _draw_world)
	var header := UI.build_header(self, "AVOID E-SCOOTER", "DODGE THE TRACKING E-SCOOTERS.", show_internal_timer)
	_timer_label = header.timer
	_status_label = UI.label(self, "", Vector2(30, 65), 21, UI.TEXT, Vector2(640, 30))


func _reset_game() -> void:
	var diff := clampi(difficulty, 0, 2)
	_player_x = 640.0
	_player_lean = 0.0
	_elapsed = 0.0
	_road_scroll = 0.0
	_spawn_clock = maxf(0.0, SPAWN_INTERVALS[diff] - 0.35)
	_dodged = 0
	_hit = false
	_hit_dir = 1.0
	_scooters.clear()
	_whooshes.clear()
	UI.set_status(_status_label, "")
	_update_status()
	_timer_label.text = "TIME %.1f" % _seconds_left
	_art.queue_redraw()


## Deterministic spawn hook for headless regression tests.
func spawn_scooter_at(spawn_x: float, spawn_y: float = 95.0, speed_y: float = -1.0, telegraph: float = 0.0) -> void:
	var diff := clampi(difficulty, 0, 2)
	var vy := speed_y if speed_y > 0.0 else SCOOTER_SPEEDS[diff]
	_scooters.append({
		"x": clampf(spawn_x, PLAYER_MIN_X, PLAYER_MAX_X),
		"y": spawn_y,
		"vx": 0.0,
		"vy": vy,
		"telegraph": maxf(0.0, telegraph),
		"locked": false,
		"counted": false,
		"color": SCOOTER_COLORS[_scooters.size() % SCOOTER_COLORS.size()],
	})
	_update_status()
	_art.queue_redraw()


func _spawn_scooter(diff: int) -> void:
	var offset := _rng.randf_range(-210.0, 210.0)
	if absf(offset) < 60.0:
		offset = 90.0 if _rng.randi() % 2 == 0 else -90.0
	var spawn_x := clampf(_player_x + offset, PLAYER_MIN_X, PLAYER_MAX_X)
	var speed_scale := _rng.randf_range(0.94, 1.08)
	_scooters.append({
		"x": spawn_x,
		"y": 95.0,
		"vx": 0.0,
		"vy": SCOOTER_SPEEDS[diff] * speed_scale,
		"telegraph": TELEGRAPH_SECONDS[diff],
		"locked": false,
		"counted": false,
		"color": SCOOTER_COLORS[_rng.randi() % SCOOTER_COLORS.size()],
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
		_road_scroll = fposmod(_road_scroll + 260.0 * step, 80.0)
		if not is_zero_approx(direction):
			_player_x = clampf(_player_x + direction * PLAYER_SPEED * step, PLAYER_MIN_X, PLAYER_MAX_X)
			_player_lean = move_toward(_player_lean, direction, step * 8.0)
		else:
			_player_lean = move_toward(_player_lean, 0.0, step * 6.0)
		_step_spawner(step, diff)
		_step_scooters(step, diff)
		_step_whooshes(step)
		if _ended:
			return
	_update_status()
	_art.queue_redraw()


func _step_spawner(step: float, diff: int) -> void:
	_spawn_clock += step
	if _scooters.is_empty():
		var min_clock := SPAWN_INTERVALS[diff] - 0.30
		if _spawn_clock < min_clock:
			_spawn_clock = min_clock
	while _spawn_clock >= SPAWN_INTERVALS[diff]:
		_spawn_clock -= SPAWN_INTERVALS[diff]
		if _scooters.size() < MAX_ACTIVE_SCOOTERS[diff]:
			_spawn_scooter(diff)


func _step_scooters(step: float, diff: int) -> void:
	var track_speed := TRACK_SPEEDS[diff]
	var lock_line := LOCK_Y[diff]
	var index := _scooters.size() - 1
	while index >= 0:
		var sc: Dictionary = _scooters[index]
		var telegraph: float = float(sc["telegraph"])
		if telegraph > 0.0:
			sc["telegraph"] = maxf(0.0, telegraph - step)
			var dx_warn := _player_x - float(sc["x"])
			sc["x"] = clampf(float(sc["x"]) + clampf(dx_warn, -track_speed * 0.45 * step, track_speed * 0.45 * step), PLAYER_MIN_X, PLAYER_MAX_X)
			index -= 1
			continue

		var prev_y: float = float(sc["y"])
		var x: float = float(sc["x"])
		var vx: float = float(sc["vx"])
		var vy: float = float(sc["vy"])

		# Track the pedestrian down the path, then lock heading close to the player so jukes feel fair.
		if not bool(sc["locked"]):
			var dx := _player_x - x
			var desired_vx := clampf(dx * 3.8, -track_speed, track_speed)
			vx = move_toward(vx, desired_vx, track_speed * 5.2 * step)
			if prev_y >= lock_line:
				sc["locked"] = true
				vx *= 0.35

		x = clampf(x + vx * step, PLAYER_MIN_X - 10.0, PLAYER_MAX_X + 10.0)
		var y := prev_y + vy * step
		sc["x"] = x
		sc["y"] = y
		sc["vx"] = vx

		var overlap_x := absf(x - _player_x) < (PLAYER_HALF_W + SCOOTER_HALF_W)
		var overlap_y := (y + SCOOTER_HALF_H >= PLAYER_Y - PLAYER_HALF_H) and (prev_y - SCOOTER_HALF_H <= PLAYER_Y + PLAYER_HALF_H)
		if overlap_x and overlap_y:
			_hit = true
			_hit_dir = 1.0 if _player_x >= x else -1.0
			_update_status()
			_art.queue_redraw()
			_finish_round(false, "HIT BY SCOOTER!")
			return

		if not bool(sc["counted"]) and y - SCOOTER_HALF_H > PLAYER_Y + PLAYER_HALF_H:
			sc["counted"] = true
			_dodged += 1
			_whooshes.append({"x": x, "y": PLAYER_Y, "life": 0.28})

		if y > 760.0:
			_scooters.remove_at(index)
		index -= 1


func _step_whooshes(step: float) -> void:
	var i := _whooshes.size() - 1
	while i >= 0:
		var w: Dictionary = _whooshes[i]
		w["life"] = float(w["life"]) - step
		if float(w["life"]) <= 0.0:
			_whooshes.remove_at(i)
		else:
			w["y"] = float(w["y"]) + 160.0 * step
		i -= 1


func _update_status() -> void:
	var note := "CLEAR"
	if _hit:
		note = "CRASH!"
	elif not _scooters.is_empty():
		note = "INCOMING %d" % _scooters.size()
	_status_label.text = "DODGED %d   %s" % [_dodged, note]


func _on_timeout() -> void:
	_finish_round(true, "DODGED THEM ALL!")


func _update_intro_progress(elapsed: float, duration: float) -> void:
	_status_label.visible = duration <= 0.0 or elapsed >= duration


func _show_result(_success: bool, _message: String) -> void:
	_status_label.hide()
	_art.queue_redraw()


func _snap(value: float) -> float:
	return roundf(value / 5.0) * 5.0


func _draw_world() -> void:
	_draw_bike_path()
	for w: Dictionary in _whooshes:
		var wx := _snap(float(w["x"]))
		var wy := _snap(float(w["y"]))
		_art.draw_rect(Rect2(wx - 25.0, wy - 20.0, 5.0, 35.0), Color("#73e6a8"))
		_art.draw_rect(Rect2(wx + 20.0, wy - 20.0, 5.0, 35.0), Color("#73e6a8"))
	_draw_student()
	for sc: Dictionary in _scooters:
		_draw_scooter(sc)


func _draw_bike_path() -> void:
	# Campus grass borders (UC Davis Arboretum / Silo corridor)
	_art.draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color("#3c7a52"))
	var scroll := _snap(_road_scroll)

	# Sidewalk strips & curbs flanking the bike path
	_art.draw_rect(Rect2(PATH_LEFT - 45.0, 0.0, 45.0, 720.0), Color("#b7bec4"))
	_art.draw_rect(Rect2(PATH_RIGHT, 0.0, 45.0, 720.0), Color("#b7bec4"))
	_art.draw_rect(Rect2(PATH_LEFT - 50.0, 0.0, 5.0, 720.0), INK)
	_art.draw_rect(Rect2(PATH_RIGHT + 45.0, 0.0, 5.0, 720.0), INK)
	_art.draw_rect(Rect2(PATH_LEFT - 5.0, 0.0, 5.0, 720.0), INK)
	_art.draw_rect(Rect2(PATH_RIGHT, 0.0, 5.0, 720.0), INK)

	# Asphalt bike corridor
	_art.draw_rect(Rect2(PATH_LEFT, 0.0, PATH_RIGHT - PATH_LEFT, 720.0), Color("#3b4452"))
	# Aggie Gold edge lines
	_art.draw_rect(Rect2(PATH_LEFT + 15.0, 0.0, 10.0, 720.0), Color("#ffbf00"))
	_art.draw_rect(Rect2(PATH_RIGHT - 25.0, 0.0, 10.0, 720.0), Color("#ffbf00"))

	# Scrolling lane dashes and campus trees
	for row: int in range(-1, 11):
		var y := _snap(float(row) * 80.0 + scroll)
		_art.draw_rect(Rect2(635.0, y, 10.0, 40.0), Color("#eef3f7"))
		_art.draw_rect(Rect2(440.0, y + 10.0, 5.0, 25.0), Color("#586578"))
		_art.draw_rect(Rect2(835.0, y + 10.0, 5.0, 25.0), Color("#586578"))
		if row % 2 == 0:
			_draw_tree(95.0, y + 20.0)
			_draw_tree(1185.0, y + 45.0)


func _draw_tree(cx: float, cy: float) -> void:
	var sx := _snap(cx)
	var sy := _snap(cy)
	_art.draw_rect(Rect2(sx - 35.0, sy - 35.0, 70.0, 70.0), INK)
	_art.draw_rect(Rect2(sx - 30.0, sy - 30.0, 60.0, 60.0), Color("#25593b"))
	_art.draw_rect(Rect2(sx - 20.0, sy - 20.0, 35.0, 35.0), Color("#4c9a64"))


func _draw_student() -> void:
	var sx := _snap(_player_x)
	var sy := _snap(PLAYER_Y)
	var bob := _snap(sin(_elapsed * 12.0) * 5.0) if not _hit else 0.0
	var lean_px := _snap(_player_lean * 10.0)
	if _hit:
		sx += _snap(_hit_dir * 20.0)

	# Shadow
	_art.draw_rect(Rect2(sx - 25.0, sy + 20.0, 50.0, 10.0), Color(0.08, 0.07, 0.1, 0.45))

	# Legs
	var step_offset := _snap(sin(_elapsed * 12.0) * 5.0) if not _hit else 0.0
	_art.draw_rect(Rect2(sx - 15.0, sy + 5.0 + step_offset, 10.0, 20.0), Color("#1d324c"))
	_art.draw_rect(Rect2(sx + 5.0, sy + 5.0 - step_offset, 10.0, 20.0), Color("#1d324c"))

	# Aggie Blue hoodie + backpack (seen from slightly behind/above)
	_art.draw_rect(Rect2(sx - 25.0 + lean_px, sy - 25.0 + bob, 50.0, 35.0), INK)
	_art.draw_rect(Rect2(sx - 20.0 + lean_px, sy - 20.0 + bob, 40.0, 25.0), Color("#022851"))
	_art.draw_rect(Rect2(sx - 20.0 + lean_px, sy - 5.0 + bob, 40.0, 5.0), Color("#ffbf00"))
	_art.draw_rect(Rect2(sx - 15.0 + lean_px, sy - 15.0 + bob, 30.0, 20.0), Color("#3b2e28"))

	# Head
	_art.draw_rect(Rect2(sx - 15.0 + lean_px, sy - 45.0 + bob, 30.0, 25.0), INK)
	_art.draw_rect(Rect2(sx - 10.0 + lean_px, sy - 40.0 + bob, 20.0, 15.0), Color("#2b211d"))

	if _hit:
		_art.draw_rect(Rect2(sx - 25.0, sy - 55.0, 10.0, 10.0), Color("#ff9e9e"))
		_art.draw_rect(Rect2(sx + 15.0, sy - 55.0, 10.0, 10.0), Color("#ffbf00"))


func _draw_scooter(sc: Dictionary) -> void:
	var sx := _snap(float(sc["x"]))
	var sy := _snap(float(sc["y"]))
	var color: Color = sc["color"]
	var telegraph: float = float(sc["telegraph"])

	if telegraph > 0.0:
		# Telegraph warning sign at top of lane before the scooter rushes down
		var flash := int(_elapsed * 16.0) % 2 == 0
		var warn_col := Color("#ff5c5c") if flash else Color("#ffbf00")
		_art.draw_rect(Rect2(sx - 20.0, 85.0, 40.0, 40.0), INK)
		_art.draw_rect(Rect2(sx - 15.0, 90.0, 30.0, 30.0), warn_col)
		_art.draw_rect(Rect2(sx - 5.0, 95.0, 10.0, 12.0), INK)
		_art.draw_rect(Rect2(sx - 5.0, 110.0, 10.0, 5.0), INK)
		# Vertical approach guide ticks
		for tick: int in 4:
			_art.draw_rect(Rect2(sx - 2.5, 135.0 + float(tick) * 25.0, 5.0, 10.0), warn_col)
		return

	# Headlight beam cone ahead of the scooter
	_art.draw_rect(Rect2(sx - 15.0, sy + 35.0, 30.0, 25.0), Color(1.0, 0.92, 0.55, 0.25))
	_art.draw_rect(Rect2(sx - 25.0, sy + 60.0, 50.0, 20.0), Color(1.0, 0.92, 0.55, 0.14))

	# Scooter deck & wheels
	_art.draw_rect(Rect2(sx - 15.0, sy - 40.0, 30.0, 80.0), INK)
	_art.draw_rect(Rect2(sx - 10.0, sy - 35.0, 20.0, 70.0), color)
	_art.draw_rect(Rect2(sx - 5.0, sy + 30.0, 10.0, 15.0), INK)
	_art.draw_rect(Rect2(sx - 5.0, sy - 45.0, 10.0, 10.0), INK)

	# Handlebars + headlight
	_art.draw_rect(Rect2(sx - 25.0, sy + 10.0, 50.0, 10.0), INK)
	_art.draw_rect(Rect2(sx - 20.0, sy + 12.5, 40.0, 5.0), Color("#eef3f7"))
	_art.draw_rect(Rect2(sx - 5.0, sy + 20.0, 10.0, 5.0), Color("#fff3a1"))

	# Rider torso + helmet
	_art.draw_rect(Rect2(sx - 20.0, sy - 20.0, 40.0, 25.0), INK)
	_art.draw_rect(Rect2(sx - 15.0, sy - 15.0, 30.0, 15.0), Color("#26384d"))
	_art.draw_rect(Rect2(sx - 15.0, sy - 35.0, 30.0, 20.0), INK)
	_art.draw_rect(Rect2(sx - 10.0, sy - 30.0, 20.0, 15.0), Color("#eef3f7"))

	# Subtle tracking indicator while actively homing
	if not bool(sc["locked"]):
		_art.draw_rect(Rect2(sx - 5.0, sy + 40.0, 10.0, 5.0), Color("#ff5c5c"))
