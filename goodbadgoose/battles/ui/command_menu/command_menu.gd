extends Control

class_name CommandMenu

signal command_selected(command: String)
signal skill_selected(skill: Skill)
signal item_selected(item: InventoryItem)

@onready var attack_btn = $MainPanel/HBox/MainMargin/MainVBox/Attack
@onready var defend_btn = $MainPanel/HBox/MainMargin/MainVBox/Defend
@onready var skill_btn = $MainPanel/HBox/MainMargin/MainVBox/Skill
@onready var items_btn = $MainPanel/HBox/MainMargin/MainVBox/Items
@onready var run_btn = $MainPanel/HBox/MainMargin/MainVBox/Run
@onready var option_main_container = $MainPanel/HBox/OptionMargin
@onready var option_btn_container = $MainPanel/HBox/OptionMargin/OptionScroll/OptionMargin/OptionsContainer

func _ready():
	call_deferred("_connect_signals")

func _connect_signals():
	attack_btn.pressed.connect(func(): command_selected.emit("Attack"))
	defend_btn.pressed.connect(func(): command_selected.emit("Defend"))
	skill_btn.pressed.connect(_on_skill_pressed)
	items_btn.pressed.connect(_on_items_pressed)
	run_btn.pressed.connect(_on_run_pressed)
	
func _on_skill_pressed():
	command_selected.emit("Skill")

func _on_items_pressed():
	command_selected.emit("Items")	
	#CommandDispatcher.PROCESS_COMMAND.emit(ItemsCommand.new())
	
func _on_run_pressed():
	command_selected.emit("Run")	
	#CommandDispatcher.PROCESS_COMMAND.emit(RunCommand.new())

func show_skills_for_actor(actor: Character):
	option_main_container.visible = true

	for child in option_btn_container.get_children():
		option_btn_container.remove_child(child)
		child.queue_free()

	for skill in actor.skills:
		var btn = Button.new()
		
		btn.add_theme_font_size_override("font_size", 14)
		
		btn.text = skill.name

		if skill.resource_cost <= actor.current_resource:
			btn.pressed.connect(func(): _on_skill_chosen(skill))
		else:
			btn.disabled = true

		option_btn_container.add_child(btn)

func _on_skill_chosen(skill: Skill):
	skill_selected.emit(skill)
	option_main_container.visible = false

func show_items():
	option_main_container.visible = true

	for child in option_btn_container.get_children():
		option_btn_container.remove_child(child)
		child.queue_free()

	for inv_item in Globals.inventory_manager.get_items():
		if inv_item.item is Consumable and inv_item.quantity > 0:
			var btn = Button.new()
			btn.text = "%s (x%d)" % [inv_item.item.name, inv_item.quantity]
			
			btn.add_theme_font_size_override("font_size", 14)
			
			btn.pressed.connect(func(): _on_item_chosen(inv_item))
			option_btn_container.add_child(btn)

func _on_item_chosen(inventoryItem: InventoryItem):
	item_selected.emit(inventoryItem.item)
	option_main_container.visible = false
