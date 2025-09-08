extends Control

@export var target_map_Path: String

func _ready():
	$PanelContainer/VBoxContainer/Sandbox.pressed.connect(_sandbox_pressed)
	
func _sandbox_pressed():
	Globals.GameManager.clear_gui_scene(true)
	Globals.GameManager.change_main_scene(SceneRegistry.MAP1)
