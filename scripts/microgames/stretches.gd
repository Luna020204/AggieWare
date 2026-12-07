extends "res://scripts/core/microgame_base.gd"
## Four pivoted limbs; mouse positions are local Control coordinates.
const UI = preload("res://scripts/ui/microgame_ui.gd")
const BACKGROUND = preload("res://assets/art/microgames/stretches/studio.png")
const COUNTS := [2, 3, 4]
const TOLERANCES := [22.0, 16.0, 11.0]
const POSES := [[-145.0, -35.0, 115.0, 65.0], [-100.0, -80.0, 145.0, 35.0], [-165.0, -15.0, 130.0, 50.0]]
const PLAYER := Vector2(900, 400)
const COACH := Vector2(360, 400)
const PIVOTS := [Vector2(-25, -25), Vector2(25, -25), Vector2(-20, 80), Vector2(20, 80)]
const LENGTH := 105.0
var angles: Array[float] = []
var targets: Array[float] = []
var dragging := -1
var matched := 0
var hold := 0.0
var art: Control
var meter: Label

func get_round_seconds() -> float:
	return [9.0, 8.0, 7.0][difficulty]

func _build_ui() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	art = UI.pixel_canvas(self, _draw_world)
	UI.build_header(self, "STRETCHES", "DRAG LIMBS TO COPY THE COACH.", show_internal_timer)
	meter = UI.label(self, "", Vector2(30, 65), 21)
	UI.label(self, "COACH", Vector2(280, 640), 28, UI.GOLD, Vector2(200, 40))
	UI.label(self, "YOU", Vector2(860, 640), 28, UI.GOLD, Vector2(200, 40))

func _reset_game() -> void:
	dragging = -1
	hold = 0.0
	angles.clear()
	targets.clear()
	for i in 4:
		var target := deg_to_rad(float(POSES[difficulty][i]))
		targets.append(target)
		angles.append(target + deg_to_rad(65.0) if i < COUNTS[difficulty] else target)
	_refresh()

func endpoint(index: int) -> Vector2:
	return PLAYER + PIVOTS[index] + Vector2.from_angle(angles[index]) * LENGTH

func is_matched(index: int) -> bool:
	return absf(wrapf(angles[index] - targets[index], -PI, PI)) <= deg_to_rad(TOLERANCES[difficulty])

func _gui_input(event: InputEvent) -> void:
	if not can_interact():
		dragging = -1
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			dragging = -1
		else:
			dragging = -1
			var nearest := 42.0
			for i in COUNTS[difficulty]:
				var distance := endpoint(i).distance_to(event.position)
				if distance < nearest:
					nearest = distance
					dragging = i
		accept_event()
	elif event is InputEventMouseMotion and dragging >= 0:
		if not event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			dragging = -1
			return
		var direction: Vector2 = event.position - (PLAYER + PIVOTS[dragging])
		if direction.length() > 15.0:
			angles[dragging] = direction.angle()
			_refresh()
		accept_event()

func _on_pause_changed(_paused: bool) -> void:
	dragging = -1

func _update_intro_progress(elapsed: float, duration: float) -> void:
	meter.visible = elapsed >= duration

func _show_result(_success: bool, _message: String) -> void:
	dragging = -1
	meter.hide()

func _update_game(delta: float) -> void:
	_refresh()
	if matched == COUNTS[difficulty]:
		hold += delta
		if hold >= 0.35: _finish_round(true, "POSE MATCHED!")
	else:
		hold = 0.0

func _refresh() -> void:
	matched = 0
	for i in COUNTS[difficulty]:
		if is_matched(i): matched += 1
	meter.text = "POSE %d / %d" % [matched, COUNTS[difficulty]]
	art.queue_redraw()

func _draw_world() -> void:
	art.draw_texture_rect(BACKGROUND, Rect2(0, 0, 1280, 720), false)
	if angles.size() != 4: return
	_draw_person(COACH, targets, false)
	_draw_person(PLAYER, angles, true)

func _draw_person(origin: Vector2, pose: Array[float], player: bool) -> void:
	var shirt := Color("e6b437") if player else Color("4ab1b6")
	art.draw_rect(Rect2(origin + Vector2(-35, -35), Vector2(70, 115)), shirt)
	art.draw_rect(Rect2(origin + Vector2(-25, -100), Vector2(50, 55)), Color("e6ad82"))
	art.draw_rect(Rect2(origin + Vector2(-25, -105), Vector2(50, 15)), Color("302e40"))
	art.draw_rect(Rect2(origin + Vector2(-15, -80), Vector2(5, 5)), UI.BG)
	art.draw_rect(Rect2(origin + Vector2(10, -80), Vector2(5, 5)), UI.BG)
	for i in 4:
		var start: Vector2 = origin + PIVOTS[i]
		var end := (start + Vector2.from_angle(pose[i]) * LENGTH).snapped(Vector2(5, 5))
		var active: bool = i < COUNTS[difficulty]
		var color := Color("e6ad82") if i < 2 else Color("2c405c")
		art.draw_line(start, end, color, 25.0, false)
		art.draw_rect(Rect2(end - Vector2(15, 15), Vector2(30, 30)), color)
		if active:
			var mark := UI.SUCCESS if player and is_matched(i) else UI.GOLD
			art.draw_rect(Rect2(end - Vector2(25, 25), Vector2(50, 50)), mark, false, 5.0)
			if player and is_matched(i):
				art.draw_line(end + Vector2(-10, 0), end + Vector2(0, 10), UI.BG, 5)
				art.draw_line(end + Vector2(0, 10), end + Vector2(15, -10), UI.BG, 5)
