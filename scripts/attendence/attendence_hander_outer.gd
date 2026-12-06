extends CharacterBody2D

var attendence_code = preload("res://scenes/attendence/projectile_code.tscn")
var can_move := false

func _ready() -> void:
	await get_parent().get_parent().ready
	var microgame = get_parent().get_parent()

	while not microgame.is_playing():
		await get_tree().process_frame
	can_move = true
	microgame.microgame_end.connect(_on_end)
	
func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("game_mash") and can_move:
		hand_out()
	
	if Input.is_action_just_pressed("game_up") and can_move:
		if global_position.y > 100:
			global_position.y -= 250
	elif Input.is_action_just_pressed("game_down") and can_move:
		if global_position.y < 600:
			global_position.y += 250
# up gp.y = 100
# mid global_position.y = 350
# low gp.y = 600
#move by 250 units 
func _on_end() -> void:
	can_move = false

func hand_out() -> void:
	var microgame = get_parent().get_parent()
	if microgame.handouts == 0:
		return
	else:
		microgame.handouts -= 1
		var code = attendence_code.instantiate()
		get_parent().add_child(code)
		code.global_position.x = global_position.x + 100
		code.global_position.y = global_position.y
