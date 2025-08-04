extends CanvasLayer
signal continue_pressed

@onready var exp_label = $PanelContainer/VBoxContainer/Experience
@onready var gold_label = $PanelContainer/VBoxContainer/Gold
@onready var levelups_container = $PanelContainer/VBoxContainer/LevelUp
@onready var loot_container = $PanelContainer/VBoxContainer/Loot
@onready var continue_button = $PanelContainer/VBoxContainer/Continue

func _ready():
	continue_button.pressed.connect(func(): continue_pressed.emit())

func show_results(exp: int, gold: int, character_level_up: Array[String], loot: Array[InventoryItem]):
	exp_label.text = "Experience gained : %d " % [exp]
	gold_label.text = "Gold gained : %d " % [gold]
	
	for character_name in character_level_up:
		var label = Label.new()
		label.text = "%s leveled up!" % name
		levelups_container.add_child(label)

	# Loot
	if loot.size() > 0:
		for entry in loot:
			var label = Label.new()
			label.text = "%s x%d" % [entry.item.name, entry.quantity]
			loot_container.add_child(label)
	else:
		var label = Label.new()
		label.text = "No loot"
		loot_container.add_child(label)

	visible = true
