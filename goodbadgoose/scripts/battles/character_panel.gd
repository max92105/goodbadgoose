extends Control
class_name CharacterPanel

@export var portrait_texture: Texture2D
@export var character_name: String = "???"
@export var current_hp: int = 1
@export var max_hp: int = 1
@export var current_resource: int = 1
@export var max_resource: int = 1

@onready var portrait = $MarginContainer/HBoxContainer/Portrait
@onready var name_label = $MarginContainer/HBoxContainer/VBoxContainer/NameLabel
@onready var hp_bar = $MarginContainer/HBoxContainer/VBoxContainer/HpBox/HpBar
@onready var hp_label = $MarginContainer/HBoxContainer/VBoxContainer/HpBox/HpLabel
@onready var resource_bar = $MarginContainer/HBoxContainer/VBoxContainer/ResourceBox/ResourceBar
@onready var resource_label = $MarginContainer/HBoxContainer/VBoxContainer/ResourceBox/ResourceLabel

func _ready():
	print("[CharacterPanel] ready")

func update_panel():
	name_label.text = character_name

	hp_bar.max_value = max_hp
	hp_bar.value = current_hp
	hp_label.text = "HP: %d / %d" % [current_hp, max_hp]

	resource_bar.max_value = max_resource
	resource_bar.value = current_resource
	resource_label.text = "Re: %d / %d" % [current_resource, max_resource]

	portrait.texture = portrait_texture
