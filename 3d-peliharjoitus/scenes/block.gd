extends RigidBody3D

@export var score = 10
@export var fall_height := -1.0

var original_y := 0.0

func _ready() -> void:
	original_y = global_position.y
	add_to_group("tower_blocks")

func has_fallen() -> bool:
	var current_y = global_position.y
	return current_y - original_y <= fall_height
