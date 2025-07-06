extends Control

@export var target_map_Path: String

func _ready():
	$VBoxContainer/StartButton.pressed.connect(_on_start_game_pressed)
	$VBoxContainer/TestMapTransitionButton.pressed.connect(_on_start_game_test_map_pressed)

func _on_start_game_pressed():
	GameManager.change_scene("res://scenes/WorldScene.tscn")
	
func _on_start_game_test_map_pressed():
	GameManager.load_map(target_map_Path, "Start")
