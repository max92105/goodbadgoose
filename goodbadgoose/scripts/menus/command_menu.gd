extends Control

class_name CommandMenu

signal command_selected(command: String)
signal skill_selected(skill: Skill)

func _ready():
	$PanelContainer/HBoxContainer/VBoxContainer/Attack.pressed.connect(func(): command_selected.emit("Attack"))
	$PanelContainer/HBoxContainer/VBoxContainer/Skill.pressed.connect(_on_skill_pressed)
	$PanelContainer/HBoxContainer/VBoxContainer/Defend.pressed.connect(func(): command_selected.emit("Defend"))
	$PanelContainer/HBoxContainer/VBoxContainer/Run.pressed.connect(func(): command_selected.emit("Run"))

func _on_skill_pressed():
	command_selected.emit("Skill")
	
func show_skills_for_actor(actor: Character):
	$PanelContainer/HBoxContainer/OptionsContainer.visible = true
	
	for child in $PanelContainer/HBoxContainer/OptionsContainer.get_children():
		$PanelContainer/HBoxContainer/OptionsContainer.remove_child(child)
		child.queue_free() 

	for skill in actor.skills:
		var btn = Button.new()
		btn.text = skill.name
		
		if skill.resource_cost < actor.current_resource:
			btn.pressed.connect(func(): _on_skill_chosen(skill))
		else:
			btn.disabled
			
		$PanelContainer/HBoxContainer/OptionsContainer.add_child(btn)

func _on_skill_chosen(skill: Skill):
	skill_selected.emit(skill)
	$PanelContainer/HBoxContainer/OptionsContainer.visible = false
