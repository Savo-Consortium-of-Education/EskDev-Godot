extends Node

var score := 0
var total_coins := 0
var won := false

@onready var score_label: Label = $HUD/ScoreLabel
@onready var victory_layer: CanvasLayer = $VictoryLayer
@onready var victory_panel: PanelContainer = $VictoryLayer/Center/VictoryPanel
@onready var coins_label: Label = $VictoryLayer/Center/VictoryPanel/Margin/VBox/Coins
@onready var win_sound: AudioStreamPlayer = $WinSound

func _ready() -> void:
	add_to_group("game_manager")
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = false
	Engine.time_scale = 1.0
	total_coins = get_parent().get_node("Coins").get_child_count()
	_refresh_score()
	victory_layer.hide()

func add_point() -> void:
	score += 1
	_refresh_score()

func win() -> void:
	if won:
		return
	won = true
	var player := get_parent().get_node("Player")
	player.lock_controls()
	if score >= total_coins and total_coins > 0:
		coins_label.text = "Keräsit kaikki %d kolikkoa!" % total_coins
	elif score == 1:
		coins_label.text = "Keräsit 1 kolikon."
	else:
		coins_label.text = "Keräsit %d / %d kolikkoa." % [score, total_coins]
	victory_layer.show()
	win_sound.play()
	await get_tree().process_frame
	victory_panel.pivot_offset = victory_panel.size * 0.5
	victory_panel.scale = Vector2(0.72, 0.72)
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(victory_panel, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var music := get_node_or_null("/root/Music")
	if music:
		music.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true

func _input(event: InputEvent) -> void:
	if not won or not event.is_pressed() or event.is_echo():
		return
	if event.is_action("jump") or event.is_action("ui_accept") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		_restart()
	elif event.is_action("ui_cancel"):
		_to_menu()

func _refresh_score() -> void:
	score_label.text = "Kolikot: %d / %d" % [score, total_coins]

func _restart() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func _to_menu() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
