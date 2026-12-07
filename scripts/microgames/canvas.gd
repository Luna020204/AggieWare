extends "res://scripts/core/microgame_base.gd"

## Upload the correct file, then submit; higher difficulties move the targets.
const UI := preload("res://scripts/ui/microgame_ui.gd")
const CardDrag := preload("res://scripts/core/card_drag.gd")
const ROUND_SECONDS: Array[float] = [9.0, 8.0, 7.0]
const DECOY_NAMES: Array[String] = ["notes.txt", "lecture.pdf", "draft.zip"]
## Friday's last round: the whole team's final project is due.
const FINAL_TARGET := "aggieware.zip"
const FINAL_DECOYS: Array[String] = ["final_v2.zip", "real_final.zip", "draft.zip"]
const ZONE_LABEL_POS := Vector2(10, 55)
const ZONE_LABEL_ATTACHED_POS := Vector2(10, 8)
## Layout: account sidebar, course menu, then the assignment page.
const SIDEBAR_W := 210.0
const COURSE_X := 230.0
const CONTENT_X := 460.0
const ZONE_HOME := Vector2(740, 370)
const ZONE_SIZE := Vector2(460, 160)
const NAVY := Color("304452")
const BLUE := Color("075b94")
const INK := Color("263b4e")
const MUTED_INK := Color("536b7d")

var _zone_clock := 0.0
var _submit_clock := 0.0
var _placed_file: Control
var _drag := CardDrag.new()
var _dragging_file: Control:
	get: return _drag.card
	set(value): _drag.card = value
var _files: Array[Control] = []
var _timer_label: Label
var _status_label: Label
var _drop_zone: Control
var _art: Control
var _drop_zone_label: Label
var _submit_button: Button
var _rng := RandomNumberGenerator.new()
## Set by the game flow for the last round of the Final Festival.
var final_round := false


func get_round_seconds() -> float:
	return ROUND_SECONDS[clampi(difficulty, 0, 2)]


func _input(event: InputEvent) -> void:
	if not can_interact():
		_drag.cancel()
		return
	if _drag.handle_input(event):
		get_viewport().set_input_as_handled()


func _update_game(delta: float) -> void:
	_timer_label.text = "TIME %.1f" % _seconds_left
	_art.queue_redraw()
	if _seconds_left <= 0.0:
		return
	if difficulty >= 1:
		_zone_clock += delta
		while _zone_clock >= 1.25:
			_zone_clock -= 1.25
			_move_drop_zone()
	if difficulty >= 2:
		_submit_clock += delta
		while _submit_clock >= 1.5:
			_submit_clock -= 1.5
			_move_submit_button()
	if InputActions.is_just_pressed(InputActions.ACTION_CONFIRM):
		_on_submit_pressed()


