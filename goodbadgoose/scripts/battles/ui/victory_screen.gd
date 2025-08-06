extends CanvasLayer
signal continue_pressed

@onready var exp_label = $Main/MainVBox/Content/ContantHBox/LeftPanel/LeftMargin/LeftVBox/EXPPanel/EXPMargin/EXPHBox/EXPValue
@onready var gold_label = $Main/MainVBox/Content/ContantHBox/LeftPanel/LeftMargin/LeftVBox/GoldPanel/GoldMargin/GoldHBox/GoldValue
@onready var character_panel_container = $Main/MainVBox/Content/ContantHBox/LeftPanel/LeftMargin/LeftVBox/LevelInfoPanel/CharacterIPanelContainer
@onready var loot_container = $Main/MainVBox/Content/ContantHBox/RightPanel/MarginContainer/VBoxContainer/LootPanel/MarginContainer/Loot
@onready var continue_button = $Main/MainVBox/Footer/Continue

# Preload the loot row scene
var item_looted_row_scene := preload("res://scenes/battles/ui/ItemLootedRow.tscn")
var character_panel_scene := preload("res://scenes/battles/ui/CharacterPanel.tscn")

func _ready():
	continue_button.pressed.connect(func(): continue_pressed.emit())

func show_results(exp: int, gold: int, characters: Array[Character], loot: Array[InventoryItem]):
	exp_label.text = str(exp)
	gold_label.text = str(gold)
	
	for character in characters:
		var character_panel = character_panel_scene.instantiate()
		character_panel.initialize(character.name, character.level, character.current_experience, character.experience_to_next_level)
		character_panel_container.add_child(character_panel)

	# Clear old loot (optional)
	for child in loot_container.get_children():
		child.queue_free()

	# Loot display using custom rows
	if loot.size() > 0:
		for entry in loot:
			var row = item_looted_row_scene.instantiate()
			row.initialize(entry.item.name, entry.quantity)
			loot_container.add_child(row)
			
	else:
		var label = Label.new()
		label.text = "No loot"
		loot_container.add_child(label)

	visible = true
