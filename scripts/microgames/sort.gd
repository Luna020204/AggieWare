extends MicrogameBase

const ROUND_SECONDS: Array[float] = [9.0, 8.0, 7.0]
var _timer_label: Label
const UI := preload("res://scripts/ui/microgame_ui.gd")
signal microgame_end

var draggable_1_scene = preload("res://scenes/sort/draggable.tscn")
var draggable_2_scene = preload("res://scenes/sort/draggable2.tscn")
var draggable_1_count:int
var draggable_1_in_area:int
var draggable_2_count:int
var draggable_2_in_area:int
var continuous_spawn_count:int
@onready var world = $World
@onready var spawn_1 = $World/Spawns/Spawn1
@onready var spawn_2 = $World/Spawns/Spawn2
@onready var spawn_3 = $World/Spawns/Spawn3
@onready var spawn_4 = $World/Spawns/Spawn4
@onready var spawn_left = $World/Spawns/Example1
@onready var spawn_right = $World/Spawns/Example2
@onready var timer = $World/Timer

func _ready() ->void:
	super._ready()
	configure_microgame()

func configure_microgame() -> void:
	draggable_1_count = 0
	draggable_2_count = 0
	draggable_1_in_area = 0
	draggable_2_in_area = 0
	
	spawn_draggable_1(4)
	spawn_draggable_2(4)
	#all difficulties begin with 4
	for i in range(2):
		spawn_draggable_1(i)
	for i in range (2,4):
		spawn_draggable_2(i)
		
	if difficulty == 1:
		timer.start()
		continuous_spawn_count = 1
	elif difficulty == 2:
		continuous_spawn_count = 2
		timer.start()

func _update_game(_delta:float) ->void:
	if draggable_1_in_area == draggable_1_count and draggable_2_in_area == draggable_2_count:
		microgame_end.emit()
		_finish_round(true, "ALL SORTED CORRECTLY!")
	
	
func spawn_draggable_1(pos:int)->void:
		var draggable_1 = draggable_1_scene.instantiate()
		draggable_1.add_to_group("draggable_1")
		world.add_child(draggable_1)
		draggable_1_count += 1
		
		if pos == 0:
			draggable_1.global_position = spawn_1.global_position
		elif pos == 1:
			draggable_1.global_position = spawn_2.global_position
		elif pos == 2:
			draggable_1.global_position = spawn_3.global_position
		elif pos == 3:
			draggable_1.global_position = spawn_4.global_position
		elif pos == 4:
			draggable_1.global_position = spawn_left.global_position

func spawn_draggable_2(pos:int)->void:
		var draggable_2 = draggable_2_scene.instantiate()
		draggable_2.add_to_group("draggable_2")
		world.add_child(draggable_2)
		draggable_2_count += 1
		
		if pos == 0:
			draggable_2.global_position = spawn_1.global_position
		elif pos == 1:
			draggable_2.global_position = spawn_2.global_position
		elif pos == 2:
			draggable_2.global_position = spawn_3.global_position
		elif pos == 3:
			draggable_2.global_position = spawn_4.global_position
		elif pos == 4:
			draggable_2.global_position = spawn_right.global_position
	
func get_round_seconds() -> float:
	return ROUND_SECONDS[clampi(difficulty, 0, 2)]

func _build_ui() -> void:
	#creates the timer
	var header := UI.build_header(self, "MASCOT WAR", "SORT THE MASCOTS.", show_internal_timer)
	_timer_label = header.timer
	if _timer_label:
		_timer_label.position.x = 5
	
func _on_timeout() -> void:
	#finishes the round successfully because no car has been hit
	microgame_end.emit()
	_finish_round(false, "FAILED TO SORT")
	#microgame_end signal sent to player, npc cars and the camera in order to stop moving when the round ends


func _on_drag_2_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("draggable_2"):
		draggable_2_in_area += 1


func _on_drag_2_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("draggable_2"):
		draggable_2_in_area -= 1


func _on_drag_1_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("draggable_1"):
		draggable_1_in_area += 1


func _on_drag_1_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("draggable_1"):
		draggable_1_in_area -= 1


func _on_timer_timeout() -> void:
	#if reinformcents not allowed to spawn again return
	if continuous_spawn_count == 0:
		return
	#how many reinforcments will spawn
	var roll:int
	if difficulty == 1:
		#1 or 2 or no reinforcements spawn
		roll = randi_range(0,2)
	elif difficulty == 2:
		#1 or 2 or 3reinforcements spawn
		roll = randi_range(1,2)
		var roll_2 = randi_range (1,2)
		if roll_2 > roll:
			roll = roll_2
	
	#spawn those from roll
	for i in range(roll):
		if randf() < 0.5:
			spawn_draggable_1(randi_range(0,3))
		else:
			spawn_draggable_2(randi_range(0,3))
			
	continuous_spawn_count -= 1
