extends MicrogameBase

const ROUND_SECONDS: Array[float] = [9.0, 8.0, 7.0]
var _timer_label: Label
const UI := preload("res://scripts/ui/microgame_ui.gd")
signal microgame_end
var student_scene = preload("res://scenes/attendence/student.tscn")
var game_started = false
var handouts:int
var success_handout:int
var required_handouts:int


@onready var pos_11 = %row1_pos1
var pos11 = false
@onready var pos_12 = %row1_pos2
var pos12 = false
@onready var pos_13 = %row1_pos3
var pos13 = false
@onready var pos_21 = %row2_pos1
var pos21 = false
@onready var pos_22 = %row2_pos2
var pos22 = false
@onready var pos_23 = %row2_pos3
var pos23 = false
@onready var pos_31 = %row3_pos1
var pos31 = false
@onready var pos_32 = %row3_pos2
var pos32 = false
@onready var pos_33 = %row3_pos3
var pos33 = false
@onready var world = $World
	
func _process(delta: float) -> void:
	super._process(delta)
	
func get_round_seconds() -> float:
	return ROUND_SECONDS[clampi(difficulty, 0, 2)]

func _build_ui() -> void:
	#creates the timer
	var header := UI.build_header(self, "ATTENDANCE", "HAND OUT ATTENDANCE CODES.", show_internal_timer)
	_timer_label = header.timer
	
func _update_game(_delta: float) -> void:
	if game_started == false:
		configure_game()
		game_started = true
	if success_handout == required_handouts:
		microgame_end.emit()
		_finish_round(true, "PASSED OUT ALL CODES")
	
func _on_timeout() -> void:
	#finishes the round successfully because no car has been hit
	microgame_end.emit()
	_finish_round(false, "FAILED TO HAND OUT CODES")
	#microgame_end signal sent to player, npc cars and the camera in order to stop moving when the round ends

func configure_game()->void:
	success_handout = 0
	if difficulty == 0:
		handouts = 4
		required_handouts = 0
		#randomly select a position for a student to appear in each row
		for row in range(3):
			var roll = randi_range(1,3)
			spawn_student(roll, row)
	if difficulty == 1:
		handouts =  2
		required_handouts = 0
		#randomly select a position for a student to appear in each row
		for row in range(3):
			var roll = randi_range(1,3)
			spawn_student(roll, row)
		for row in range(3):
			var roll = randi_range(1,3)
			spawn_student(roll, row)
	if difficulty == 2:
		handouts = 1
		required_handouts = 0
		#randomly select a position for a student to appear in each row
		for row in range(3):
			var roll = randi_range(1,3)
			spawn_student(roll, row)
		for row in range(3):
			var roll = randi_range(1,3)
			spawn_student(roll, row)
		for row in range(3):
			var roll = randi_range(1,3)
			spawn_student(roll, row)
		
func spawn_student(roll: int, row:int) -> void:
	if row == 0:
		if roll == 1 and !pos11:
			var student = student_scene.instantiate()
			world.add_child(student)
			student.global_position = pos_11.global_position
			pos11 = true
			handouts += 1
			required_handouts += 1
			student.code_obtained.connect(_on_code_acquired)
		elif roll == 2 and !pos12:
			var student = student_scene.instantiate()
			world.add_child(student)
			student.global_position = pos_12.global_position
			pos12 = true
			handouts += 1
			required_handouts += 1
			student.code_obtained.connect(_on_code_acquired)
		elif roll == 3 and !pos13:
			var student = student_scene.instantiate()
			world.add_child(student)
			student.global_position = pos_13.global_position
			pos13 = true
			handouts += 1
			required_handouts += 1
			student.code_obtained.connect(_on_code_acquired)
	if row == 1:
		if roll == 1 and !pos21:
			var student = student_scene.instantiate()
			world.add_child(student)
			student.global_position = pos_21.global_position
			pos21 = true
			handouts += 1
			required_handouts += 1
			student.code_obtained.connect(_on_code_acquired)
		elif roll == 2 and !pos22:
			var student = student_scene.instantiate()
			world.add_child(student)
			student.global_position = pos_22.global_position
			pos22 = true
			handouts += 1
			required_handouts += 1
			student.code_obtained.connect(_on_code_acquired)
		elif roll == 3 and !pos23:
			var student = student_scene.instantiate()
			world.add_child(student)
			student.global_position = pos_23.global_position
			pos23 = true
			handouts += 1
			required_handouts += 1
			student.code_obtained.connect(_on_code_acquired)
	if row == 2:
		if roll == 1 and !pos31:
			var student = student_scene.instantiate()
			world.add_child(student)
			student.global_position = pos_31.global_position
			pos31 = true
			handouts += 1
			required_handouts += 1
			student.code_obtained.connect(_on_code_acquired)
		elif roll == 2 and !pos32:
			var student = student_scene.instantiate()
			world.add_child(student)
			student.global_position = pos_32.global_position
			pos32 = true
			handouts += 1
			required_handouts += 1
			student.code_obtained.connect(_on_code_acquired)
		elif roll == 3 and !pos33:
			var student = student_scene.instantiate()
			world.add_child(student)
			student.global_position = pos_33.global_position
			pos33 = true
			handouts += 1
			required_handouts += 1
			student.code_obtained.connect(_on_code_acquired)
			
func _on_code_acquired () -> void:
	success_handout += 1

#func _on_area_2d_body_entered(_body: Node2D) -> void:
	##if body == Player:
		##microgame_end.emit()
		##_finish_round(false, "STAY CLEAR OF TRAFFIC!")
		###microgame_end signal sent to player, npc cars and the camera in order to stop moving when the round ends
