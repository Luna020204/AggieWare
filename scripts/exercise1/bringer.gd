extends CharacterBody2D


var SPEED = 400.0
const JUMP_VELOCITY = -400.0
var can_move := false
var can_jump := false
var has_jumped := false


func _ready() -> void:
	var microgame = get_parent().get_parent()

	while not microgame.is_playing():
		await get_tree().process_frame

	can_move = true
	if microgame.difficulty == 0:
		SPEED = 400
	elif microgame.difficulty == 1:
		SPEED = 600
	elif microgame.difficulty == 2:
		SPEED = 800
		can_jump = true
		$Timer.start()
	microgame.microgame_end.connect(_on_end)


func _on_end() -> void:
	can_move = false
	

func _physics_process(delta: float) -> void:
	if !can_move:
		velocity.x = 0
		move_and_slide()
		return
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	var direction := -1
	if has_jumped and not is_on_floor():
		SPEED = 600
	elif has_jumped and is_on_floor():
		SPEED = 800
	velocity.x = direction * SPEED

	move_and_slide()


func _on_timer_timeout() -> void:
	if can_jump and can_move and is_on_floor():
		if randf() < 0.5:
			velocity.y = JUMP_VELOCITY
			has_jumped = true
