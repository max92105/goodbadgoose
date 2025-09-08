#class_name Character
#extends BattleActor
#
#var level : int = 1
#var current_experience : int = 0
#var experience_to_next_level: int = 100
#
#@export var battle_sprite_scene: PackedScene
#
#func gain_exp(experience: int):
	#current_experience += experience
#
	#while current_experience >= experience_to_next_level:
		#current_experience -= experience_to_next_level
		#level += 1
		#_on_level_up()
		#_update_experience_threshold()
#
#func _on_level_up():
	#print("%s leveled up to %d!" % [name, level])
#
	#max_hp += 10
	#max_resource += 5
	#current_hp = max_hp
	#current_resource = max_resource
	#
#func _update_experience_threshold():
	#experience_to_next_level = RewardSystem.get_experience_to_next_level(level)
