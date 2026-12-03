extends Camera3D

var projectile = preload("res://scenes/projectile.tscn")

@export var orbit_center := Vector3(0.0, 2.0, 0.0)
@export var rotation_speed := 0.006
@export var min_pitch_deg := -25.0
@export var max_pitch_deg := 75.0
@export var min_radius := 5.0
@export var max_radius := 30.0
@export var min_zoom := 5.0
@export var max_zoom := 30.0
@export var zoom_speed := 1.5

var yaw := 0.0
var pitch := 0.35
var radius := 14.0
var current_projectiles := 3
@onready var projectile_label: Label = %ProjecttileLabel

func _ready() -> void:
	var min_dist := maxf(min_radius, min_zoom)
	var max_dist := minf(max_radius, max_zoom)
	if min_dist > max_dist:
		min_dist = min_zoom
		max_dist = max_zoom

	var offset: Vector3 = global_position - orbit_center
	if offset.length() > 0.01:
		radius = clamp(offset.length(), min_dist, max_dist)
		yaw = atan2(offset.x, offset.z)
		var horizontal_dist := maxf(Vector2(offset.x, offset.z).length(), 0.001)
		pitch = clamp(atan2(offset.y, horizontal_dist), deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
	else:
		radius = clamp(radius, min_dist, max_dist)
	_update_orbit_transform()
	projectile_label.text = "Projectile: " + str(current_projectiles)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("fire"):
		fire()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_action_pressed("camera_rotate"):
		yaw -= event.relative.x * rotation_speed
		pitch = clamp(
			pitch + event.relative.y * rotation_speed,
			deg_to_rad(min_pitch_deg),
			deg_to_rad(max_pitch_deg)
		)
		_update_orbit_transform()

	var min_dist := maxf(min_radius, min_zoom)
	var max_dist := minf(max_radius, max_zoom)
	if min_dist > max_dist:
		min_dist = min_zoom
		max_dist = max_zoom

	if event.is_action_pressed("camera_zoom_in"):
		radius = clamp(radius - zoom_speed, min_dist, max_dist)
		_update_orbit_transform()
	elif event.is_action_pressed("camera_zoom_out"):
		radius = clamp(radius + zoom_speed, min_dist, max_dist)
		_update_orbit_transform()

func _update_orbit_transform() -> void:
	var horiz_radius: float = radius * cos(pitch)
	var cam_x: float = orbit_center.x + sin(yaw) * horiz_radius
	var cam_y: float = orbit_center.y + sin(pitch) * radius
	var cam_z: float = orbit_center.z + cos(yaw) * horiz_radius

	global_position = Vector3(cam_x, cam_y, cam_z)
	look_at(orbit_center, Vector3.UP)

func fire():
	if current_projectiles <= 0:
		return
	
	# poistetaan ammuksista 1
	current_projectiles -= 1
	projectile_label.text = "Projectile: " + str(current_projectiles)
	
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
