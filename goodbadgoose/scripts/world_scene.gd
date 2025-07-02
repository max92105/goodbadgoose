extends Node2D

func _ready():
	$CanvasLayer/ButtonContainer/BattleButton.pressed.connect(_on_battle_pressed)
	$CanvasLayer/ButtonContainer/MenuButton.pressed.connect(_on_menu_pressed)
	print("[WorldScene] Loaded")

func _on_battle_pressed():
	print("[WorldScene] Entering battle...")
	GameManager.change_scene("res://scenes/BattleScene.tscn")

func _on_menu_pressed():
	print("[WorldScene] Opening game menu...")
	GameManager.change_scene("res://scenes/GameMenu.tscn")
