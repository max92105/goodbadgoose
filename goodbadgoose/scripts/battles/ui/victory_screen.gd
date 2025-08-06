extends CanvasLayer
signal continue_pressed

@onready var exp_label = $Main/MainVBox/Content/ContantHBox/LeftPanel/LeftMargin/LeftVBox/EXPPanel/EXPMargin/EXPHBox/EXPValue
@onready var gold_label = $Main/MainVBox/Content/ContantHBox/LeftPanel/LeftMargin/LeftVBox/GoldPanel/GoldMargin/GoldHBox/GoldValue
@onready var levelups_container = $Main/MainVBox/Content/ContantHBox/LeftPanel/LeftMargin/LeftVBox/LevelInfoPanel/LevelUp
@onready var loot_container = $Main/MainVBox/Content/ContantHBox/RightPanel/MarginContainer/VBoxContainer/LootPanel/MarginContainer/Loot
@onready var continue_button = $Main/MainVBox/Footer/Continue

# Preload the loot row scene
var ItemLootedRowScene := preload("res://scenes/battles/ui/ItemLootedRow.tscn")

func _ready():
	continue_button.pressed.connect(func(): continue_pressed.emit())

func show_results(exp: int, gold: int, character_level_up: Array[String], loot: Array[InventoryItem]):
	exp_label.text = str(exp)
	gold_label.text = str(gold)
	
	for character_name in character_level_up:
		var label = Label.new()
		label.text = "%s leveled up!" % character_name
		levelups_container.add_child(label)

	# Clear old loot (optional)
	for child in loot_container.get_children():
		child.queue_free()

	# Loot display using custom rows
	if loot.size() > 0:
		for entry in loot:
			var row = ItemLootedRowScene.instantiate()
			row.initialize(entry.item.name, entry.quantity)
			loot_container.add_child(row)
			
	else:
		var label = Label.new()
		label.text = "No loot"
		loot_container.add_child(label)

	visible = true