func _build_ui() -> void:
	_rng.randomize()
	_drag.dropped.connect(_on_file_dropped)
	_art = UI.pixel_canvas(self, _draw_world)
	var header := UI.build_header(self, "CANVAS UPLOAD", "DRAG FILE.ZIP, THEN SUBMIT.", show_internal_timer)
	if final_round:
		instruction_text = "DRAG %s, THEN SUBMIT." % _target_name().to_upper()
	_timer_label = header.timer
	# Every label is at least 21 px (the format's minimum). The sidebars are
	# wide enough for the longest word at that size (18 px per character),
	# and the account sidebar also holds the timer.
	UI.label(self, "ACCOUNT", Vector2(0, 103), 21, UI.TEXT, Vector2(SIDEBAR_W, 30)).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.label(self, "DASHBOARD", Vector2(0, 178), 21, UI.TEXT, Vector2(SIDEBAR_W, 30)).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.label(self, "COURSES", Vector2(0, 253), 21, UI.TEXT, Vector2(SIDEBAR_W, 30)).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.label(self, "CALENDAR", Vector2(0, 328), 21, UI.TEXT, Vector2(SIDEBAR_W, 30)).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.label(self, "INBOX", Vector2(0, 403), 21, UI.TEXT, Vector2(SIDEBAR_W, 30)).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.label(self, "ECS 179", Vector2(COURSE_X, 98), 28, INK, Vector2(210, 40))
	UI.label(self, "HOME", Vector2(COURSE_X, 178), 21, BLUE, Vector2(210, 30))
	UI.label(self, "ASSIGNMENTS", Vector2(COURSE_X, 230), 21, BLUE, Vector2(210, 30))
	UI.label(self, "FILES", Vector2(COURSE_X, 282), 21, BLUE, Vector2(210, 30))
	UI.label(self, "GRADES", Vector2(COURSE_X, 334), 21, BLUE, Vector2(210, 30))
	UI.label(self, "ECS 179  >  ASSIGNMENTS", Vector2(CONTENT_X, 70), 21, BLUE, Vector2(650, 32))
	UI.label(self, "ECS 179 Final Game" if final_round else "Game Design Upload", Vector2(CONTENT_X, 140), 35, INK, Vector2(750, 45))
	UI.label(self, "DUE FRIDAY 11:59 PM" if final_round else "DUE TODAY 11:59 PM", Vector2(CONTENT_X, 215), 21, MUTED_INK, Vector2(380, 32))
	UI.label(self, "SUBMITTING A FILE UPLOAD", Vector2(830, 215), 21, MUTED_INK, Vector2(440, 32))
	UI.label(self, "FILE UPLOAD", Vector2(CONTENT_X, 280), 28, INK, Vector2(300, 40))
	UI.label(self, "CHOOSE A FILE", Vector2(CONTENT_X, 340), 21, MUTED_INK, Vector2(260, 32))
	UI.label(self, "DRAG A FILE HERE", Vector2(ZONE_HOME.x, 330), 21, MUTED_INK, Vector2(350, 32))
	_drop_zone = Control.new()
	_drop_zone.position = ZONE_HOME
	_drop_zone.size = ZONE_SIZE
	_drop_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_drop_zone)
	_drop_zone_label = UI.label(_drop_zone, _drop_prompt(), ZONE_LABEL_POS, 28, BLUE, Vector2(ZONE_SIZE.x - 20.0, 40))
	_drop_zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label = UI.status_label(self)
	_submit_button = Button.new()
	_submit_button.text = "SUBMIT ASSIGNMENT"
	_submit_button.position = Vector2(910, 580)
	_submit_button.size = Vector2(320, 64)
	_submit_button.focus_mode = Control.FOCUS_NONE
	UI.flat_button(_submit_button, 21)
	_submit_button.pressed.connect(_on_submit_pressed)
	add_child(_submit_button)


func _draw_world() -> void:
	if not is_instance_valid(_drop_zone):
		return
	_art.draw_rect(Rect2(0, 0, 1280, 720), Color.WHITE)
	_art.draw_rect(Rect2(0, 0, SIDEBAR_W, 720), NAVY)
	_art.draw_rect(Rect2(SIDEBAR_W, 0, 230, 720), Color("f5f6f8"))
	_art.draw_rect(Rect2(440, 45, 840, 3), Color("e2e5e9"))
	_art.draw_rect(Rect2(450, 110, 800, 2), Color("d9dee4"))
	_art.draw_rect(Rect2(450, 255, 800, 2), Color("d9dee4"))
	_art.draw_rect(Rect2(450, 320, 800, 2), Color("d9dee4"))
	_art.draw_rect(Rect2(450, 560, 800, 2), Color("d9dee4"))
	_art.draw_rect(Rect2(COURSE_X - 15, 220, 6, 48), BLUE)
	for y in [75, 150, 225, 300, 375]:
		_art.draw_rect(Rect2(SIDEBAR_W * 0.5 - 12.5, y, 25, 25), Color("dde8ee"))
	var screen := Rect2(_drop_zone.position, _drop_zone.size * _drop_zone.scale)
	_art.draw_rect(screen, Color("f1f8fc") if _placed_file == null else Color("e8f7ee"))
	for step in int(screen.size.x / 60.0) + 1:
		_art.draw_rect(Rect2(screen.position + Vector2(step * 60, 0), Vector2(35, 5)), BLUE)
		_art.draw_rect(Rect2(screen.position + Vector2(step * 60, screen.size.y - 5), Vector2(35, 5)), BLUE)
	for step in 3:
		_art.draw_rect(Rect2(screen.position + Vector2(0, step * 55), Vector2(5, 30)), BLUE)
		_art.draw_rect(Rect2(screen.position + Vector2(screen.size.x - 5, step * 55), Vector2(5, 30)), BLUE)
	_art.draw_rect(Rect2(_submit_button.position + Vector2(4, 5), _submit_button.size), Color("bbc8d2"))
	_art.draw_rect(Rect2(_submit_button.position, _submit_button.size), BLUE)
	_art.draw_rect(Rect2(_submit_button.position, Vector2(_submit_button.size.x, 4)), Color("4d9bcc"))
	for card: Control in _files:
		if card != _drag.card:
			_draw_file(card)
	if is_instance_valid(_drag.card):
		_draw_file(_drag.card)


