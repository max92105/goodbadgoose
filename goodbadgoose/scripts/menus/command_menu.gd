extends Control

class_name CommandMenu

signal command_selected(command: String)
signal skill_selected(skill: Skill)
signal item_selected(item: InventoryItem)

func _ready():
	$PanelContainer/HBoxContainer/VBoxContainer/Attack.pressed.connect(func(): command_selected.emit("Attack"))
	$PanelContainer/HBoxContainer/VBoxContainer/Defend.pressed.connect(func(): command_selected.emit("Defend"))
	$PanelContainer/HBoxContainer/VBoxContainer/Skill.pressed.connect(_on_skill_pressed)
	$PanelContainer/HBoxContainer/VBoxContainer/Item.pressed.connect(_on_item_pressed)
	$PanelContainer/HBoxContainer/VBoxContainer/Run.pressed.connect(func(): command_selected.emit("Run"))
	
	$PanelContainer/HBoxContainer/ScrollContainer.custom_minimum_size = Vector2(155, 200)
	$PanelContainer/HBoxContainer/ScrollContainer.size_flags_horizontal = Control.SIZE_EXPAND
	$PanelContainer/HBoxContainer/ScrollContainer.size_flags_vertical = Control.SIZE_FILL

	$PanelContainer/HBoxContainer/ScrollContainer/OptionsContainer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	$PanelContainer/HBoxContainer/ScrollContainer/OptionsContainer.size_flags_vertical = Control.SIZE_FILL

func _on_skill_pressed():
	command_selected.emit("Skill")

func _on_item_pressed():
	command_selected.emit("Item")

func show_skills_for_actor(actor: Character):
	$PanelContainer/HBoxContainer/ScrollContainer.visible = true

	for child in $PanelContainer/HBoxContainer/ScrollContainer/OptionsContainer.get_children():
		$PanelContainer/HBoxContainer/ScrollContainer/OptionsContainer.remove_child(child)
		child.queue_free()

	for skill in actor.skills:
		var btn = Button.new()
		btn.text = skill.name

		if skill.resource_cost <= actor.current_resource:
			btn.pressed.connect(func(): _on_skill_chosen(skill))
		else:
			btn.disabled = true

		$PanelContainer/HBoxContainer/ScrollContainer/OptionsContainer.add_child(btn)

func _on_skill_chosen(skill: Skill):
	skill_selected.emit(skill)
	$PanelContainer/HBoxContainer/ScrollContainer.visible = false

func show_items():
	$PanelContainer/HBoxContainer/ScrollContainer.visible = true

	for child in $PanelContainer/HBoxContainer/ScrollContainer/OptionsContainer.get_children():
		$PanelContainer/HBoxContainer/ScrollContainer/OptionsContainer.remove_child(child)
		child.queue_free()

	for inv_item in InventoryManager.get_items():
		if inv_item.item is Consumable and inv_item.quantity > 0:
			var btn = Button.new()
			btn.text = "%s (x%d)" % [inv_item.item.name, inv_item.quantity]
			btn.pressed.connect(func(): _on_item_chosen(inv_item))
			$PanelContainer/HBoxContainer/ScrollContainer/OptionsContainer.add_child(btn)

func _on_item_chosen(inventoryItem: InventoryItem):
	item_selected.emit(inventoryItem.item)
	$PanelContainer/HBoxContainer/ScrollContainer.visible = false
