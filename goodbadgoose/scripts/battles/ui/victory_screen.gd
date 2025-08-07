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

func show_results(battle_reward : BattleReward, characters: Array):
	gold_label.text = str(battle_reward.gold)
	exp_label.text = str(battle_reward.experience)

	var exp_gain_per_character = battle_reward.experience / characters.size()
	
	for character in characters:
		var panel := character_panel_scene.instantiate()
		panel.initialize(character)

		character_panel_container.add_child(panel)	
		panel.animate_experience_gain(exp_gain_per_character)
		
	if battle_reward.loot.size() > 0:
		for entry in battle_reward.loot:
			var row = item_looted_row_scene.instantiate()
			row.initialize(entry.item.name, entry.quantity)
			loot_container.add_child(row)			
	else:
		var label = Label.new()
		label.text = "No loot"
		loot_container.add_child(label)

	visible = true
