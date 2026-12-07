extends Control

## Pixel-art fireworks for the end-of-week screen.
##
## Rockets rise from the bottom edge and burst into sparks. Everything is drawn
## on the shared 256x144 pixel canvas (shown at 5x), and each burst plays a
## short generated "pop" unless sound effects are turned off.

const UI := preload("res://scripts/ui/microgame_ui.gd")
const PIXEL := 5.0
const GRAVITY := 46.0
const LAUNCH_EVERY := 0.42
const SPARKS := 30
const COLORS: Array[Color] = [
	Color("#ffbf00"), Color("#ffd166"), Color("#73b7ff"), Color("#f5f7ff"),
	Color("#ff8fab"), Color("#73e6a8"),
]

var _canvas: Control
var _rng := RandomNumberGenerator.new()
var _rockets: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _launch_clock := 0.0
var _bursts := 0
var _pop_player: AudioStreamPlayer
var _pop_stream: AudioStreamWAV


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_rng.randomize()
	_canvas = UI.pixel_canvas(self, _draw_fireworks)
	_pop_stream = _make_pop()
	_pop_player = AudioStreamPlayer.new()
	_pop_player.bus = "Master"
	_pop_player.max_polyphony = 6
	_pop_player.stream = _pop_stream
	add_child(_pop_player)
	# Open with three bursts at once so the screen celebrates right away.
	for center: Vector2 in [Vector2(36, 40), Vector2(220, 34), Vector2(128, 16)]:
		_burst(center, COLORS[_rng.randi_range(0, COLORS.size() - 1)])
	for i: int in 2:
		_launch(0.2 + i * 0.15)


func _exit_tree() -> void:
	if is_instance_valid(_pop_player):
		_pop_player.stop()
		_pop_player.stream = null


func burst_count() -> int:
	return _bursts


func _process(delta: float) -> void:
	_launch_clock += delta
	while _launch_clock >= LAUNCH_EVERY:
		_launch_clock -= LAUNCH_EVERY
		_launch(0.0)
	for rocket: Dictionary in _rockets.duplicate():
		if rocket["delay"] > 0.0:
			rocket["delay"] -= delta
			continue
		rocket["pos"] += rocket["vel"] * delta
		if rocket["pos"].y <= rocket["peak"]:
			_rockets.erase(rocket)
			_burst(rocket["pos"], rocket["color"])
	for spark: Dictionary in _sparks.duplicate():
		spark["life"] -= delta
		if spark["life"] <= 0.0:
			_sparks.erase(spark)
			continue
		spark["vel"].y += GRAVITY * delta
		spark["vel"] *= 0.985
		spark["pos"] += spark["vel"] * delta
	_canvas.queue_redraw()


func _launch(delay: float) -> void:
	# Keep bursts left and right of the centered result panel, plus the top band.
	var x := _rng.randf_range(14.0, 66.0) if _rng.randf() < 0.5 else _rng.randf_range(190.0, 242.0)
	var peak := _rng.randf_range(18.0, 70.0)
	if _rng.randf() < 0.3:
		x = _rng.randf_range(70.0, 186.0)
		peak = _rng.randf_range(10.0, 24.0)
	_rockets.append({
		"pos": Vector2(x, 146.0),
		"vel": Vector2(_rng.randf_range(-6.0, 6.0), -_rng.randf_range(170.0, 210.0)),
		"peak": peak,
		"delay": delay,
		"color": COLORS[_rng.randi_range(0, COLORS.size() - 1)],
	})


func _burst(center: Vector2, color: Color) -> void:
	_bursts += 1
	var second := COLORS[_rng.randi_range(0, COLORS.size() - 1)]
	for i: int in SPARKS:
		var angle := TAU * float(i) / SPARKS + _rng.randf_range(-0.12, 0.12)
		var speed := _rng.randf_range(30.0, 56.0)
		_sparks.append({
			"pos": center,
			"vel": Vector2.from_angle(angle) * speed,
			"life": _rng.randf_range(0.8, 1.2),
			"color": color if i % 3 else second,
		})
	if bool(GameState.get_setting(&"sfx_enabled", true)) and is_instance_valid(_pop_player):
		_pop_player.pitch_scale = _rng.randf_range(0.8, 1.25)
		_pop_player.play()


## Draws in 256x144 pixel space; one unit is one 5x pixel.
func _draw_fireworks() -> void:
	_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2(PIXEL, PIXEL))
	for rocket: Dictionary in _rockets:
		if rocket["delay"] > 0.0:
			continue
		var p: Vector2 = rocket["pos"].floor()
		_canvas.draw_rect(Rect2(p, Vector2.ONE), Color("#f5f7ff"))
		_canvas.draw_rect(Rect2(p + Vector2(0, 1), Vector2(1, 2)), Color(rocket["color"], 0.7))
	for spark: Dictionary in _sparks:
		var life: float = spark["life"]
		var color: Color = spark["color"]
		# Flicker near the end so the sparks crackle out.
		if life < 0.35 and int(life * 30.0) % 2 == 0:
			continue
		var p: Vector2 = spark["pos"].floor()
		_canvas.draw_rect(Rect2(p, Vector2.ONE), color)
		var trail: Vector2 = (spark["pos"] - spark["vel"] * 0.05).floor()
		if trail != p:
			_canvas.draw_rect(Rect2(trail, Vector2.ONE), Color(color, 0.45))


## A short noise burst with a fast decay: the "pop" of a firework.
func _make_pop() -> AudioStreamWAV:
	var rate := 22050
	var length := int(rate * 0.32)
	var data := PackedByteArray()
	data.resize(length * 2)
	var noise := RandomNumberGenerator.new()
	noise.seed = 179
	var low := 0.0
	for i: int in length:
		var t := float(i) / rate
		var envelope := exp(-t * 16.0)
		low = lerpf(low, noise.randf_range(-1.0, 1.0), 0.35)
		var sample := clampf(low * envelope * 0.8, -1.0, 1.0)
		data.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = data
	return stream
