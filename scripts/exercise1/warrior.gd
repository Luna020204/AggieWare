extends CharacterBody2D

var is_boss_in_range: bool
var can_move := false

func _ready() -> void:
	await get_parent().get_parent().ready
	var microgame = get_parent().get_parent()

	while not microgame.is_playing():
		await get_tree().process_frame
	is_boss_in_range = false
	can_move = true
	microgame.microgame_end.connect(_on_end)
	


func _physics_process(_delta: float) -> void:
	if can_move == false:
		return
	var microgame = get_parent().get_parent()
	if Input.is_action_just_pressed("game_mash") and not is_boss_in_range and can_move:
		microgame.WarriorSprite.play("Attack")
		microgame.success = false
		microgame._finish_round(false, "STRUCK TOO SOON!")
		microgame.microgame_end.emit()
	elif Input.is_action_just_pressed("game_mash") and is_boss_in_range and can_move:
		microgame.success = true
		microgame.WarriorSprite.play("Attack")
		microgame.BringerSprite.play("Death")
		microgame._finish_round(true, "BOSS HAS BEEN DEFEATED!")
		microgame.microgame_end.emit()

func _on_win_con_body_entered(_body: Node2D) -> void:
	is_boss_in_range = true
	
func _on_end() -> void:
	can_move = false
