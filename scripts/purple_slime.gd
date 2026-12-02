extends CharacterBody2D

const SPEED := 36.0
const JUMP_VELOCITY := -175.0
const HOP_WAIT := 0.9

var direction := 1
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var hop_timer := 0.45
var turn_lock := 0.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var wall_right: RayCast2D = $WallRight
@onready var wall_left: RayCast2D = $WallLeft
@onready var floor_right: RayCast2D = $FloorRight
@onready var floor_left: RayCast2D = $FloorLeft

func _physics_process(delta: float) -> void:
	for ray in [wall_right, wall_left, floor_right, floor_left]:
		ray.force_raycast_update()

	if not is_on_floor():
		velocity.y += gravity * delta
		velocity.x = 0.0
		animated_sprite.scale = Vector2(0.92, 1.12)
	else:
		_turn_if_needed(delta)
		hop_timer -= delta
		if hop_timer < 0.2:
			animated_sprite.scale = Vector2(1.16, 0.84)
			velocity.x = 0.0
		else:
			animated_sprite.scale = Vector2.ONE
			velocity.x = direction * SPEED
		if hop_timer <= 0.0 and _ground_ahead():
			velocity.y = JUMP_VELOCITY
			velocity.x = 0.0
			hop_timer = HOP_WAIT

	animated_sprite.flip_h = direction < 0
	move_and_slide()

func _ground_ahead() -> bool:
	return floor_right.is_colliding() if direction > 0 else floor_left.is_colliding()

func _turn_if_needed(delta: float) -> void:
	turn_lock -= delta
	if turn_lock > 0.0:
		return
	var blocked := wall_right.is_colliding() if direction > 0 else wall_left.is_colliding()
	if blocked or not _ground_ahead():
		direction *= -1
		turn_lock = 0.35
