extends Sprite2D
var obtained_code: bool
signal code_obtained
var code = preload("res://assets/art/microgames/attendence/code.png")
@onready var code_spawn = $CodeLocation

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	obtained_code = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _on_area_2d_body_entered(body: Node2D) -> void:
	if !obtained_code:
		obtained_code = true
		code_obtained.emit()
		var code_sprite = Sprite2D.new()
		code_sprite.texture = code
		code_spawn.add_child(code_sprite)
		body.queue_free()
