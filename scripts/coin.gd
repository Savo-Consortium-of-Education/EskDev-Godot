extends Area2D

@onready var game_manager = %GameManager
@onready var pickup_sound: AudioStreamPlayer2D = $PickupSound

func _on_body_entered(_body: Node2D) -> void:
	game_manager.add_point()
	# Stop a second pickup while the sound is still playing.
	monitoring = false
	$AnimatedSprite2D.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	pickup_sound.play()
	await pickup_sound.finished
	queue_free()
