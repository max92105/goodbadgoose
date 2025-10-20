class_name PartyManager extends Node

var all_characters: Array[Character] = []
var active_party_order: Array[Character] = []
var max_party_size: int = 4

const VFX_HEAL_SHIMMER: VfxSpec = preload("res://data/skills/vfx_heal_shimmer.tres")

func _init() -> void:
	_initialize_characters()

func _initialize_characters():
	all_characters.clear()

	var fireblast = Skill.new()
	fireblast.name = "Fireblast"
	fireblast.target_type = TargetingSystem.TargetTypes.ENEMY
	fireblast.resource_cost = 1
	fireblast.effect_value = 20
	fireblast.effect_type = EffectTypes.Types.DAMAGE

	var fireball = Skill.new()
	fireball.name = "Fireball"
	fireball.target_type = TargetingSystem.TargetTypes.ALL_ENEMIES
	fireball.resource_cost = 2
	fireball.effect_value = 10
	fireball.effect_type = EffectTypes.Types.DAMAGE

	var heal = Skill.new()
	heal.name = "Heal"
	heal.target_type = TargetingSystem.TargetTypes.ALLY
	heal.resource_cost = 2
	heal.effect_value = 10
	heal.effect_type = EffectTypes.Types.HEAL
	heal.vfx = VFX_HEAL_SHIMMER

	var mass_heal = Skill.new()
	mass_heal.name = "Mass Heal"
	mass_heal.target_type = TargetingSystem.TargetTypes.ALL_ALLIES
	mass_heal.resource_cost = 2
	mass_heal.effect_value = 20
	mass_heal.effect_type = EffectTypes.Types.HEAL
	mass_heal.vfx = VFX_HEAL_SHIMMER
		
	var character1 = Character.new()
	character1.name = "Lazarus"
	character1.max_hp = 20
	character1.current_hp = 20
	character1.initiative = randi_range(5, 20)
	character1.battle_sprite_scene = SceneRegistry.BATTLE_ACTOR_SPRITE_SCENE
	character1.skills.append(fireblast)
	character1.skills.append(fireball)
	character1.skills.append(heal)
	character1.skills.append(mass_heal)

	var character2 = Character.new()
	character2.name = "Faolyhn"
	character2.max_hp = 20
	character2.current_hp = 20
	character2.initiative = randi_range(5, 20)
	character2.battle_sprite_scene = SceneRegistry.BATTLE_ACTOR_SPRITE_SCENE
	
	var character3 = Character.new()
	character3.name = "Sarxian"
	character3.max_hp = 20
	character3.current_hp = 20
	character3.initiative = randi_range(5, 20)
	character3.battle_sprite_scene = SceneRegistry.BATTLE_ACTOR_SPRITE_SCENE
	
	var character4 = Character.new()
	character4.name = "Jazog"
	character4.max_hp = 20
	character4.current_hp = 20
	character4.initiative = randi_range(5, 20)
	character4.battle_sprite_scene = SceneRegistry.BATTLE_ACTOR_SPRITE_SCENE
	character4.skills.append(fireblast)
	character4.skills.append(fireball)
	character4.skills.append(heal)
	character4.skills.append(mass_heal)

	all_characters.append(character1)
	all_characters.append(character2)
	all_characters.append(character3) 
	all_characters.append(character4)
	
	active_party_order.append(character1)
	active_party_order.append(character2)
	active_party_order.append(character3) 
	active_party_order.append(character4)

func set_party_order(new_order: Array[Character]):
	var valid_order := new_order.filter(func(c): return all_characters.has(c)).slice(0, max_party_size)

	for c in all_characters:
		c.is_active = false

	for c in valid_order:
		c.is_active = true

	active_party_order = valid_order

func get_active_party_member_count() -> int:
	return all_characters.count(func(c): return c.is_active)

func add_to_party(character: Character):
	if not character.is_active and get_active_party_member_count() < max_party_size:
		character.is_active = true
		active_party_order.append(character)

func remove_from_party(character: Character):
	if not character.is_main_character:
		character.is_active = false
		active_party_order.erase(character)

func get_character_by_id(id: String) -> Character:
	for c in all_characters:
		if c.id == id:
			return c
	return null
