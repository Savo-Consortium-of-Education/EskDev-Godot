extends Area2D

@onready var timer = $Timer

func _on_body_entered(body):
	var manager = get_tree().get_first_node_in_group("game_manager")
	if manager != null and manager.won:
		return
	print("You Died!")
	Engine.time_scale = 0.5
	body.get_node("CollisionShape2D").queue_free()
	timer.start()


func _on_timer_timeout():
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()
