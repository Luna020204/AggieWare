extends CharacterBody2D
var dragging = false
var off_set = Vector2(0,0)
var speed = 150
var direction := Vector2(0,0)
var can_play = false

## Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var microgame = get_parent().get_parent()

	while not microgame.is_playing():
		await get_tree().process_frame
	microgame.microgame_end.connect(_on_end)
	
	can_play = true
	$Timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if dragging and can_play:
		position = get_global_mouse_position() - off_set
	elif can_play:
		velocity = direction * speed
		move_and_slide()


func _on_button_button_down() -> void:
	dragging = true
	off_set = get_global_mouse_position() - global_position


func _on_button_button_up() -> void:
	dragging = false

func _on_end() -> void:
	can_play = false

func _on_timer_timeout() -> void:
	var roll = randi_range(1,8)
	if roll == 1:
		direction = Vector2.LEFT
	elif roll == 2:
		direction = Vector2.RIGHT
	elif roll == 3:
		direction = Vector2.UP
	elif roll == 4:
		direction = Vector2.DOWN
	elif roll == 5:
		direction = Vector2(1,1)
	elif roll == 6:
		direction = Vector2(1,-1)
	elif roll == 7:
		direction = Vector2(-1,-1)
	elif roll == 8:
		direction = Vector2(-1,1)