func _draw_file(card: Control) -> void:
	var box := Rect2(card.position, card.size * card.scale)
	_art.draw_rect(Rect2(box.position + Vector2(3, 4), box.size), Color("c9d3da"))
	_art.draw_rect(box, Color.WHITE)
	_art.draw_rect(Rect2(box.position, Vector2(8, box.size.y)), BLUE)
	_art.draw_rect(Rect2(box.position + Vector2(12, box.size.y - 4), Vector2(box.size.x - 18, 3)), Color("ced9e1"))

func _reset_game() -> void:
	_drag.cancel()
	_placed_file = null
	_zone_clock = 0.0
	_submit_clock = 0.0
	_timer_label.text = "TIME %.1f" % _seconds_left
	UI.set_status(_status_label, "")
	_drop_zone_label.text = _drop_prompt()
	_drop_zone_label.position = ZONE_LABEL_POS
	_submit_button.text = "SUBMIT ASSIGNMENT"
	_submit_button.disabled = false
	_drop_zone.position = ZONE_HOME
	_submit_button.position = Vector2(910, 580)
	UI.clear_nodes(_files)
	_create_file_card(_target_name(), true, Vector2(CONTENT_X, 380))
	var decoys := FINAL_DECOYS if final_round else DECOY_NAMES
	for index: int in range(difficulty + 1):
		_create_file_card(decoys[index], false, Vector2(CONTENT_X, 444 + index * 64))
	_art.queue_redraw()


func _create_file_card(file_name: String, is_target: bool, card_position: Vector2) -> void:
	var card := Button.new()
	card.text = file_name.to_upper()
	card.position = card_position
	card.size = Vector2(260 if final_round else 220, 52)
	card.custom_minimum_size = card.size
	card.focus_mode = Control.FOCUS_NONE
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UI.flat_button(card, 21)
	card.add_theme_color_override("font_color", INK)
	card.add_theme_color_override("font_hover_color", INK)
	card.add_theme_color_override("font_pressed_color", INK)
	card.set_meta("is_target", is_target)
	card.set_meta("origin", card_position)
	card.gui_input.connect(_on_file_gui_input.bind(card))
	add_child(card)
	_files.append(card)


func _on_file_gui_input(event: InputEvent, card: Control) -> void:
	if not can_interact() or card == _placed_file:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_drag.begin(card, event.position)
		get_viewport().set_input_as_handled()


func _finish_drag() -> void:
	_drag.finish()


func _on_file_dropped(card: Control) -> void:
	if not can_interact():
		card.position = card.get_meta("origin")
		return
	if CardDrag.contains_center(card, _drop_zone):
		if bool(card.get_meta("is_target", false)):
			_placed_file = card
			CardDrag.center_on(card, _drop_zone)
			card.z_index = 5
			# Move the label above the attached card so the two never overlap.
			_drop_zone_label.text = "FILE ATTACHED"
			_drop_zone_label.position = ZONE_LABEL_ATTACHED_POS
		else:
			show_feedback("WRONG FILE!", UI.REJECT)
			card.position = card.get_meta("origin")
	else:
		card.position = card.get_meta("origin")


func _on_submit_pressed() -> void:
	if not can_interact():
		return
	if _placed_file == null:
		show_feedback("UPLOAD %s FIRST!" % _target_name().to_upper(), UI.REJECT)
		return
	_finish_round(true, "SUBMITTED!" if final_round else "UPLOADED!")


func _on_timeout() -> void:
	_finish_round(false, "TIME'S UP!")


func _show_result(_success: bool, _message: String) -> void:
	_drag.cancel()
	_art.queue_redraw()
	_submit_button.disabled = true
	for file_card: Button in _files:
		file_card.disabled = true


func _on_pause_changed(paused: bool) -> void:
	if paused:
		_drag.cancel()
		_art.queue_redraw()


func _move_drop_zone() -> void:
	_drop_zone.position = Vector2(_rng.randf_range(740.0, 790.0), _rng.randf_range(365.0, 410.0))
	if is_instance_valid(_placed_file):
		CardDrag.center_on(_placed_file, _drop_zone)


func _move_submit_button() -> void:
	_submit_button.position = Vector2(_rng.randf_range(880.0, 940.0), _rng.randf_range(580.0, 625.0))


func _target_name() -> String:
	return FINAL_TARGET if final_round else "file.zip"


func _drop_prompt() -> String:
	return "DROP %s" % _target_name().to_upper()
