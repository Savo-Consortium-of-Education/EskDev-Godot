extends Control

const GAME_SCENE := "res://scenes/game.tscn"

@onready var prompt: Label = $Prompt
@onready var decor: Node2D = $Decor

var starting := false
var hero_base_y := 0.0

func _ready() -> void:
	decor.scale = Vector2(4, 4)
	var hero: CharacterBody2D = $Decor/Player
	hero.set_physics_process(false)
	hero.get_node("AnimatedSprite2D").play("idle")
	_silence($Decor/Slime)
	_silence($Decor/PurpleSlime)
	for coin in $Decor/Coins.get_children():
		coin.monitoring = false
	_layout()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready():
		_layout()

func _layout() -> void:
	var view := get_viewport_rect().size
	var ground := view.y - 118.0
	$Decor/Player.position = Vector2(view.x * 0.50 / 4.0, ground / 4.0)
	hero_base_y = $Decor/Player.position.y
	$Decor/Slime.position = Vector2(view.x * 0.20 / 4.0, ground / 4.0)
	$Decor/PurpleSlime.position = Vector2(view.x * 0.80 / 4.0, ground / 4.0)
	$Decor/Coins/Coin.position = Vector2(view.x * 0.36 / 4.0, view.y * 0.40 / 4.0)
	$Decor/Coins/Coin2.position = Vector2(view.x * 0.64 / 4.0, view.y * 0.34 / 4.0)

func _process(_delta: float) -> void:
	if starting:
		return
	var t := Time.get_ticks_msec() / 1000.0
	$Decor/Player.position.y = hero_base_y + sin(t * 2.2) * 1.4
	prompt.modulate.a = 0.4 + 0.6 * (0.5 + 0.5 * sin(t * 4.2))

func _input(event: InputEvent) -> void:
	var click := false
	if event is InputEventMouseButton:
		click = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if event.is_action_pressed("jump") or event.is_action_pressed("ui_accept") or click:
		_start()

func _start() -> void:
	if starting:
		return
	starting = true
	prompt.text = "Aloitetaan..."
	prompt.modulate.a = 1.0
	$StartSound.play()
	await get_tree().create_timer(0.45).timeout
	get_tree().change_scene_to_file(GAME_SCENE)

func _silence(node: Node) -> void:
	node.set_process(false)
	node.set_physics_process(false)
	var zone := node.find_child("Killzone", true, false)
	if zone is Area2D:
		zone.monitoring = false
