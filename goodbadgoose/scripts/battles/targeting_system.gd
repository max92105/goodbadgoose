class_name TargetingSystem

extends Resource

signal target_confirmed(targets: Array)
signal targeting_cancelled()

enum TargetTypes {
	NONE,
	SELF,
	ENEMY,
	ALLY,
	ALL_ENEMIES,
	ALL_ALLIES,
	FAINTED_ALLY,
	ALL_FAINTED_ALLIES
}

var is_targeting := false
var current_type: TargetTypes = TargetTypes.NONE
var selected_targets: Array = []

var actor = null
var action_type = null
var action_data = null

func start_targeting(current_actor, ennemies, characters, _action_type, _action_data = null):
	actor = current_actor
	action_type = _action_type
	action_data = _action_data
	selected_targets.clear()
	is_targeting = true

	if action_data is Skill:
		current_type = action_data.target_type
	elif action_type == BattleActions.Actions.ATTACK:
		current_type = TargetTypes.ENEMY
	elif action_type == BattleActions.Actions.DEFEND:
		current_type = TargetTypes.SELF
	else:
		current_type = TargetTypes.NONE

	match current_type:
		TargetTypes.SELF:
			selected_targets = [actor]
			emit_signal("target_confirmed", selected_targets)

		TargetTypes.ALL_ENEMIES:
			selected_targets = ennemies.filter(func(e): return not e.is_dead())
			emit_signal("target_confirmed", selected_targets)

		TargetTypes.ALL_ALLIES:
			selected_targets = characters.filter(func(c): return not c.is_dead())
			emit_signal("target_confirmed", selected_targets)

		TargetTypes.ALL_FAINTED_ALLIES:
			selected_targets = characters.filter(func(c): return c.is_dead())
			emit_signal("target_confirmed", selected_targets)

		TargetTypes.FAINTED_ALLY:
			# Wait for click
			pass
		TargetTypes.ALLY:
			# Wait for click
			pass
		TargetTypes.ENEMY:
			# Wait for click
			pass

		_:
			is_targeting = false

func handle_click(target):
	if not is_targeting:
		return

	match current_type:
		TargetTypes.ENEMY:
			if target is Enemy:
				selected_targets = [target]
				emit_signal("target_confirmed", selected_targets)

		TargetTypes.ALLY:
			if target is Character and not target.is_dead():
				selected_targets = [target]
				emit_signal("target_confirmed", selected_targets)

		TargetTypes.FAINTED_ALLY:
			if target is Character and target.is_dead():
				selected_targets = [target]
				emit_signal("target_confirmed", selected_targets)
				
func handle_input(event):
	if is_targeting and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		cancel()
		emit_signal("targeting_cancelled")

func cancel():
	is_targeting = false
	selected_targets.clear()
	current_type = TargetTypes.NONE
	actor = null
	action_type = null
	action_data = null
