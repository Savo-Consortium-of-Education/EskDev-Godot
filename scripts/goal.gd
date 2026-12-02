extends Area2D

var taken := false

func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	$FlagPivot.position.y = -54.0 + sin(t * 4.0) * 2.0
	$FlagPivot.scale = Vector2(1.0 + sin(t * 6.0) * 0.08, 1.0)

func _on_body_entered(body: Node2D) -> void:
	if taken or not body.is_in_group("player"):
		return
	taken = true
	set_deferred("monitoring", false)
	%GameManager.win()
