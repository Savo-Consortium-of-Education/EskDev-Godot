extends Camera3D

var projectile = preload("res://scenes/projectile.tscn")

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("fire"):
		fire()

func fire():
	var p = projectile.instantiate()
	get_tree().current_scene.add_child(p)
	
	# 1. Haetaan hiiren sijainti ruudulla ja lasketaan suunta siitä
	var mouse_pos = get_viewport().get_mouse_position()
	var ray_origin = project_ray_origin(mouse_pos)
	var ray_normal = project_ray_normal(mouse_pos)
	
	# 2. Katsotaan säteen avulla (Raycast), osuuko hiiri johonkin laatikkoon tai lattiaan
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_origin + ray_normal * 100.0)
	var result = space_state.intersect_ray(query)
	
	# 3. Määritetään kohdepiste (osuma tai piste kaukana ilmassa)
	var target_point: Vector3
	if result:
		target_point = result.position
	else:
		target_point = ray_origin + ray_normal * 50.0
	
	# 4. Lasketaan tarkka suunta kamerasta kohdepisteeseen
	var spawn_pos = global_position + ray_normal * 1.0
	var direction = (target_point - spawn_pos).normalized()
	
	p.global_position = spawn_pos
	const force = 25.0
	p.apply_central_impulse(direction * force)
