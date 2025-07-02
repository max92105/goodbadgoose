extends Control

func _ready():
	print("[GameMenu] Opened")
	$VBoxContainer/ReturnToWorldButton.pressed.connect(_on_return_pressed)

func _on_return_pressed():
	print("[GameMenu] Returning to world...")
	GameManager.change_scene("res://scenes/WorldScene.tscn")
