extends "res://scripts/core/microgame_base.gd"

## Balance a tipping stack of textbooks across the UC Davis Quad until time runs out.
const UI := preload("res://scripts/ui/microgame_ui.gd")
const INK := Color("#14121a")
const DURATIONS: Array[float] = [9.0, 8.0, 7.0]
const BOOK_COUNTS: Array[int] = [5, 7, 9]
const GRAVITY_TORQUE: Array[float] = [2.4, 3.2, 4.1]
const CONTROL_TORQUE: Array[float] = [4.8, 5.4, 6.0]
const DAMPING: Array[float] = [2.6, 2.2, 1.9]
const MAX_ANGLE: Array[float] = [0.78, 0.72, 0.66]
const GUST_INTERVALS: Array[float] = [0.0, 2.6, 1.8]
const GUST_DURATIONS: Array[float] = [0.0, 0.75, 0.85]
const GUST_STRENGTHS: Array[float] = [0.0, 1.25, 1.85]
const GUST_WARN_SECONDS := 0.35
const MAX_STEP := 1.0 / 120.0
const BOOK_COLORS: Array[Color] = [
	Color("#022851"),
	Color("#c98a3a"),
	Color("#b84a39"),
	Color("#4f7b63"),
	Color("#3c7a89"),
	Color("#7c587a"),
	Color("#ffbf00"),
]

var _angle := 0.0
var _angular_vel := 0.0
var _elapsed := 0.0
var _gust_clock := 0.0
var _gust_dir := 0.0
var _gust_timer := 0.0
var _gust_warn := 0.0
var _toppled := false
var _fall_dir := 0.0
var _books: Array[Dictionary] = []
var _scattered_books: Array[Dictionary] = []
var _art: Control
var _status_label: Label
var _timer_label: Label
var _rng := RandomNumberGenerator.new()


func get_round_seconds() -> float:
	return DURATIONS[clampi(difficulty, 0, 2)]


func _build_ui() -> void:
	_rng.randomize()
	UI.add_backdrop(self, "campus")
	_art = UI.pixel_canvas(self, _draw_world)
	var header := UI.build_header(self, "TEXTBOOKS", "LEAN LEFT / RIGHT TO BALANCE.", show_internal_timer)
	_timer_label = header.timer
	_status_label = UI.label(self, "", Vector2(30, 65), 21, UI.TEXT, Vector2(640, 30))


func _reset_game() -> void:
	var initial_sign := -1.0 if _rng.randi() % 2 == 0 else 1.0
	_angle = initial_sign * 0.08
	_angular_vel = initial_sign * 0.05
	_elapsed = 0.0
	_gust_clock = 0.0
	_gust_dir = 0.0
	_gust_timer = 0.0
	_gust_warn = 0.0
	_toppled = false
	_fall_dir = 0.0
	_scattered_books.clear()
	_build_book_stack()
	UI.set_status(_status_label, "")
	_update_status()
	_timer_label.text = "TIME %.1f" % _seconds_left
	_art.queue_redraw()


func _build_book_stack() -> void:
	_books.clear()
	var count := BOOK_COUNTS[clampi(difficulty, 0, 2)]
	for i: int in count:
		var width := 130.0 - float(i % 3) * 10.0 - float(i) * 3.0
		var height := 25.0 + float((i + 1) % 2) * 5.0
		_books.append({
			"color": BOOK_COLORS[i % BOOK_COLORS.size()],
			"width": clampf(width, 80.0, 140.0),
			"height": height,
			"offset_x": float((i % 3) - 1) * 5.0,
		})


func _update_game(delta: float) -> void:
	_timer_label.text = "TIME %.1f" % _seconds_left
	var input_dir := InputActions.get_strength(InputActions.ACTION_RIGHT) - InputActions.get_strength(InputActions.ACTION_LEFT)
	var remaining := maxf(delta, 0.0)
	var diff := clampi(difficulty, 0, 2)
	while remaining > 0.0 and not _ended:
		var step := minf(remaining, MAX_STEP)
		remaining -= step
		_elapsed += step
		var gust_accel := _step_gust(step, diff)
		if absf(_angle) < 0.03 and absf(_angular_vel) < 0.05 and is_zero_approx(input_dir):
			var nudge_sign := 1.0 if _angle >= 0.0 else -1.0
			_angular_vel += nudge_sign * 0.12 * step
		var accel := (
			sin(_angle) * GRAVITY_TORQUE[diff]
			+ input_dir * CONTROL_TORQUE[diff]
			+ gust_accel
			- _angular_vel * DAMPING[diff]
		)
		_angular_vel += accel * step
		_angle += _angular_vel * step
		if absf(_angle) >= MAX_ANGLE[diff]:
			_trigger_topple(signf(_angle))
			return
	_update_status()
	_art.queue_redraw()


