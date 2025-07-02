extends Node2D

func _ready():
	print("[BattleScene] Entered")
	$CanvasLayer/ButtonContainer/ReturnToWorldButton.pressed.connect(_on_return_pressed)

func _on_return_pressed():
	print("[BattleScene] Returning to world...")
	GameManager.change_scene("res://scenes/WorldScene.tscn")
