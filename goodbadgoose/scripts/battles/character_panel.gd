extends Control
class_name CharacterPanel

@export var character_name: String = "???"
@export var current_hp: int = 1
@export var max_hp: int = 1
@export var current_resource: int = 1
@export var max_resource: int = 1

@onready var name_label = $MainPanel/Margin/VBox/NameLabel
@onready var hp_bar = $MainPanel/Margin/VBox/HpMargin/HpVBox/HpBar
@onready var hp_label = $MainPanel/Margin/VBox/HpMargin/HpVBox/HpHBox/HpValue
@onready var resource_bar = $MainPanel/Margin/VBox/ResourceMargin/ResourceVBox/ResourceBar
@onready var resource_label = $MainPanel/Margin/VBox/ResourceMargin/ResourceVBox/ResourceHBox/ResourceValue

func _ready():
	print("[CharacterPanel] ready")

func update_panel():
	name_label.text = character_name

	hp_bar.max_value = max_hp
	hp_bar.value = current_hp
	hp_label.text = "%d / %d" % [current_hp, max_hp]

	resource_bar.max_value = max_resource
	resource_bar.value = current_resource
	resource_label.text = "%d / %d" % [current_resource, max_resource]
