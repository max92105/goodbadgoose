extends Control

func _ready():
	$VBoxContainer/StartButton.pressed.connect(_on_start_game_pressed)
	$VBoxContainer/TestMapTransitionButton.pressed.connect(_on_start_game_test_map_pressed)
	print("[TitleScreen] Ready")

func _on_start_game_pressed():
	print("[TitleScreen] Start Game clicked")
	GameManager.change_scene("res://scenes/WorldScene.tscn")
	
func _on_start_game_test_map_pressed():
	print("[TitleScreen] Test Map Transition clicked")
	GameManager.change_scene_to_world("res://scenes/maps/Map1.tscn", "Start")
