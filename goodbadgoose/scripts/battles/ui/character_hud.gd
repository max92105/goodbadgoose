extends Control
class_name CharacterHUD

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
	print("[CharacterHUD] ready for: ", character_name)
	update_panel()

func initialize(character: Character) -> void:
	character_name = character.name
	current_hp = character.current_hp
	max_hp = character.max_hp
	current_resource = character.current_resource
	max_resource = character.max_resource
	
	# If already in tree, update immediately
	if is_inside_tree():
		update_panel()

func update_panel():
	if not is_inside_tree():
		return  # Wait for _ready()
	
	name_label.text = character_name

	hp_bar.max_value = max_hp
	hp_bar.value = current_hp
	hp_label.text = "%d / %d" % [current_hp, max_hp]

	resource_bar.max_value = max_resource
	resource_bar.value = current_resource
	resource_label.text = "%d / %d" % [current_resource, max_resource]