func _step_gust(step: float, diff: int) -> float:
	if GUST_INTERVALS[diff] <= 0.0:
		return 0.0
	if _gust_timer > 0.0:
		_gust_timer = maxf(0.0, _gust_timer - step)
		return _gust_dir * GUST_STRENGTHS[diff]
	if _gust_warn > 0.0:
		_gust_warn = maxf(0.0, _gust_warn - step)
		if _gust_warn <= 0.0:
			_gust_timer = GUST_DURATIONS[diff]
		return 0.0
	_gust_clock += step
	if _gust_clock >= GUST_INTERVALS[diff]:
		_gust_clock -= GUST_INTERVALS[diff]
		_gust_dir = -1.0 if _rng.randi() % 2 == 0 else 1.0
		_gust_warn = GUST_WARN_SECONDS
	return 0.0


func _trigger_topple(direction: float) -> void:
	_toppled = true
	_fall_dir = direction if not is_zero_approx(direction) else 1.0
	_scattered_books.clear()
	for i: int in _books.size():
		var book: Dictionary = _books[i]
		_scattered_books.append({
			"pos": Vector2(640.0 + _fall_dir * (70.0 + float(i) * 32.0), 545.0 + float(i % 3) * 28.0),
			"rot": _fall_dir * (0.45 + float(i) * 0.24),
			"book": book,
		})
	_art.queue_redraw()
	_finish_round(false, "BOOKS TOPPLED!")


func _update_status() -> void:
	var diff := clampi(difficulty, 0, 2)
	var wind_note := "STEADY"
	if _gust_warn > 0.0 or _gust_timer > 0.0:
		wind_note = "WIND >>>" if _gust_dir > 0.0 else "<<< WIND"
	elif absf(_angle) > MAX_ANGLE[diff] * 0.72:
		wind_note = "DANGER!"
	_status_label.text = "STACK %d   %s" % [_books.size(), wind_note]


func _on_timeout() -> void:
	_finish_round(true, "STACK BALANCED!")


func _update_intro_progress(elapsed: float, duration: float) -> void:
	_status_label.visible = duration <= 0.0 or elapsed >= duration


func _show_result(_success: bool, _message: String) -> void:
	_status_label.hide()
	_art.queue_redraw()


func _draw_world() -> void:
	var diff := clampi(difficulty, 0, 2)
	var lean_ratio := clampf(_angle / MAX_ANGLE[diff], -1.0, 1.0)
	var walk_bob := sin(_elapsed * 7.0) * 5.0 if not _toppled else 0.0
	var brace_x := clampf(-lean_ratio * 25.0, -25.0, 25.0)
	var student_base := Vector2(640.0 + brace_x, 560.0 + walk_bob)

	_draw_wind()
	_draw_student(student_base, lean_ratio)
	if _toppled:
		_draw_toppled_books()
	else:
		_draw_book_stack(student_base + Vector2(0.0, -75.0))
	_draw_balance_gauge(lean_ratio)


func _draw_wind() -> void:
	if _gust_warn <= 0.0 and _gust_timer <= 0.0:
		return
	var color := Color("#ffd166") if _gust_warn > 0.0 else Color("#d6eef8")
	var phase := _elapsed * 520.0 * _gust_dir
	for row: int in 4:
		var y := 180.0 + float(row) * 85.0
		var x := fposmod(float(row) * 290.0 + phase, 1280.0)
		var len_px := 75.0 if _gust_timer > 0.0 else 45.0
		_art.draw_rect(Rect2(x, y, len_px, 5.0), color)
		_art.draw_rect(Rect2(x + _gust_dir * 20.0, y + 10.0, len_px * 0.6, 5.0), Color("#73e6a8"))


