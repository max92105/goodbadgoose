extends Control

class_name CommandMenu

signal command_selected(command: String)

func _ready():
	$PanelContainer/VBoxContainer/Attack.pressed.connect(func(): emit_signal("command_selected", "Attack"))
	$PanelContainer/VBoxContainer/Skill.pressed.connect(func(): emit_signal("command_selected", "Skill"))
	$PanelContainer/VBoxContainer/Defend.pressed.connect(func(): emit_signal("command_selected", "Defend"))
	$PanelContainer/VBoxContainer/Run.pressed.connect(func(): emit_signal("command_selected", "Run"))
