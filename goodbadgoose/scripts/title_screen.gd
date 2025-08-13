extends Control

@export var target_map_path: String

func _ready():
	$MenuOptions/TestMapTransitionButton.pressed.connect(_on_start_game_test_map_pressed)
	$MenuOptions/Sandbox.pressed.connect(_on_sandbox_pressed)
	
func _on_start_game_test_map_pressed():
	GameManager.load_map(target_map_path, "Start")

func _on_sandbox_pressed():
	GameManager.load_map("res://scenes/sandbox.tscn", "Start")