func _draw_student(base: Vector2, lean_ratio: float) -> void:
	# Legs (walking motion)
	var stride := sin(_elapsed * 7.0) * 10.0 if not _toppled else 0.0
	_art.draw_rect(Rect2(base + Vector2(-25.0, 30.0), Vector2(20.0, 55.0 + stride)), Color("#1d324c"))
	_art.draw_rect(Rect2(base + Vector2(5.0, 30.0), Vector2(20.0, 55.0 - stride)), Color("#1d324c"))
	_art.draw_rect(Rect2(base + Vector2(-30.0, 80.0 + stride), Vector2(25.0, 15.0)), INK)
	_art.draw_rect(Rect2(base + Vector2(5.0, 80.0 - stride), Vector2(25.0, 15.0)), INK)

	# Hoodie torso (UC Davis Aggie Blue + Gold stripe)
	_art.draw_rect(Rect2(base + Vector2(-40.0, -45.0), Vector2(80.0, 80.0)), INK)
	_art.draw_rect(Rect2(base + Vector2(-35.0, -40.0), Vector2(70.0, 70.0)), Color("#022851"))
	_art.draw_rect(Rect2(base + Vector2(-35.0, -5.0), Vector2(70.0, 10.0)), Color("#ffbf00"))
	_art.draw_rect(Rect2(base + Vector2(-25.0, -40.0), Vector2(10.0, 55.0)), Color("#3b2e28"))
	_art.draw_rect(Rect2(base + Vector2(15.0, -40.0), Vector2(10.0, 55.0)), Color("#3b2e28"))

	# Arms raised to hold book stack
	_art.draw_rect(Rect2(base + Vector2(-60.0, -70.0), Vector2(25.0, 40.0)), Color("#022851"))
	_art.draw_rect(Rect2(base + Vector2(35.0, -70.0), Vector2(25.0, 40.0)), Color("#022851"))
	_art.draw_rect(Rect2(base + Vector2(-60.0, -80.0), Vector2(20.0, 15.0)), Color("#e6b89c"))
	_art.draw_rect(Rect2(base + Vector2(40.0, -80.0), Vector2(20.0, 15.0)), Color("#e6b89c"))

	# Head
	_art.draw_rect(Rect2(base + Vector2(-25.0, -100.0), Vector2(50.0, 50.0)), INK)
	_art.draw_rect(Rect2(base + Vector2(-20.0, -95.0), Vector2(40.0, 40.0)), Color("#e6b89c"))
	_art.draw_rect(Rect2(base + Vector2(-20.0, -95.0), Vector2(40.0, 15.0)), Color("#2b211d"))
	_art.draw_rect(Rect2(base + Vector2(-10.0, -75.0), Vector2(5.0, 5.0)), INK)
	_art.draw_rect(Rect2(base + Vector2(5.0, -75.0), Vector2(5.0, 5.0)), INK)

	if absf(lean_ratio) > 0.6 and not _toppled:
		var sweat_x := 25.0 if lean_ratio >= 0.0 else -35.0
		_art.draw_rect(Rect2(base + Vector2(sweat_x, -85.0), Vector2(10.0, 15.0)), Color("#7ce8ff"))


func _draw_book_stack(pivot: Vector2) -> void:
	var count := _books.size()
	var cursor := pivot
	for i: int in count:
		var book: Dictionary = _books[i]
		var ratio := float(i) / maxf(1.0, float(count - 1))
		var book_angle := _angle * (0.55 + 0.65 * ratio)
		var w: float = book["width"]
		var h: float = book["height"]
		var local_center := Vector2(book["offset_x"], -h * 0.5)
		var up_vec := Vector2(sin(book_angle), -cos(book_angle))
		_art.draw_set_transform(cursor, book_angle, Vector2.ONE)
		_art.draw_rect(Rect2(local_center.x - w * 0.5 - 5.0, -h - 5.0, w + 10.0, h + 10.0), INK)
		_art.draw_rect(Rect2(local_center.x - w * 0.5, -h, w, h), book["color"])
		_art.draw_rect(Rect2(local_center.x - w * 0.5 + 10.0, -h + 5.0, w - 20.0, h - 10.0), Color("#e8e2c8"))
		_art.draw_rect(Rect2(local_center.x - w * 0.5, -h, 15.0, h), book["color"])
		_art.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		cursor += up_vec * h


func _draw_toppled_books() -> void:
	for item: Dictionary in _scattered_books:
		var book: Dictionary = item["book"]
		var w: float = book["width"]
		var h: float = book["height"]
		_art.draw_set_transform(item["pos"], item["rot"], Vector2.ONE)
		_art.draw_rect(Rect2(-w * 0.5 - 5.0, -h * 0.5 - 5.0, w + 10.0, h + 10.0), INK)
		_art.draw_rect(Rect2(-w * 0.5, -h * 0.5, w, h), book["color"])
		_art.draw_rect(Rect2(-w * 0.5 + 10.0, -h * 0.5 + 5.0, w - 20.0, h - 10.0), Color("#e8e2c8"))
		_art.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_balance_gauge(lean_ratio: float) -> void:
	var bar := Rect2(520.0, 665.0, 240.0, 20.0)
	_art.draw_rect(Rect2(bar.position - Vector2(5.0, 5.0), bar.size + Vector2(10.0, 10.0)), INK)
	_art.draw_rect(Rect2(bar.position.x, bar.position.y, 40.0, 20.0), Color("#ff9e9e"))
	_art.draw_rect(Rect2(bar.position.x + 40.0, bar.position.y, 40.0, 20.0), Color("#ffd166"))
	_art.draw_rect(Rect2(bar.position.x + 80.0, bar.position.y, 80.0, 20.0), Color("#73e6a8"))
	_art.draw_rect(Rect2(bar.position.x + 160.0, bar.position.y, 40.0, 20.0), Color("#ffd166"))
	_art.draw_rect(Rect2(bar.position.x + 200.0, bar.position.y, 40.0, 20.0), Color("#ff9e9e"))
	var needle_x := clampf(640.0 + lean_ratio * 110.0, 525.0, 755.0)
	_art.draw_rect(Rect2(needle_x - 5.0, bar.position.y - 10.0, 10.0, 40.0), INK)
	_art.draw_rect(Rect2(needle_x - 2.5, bar.position.y - 5.0, 5.0, 30.0), Color("#ffbf00"))
