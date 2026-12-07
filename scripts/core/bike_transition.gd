extends Control

## Short transition card between microgames.
##
## Shows the next game, lives and score in the centered intro style, while a
## small pixel-art bike rides across the bottom of the screen. The card has no
## input; it emits transition_finished when the ride ends.

signal transition_finished(next_scene_path: String)

const UI := preload("res://scripts/ui/microgame_ui.gd")
const MAX_STEP := 1.0 / 120.0
## Pixel-art canvas size (drawn at 5x).
const ART_SIZE := Vector2(256.0, 144.0)
const ROAD_Y := 118.0
const RIDER_START_X := -24.0
const RIDER_END_X := 256.0

@export var next_prompt: String = "CANVAS"
@export var header_text: String = "NEXT UP"
@export var status_hint: String = ""
@export_range(0.5, 10.0, 0.5) var transition_duration: float = 1.5
@export var auto_advance: bool = true
@export_file("*.tscn") var next_scene_path: String = ""
@export_range(0, 9, 1) var lives: int = 3
@export var score: int = 0
@export var managed_by_flow := false

var _elapsed := 0.0
var _finished := false
var _rider_x := RIDER_START_X
var _art: Control
var _header_label: Label
var _title_label: Label
var _stats_label: Label
var _hint_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	UI.apply_theme(self)
	_build_ui()
	if not managed_by_flow:
		var pause_scene: PackedScene = load("res://scenes/ui/settings_pause_menu.tscn")
		add_child(pause_scene.instantiate())
	_reset_transition()


func _process(delta: float) -> void:
	if _finished or not is_inside_tree() or get_tree().paused:
		return
	var remaining := maxf(delta, 0.0)
	while remaining > 0.0 and not _finished:
		var step := minf(remaining, MAX_STEP)
		remaining -= step
		_elapsed += step
		_update_rider()
		if auto_advance and _elapsed >= transition_duration:
			_finish_transition()


func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = UI.BG
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	_art = UI.pixel_canvas(self, _draw_art)

	_header_label = UI.label(self, "", Vector2(0.0, 170.0), 28, UI.MUTED, Vector2(1280.0, 40.0))
	_title_label = UI.label(self, "", Vector2(0.0, 240.0), 70, UI.GOLD, Vector2(1280.0, 90.0))
	_stats_label = UI.label(self, "", Vector2(0.0, 360.0), 28, UI.TEXT, Vector2(1280.0, 40.0))
	_hint_label = UI.label(self, "", Vector2(0.0, 420.0), 21, UI.ACCENT, Vector2(1280.0, 35.0))
	for label: Label in [_header_label, _title_label, _stats_label, _hint_label]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _reset_transition() -> void:
	_elapsed = 0.0
	_finished = false
	_header_label.text = header_text.to_upper()
	_title_label.text = next_prompt.to_upper()
	# Long titles drop to the next multiple of 7 so they stay on one line.
	var title_size := 70 if _title_label.text.length() <= 16 else 56
	_title_label.add_theme_font_size_override("font_size", title_size)
	UI.shadow(_title_label, title_size)
	_stats_label.text = "LIVES %d     SCORE %d" % [lives, score]
	_hint_label.text = status_hint.to_upper()
	_hint_label.visible = not status_hint.is_empty()
	_update_rider()


func _update_rider() -> void:
	var fraction := clampf(_elapsed / maxf(transition_duration, 0.001), 0.0, 1.0)
	_rider_x = lerpf(RIDER_START_X, RIDER_END_X, fraction)
	if _art != null:
		_art.queue_redraw()


## Draws in 256x144 pixel space; the canvas is shown at 5x with nearest filtering.
func _draw_art() -> void:
	var art := _art
	# The canvas works in 1280x720 units; scale so 1 unit here is one 5x pixel.
	art.draw_set_transform(Vector2.ZERO, 0.0, Vector2(UI.PIXEL_SCALE, UI.PIXEL_SCALE))
	# Bike path along the bottom with dashed lane paint.
	art.draw_rect(Rect2(0.0, ROAD_Y + 6.0, ART_SIZE.x, 20.0), Color("#3b4a5c"))
	art.draw_rect(Rect2(0.0, ROAD_Y + 6.0, ART_SIZE.x, 1.0), Color("#8ba6ba"))
	for dash: int in 16:
		art.draw_rect(Rect2(float(dash * 16) + 4.0, ROAD_Y + 15.0, 8.0, 1.0), Color("#ffbf00"))
	_draw_bike(art, Vector2(floorf(_rider_x), ROAD_Y))


## A student on a bike, about 22 px wide, wheels resting on the path.
func _draw_bike(art: Control, o: Vector2) -> void:
	var frame := Color("#ffbf00")
	var tire := Color("#14121a")
	var skin := Color("#f1c27d")
	var shirt := Color("#73b7ff")
	var pack := Color("#c95b58")
	# Wheels.
	for wheel_x: float in [0.0, 14.0]:
		art.draw_rect(Rect2(o + Vector2(wheel_x + 1, 0), Vector2(5, 1)), tire)
		art.draw_rect(Rect2(o + Vector2(wheel_x, 1), Vector2(1, 5)), tire)
		art.draw_rect(Rect2(o + Vector2(wheel_x + 6, 1), Vector2(1, 5)), tire)
		art.draw_rect(Rect2(o + Vector2(wheel_x + 1, 6), Vector2(5, 1)), tire)
		art.draw_rect(Rect2(o + Vector2(wheel_x + 3, 3), Vector2(1, 1)), Color("#c9d8dd"))
	# Frame.
	art.draw_rect(Rect2(o + Vector2(3, 3), Vector2(8, 1)), frame)
	art.draw_rect(Rect2(o + Vector2(10, 0), Vector2(1, 4)), frame)
	art.draw_rect(Rect2(o + Vector2(10, -1), Vector2(8, 1)), frame)
	art.draw_rect(Rect2(o + Vector2(17, -1), Vector2(1, 5)), frame)
	art.draw_rect(Rect2(o + Vector2(16, -4), Vector2(1, 3)), frame)
	art.draw_rect(Rect2(o + Vector2(15, -4), Vector2(3, 1)), Color("#c9d8dd"))
	art.draw_rect(Rect2(o + Vector2(8, -2), Vector2(4, 1)), tire)
	# Rider.
	art.draw_rect(Rect2(o + Vector2(9, -5), Vector2(2, 4)), Color("#3b4a5c"))
	art.draw_rect(Rect2(o + Vector2(10, -11), Vector2(5, 6)), shirt)
	art.draw_rect(Rect2(o + Vector2(14, -9), Vector2(2, 1)), shirt)
	art.draw_rect(Rect2(o + Vector2(7, -11), Vector2(3, 5)), pack)
	art.draw_rect(Rect2(o + Vector2(11, -15), Vector2(4, 4)), skin)
	art.draw_rect(Rect2(o + Vector2(11, -16), Vector2(5, 2)), frame)


func _finish_transition() -> void:
	if _finished:
		return
	_finished = true
	_elapsed = maxf(_elapsed, transition_duration)
	_update_rider()
	transition_finished.emit(next_scene_path)
	if not managed_by_flow and is_inside_tree() and next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		get_tree().change_scene_to_file.call_deferred(next_scene_path)
