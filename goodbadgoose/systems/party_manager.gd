class_name PartyManager extends Node

var all_characters: Array[Character] = []
var active_party_order: Array[Character] = []
var max_party_size: int = 4

func _init() -> void:
	_initialize_default_party()

func _initialize_default_party():
	all_characters.clear()
	active_party_order.clear()
	
	# Load from resources
	var char1 = CharacterDatabase.create("teelle")
	var char2 = CharacterDatabase.create("teelle")
	var char3 = CharacterDatabase.create("teelle")
	var char4 = CharacterDatabase.create("teelle")
	
	char2.name = "Téelle2"
	char2.display_name = "Téelle2"
	char3.name = "Téelle3"
	char3.display_name = "Téelle3"
	char4.name = "Téelle4"
	char4.display_name = "Téelle4"

	all_characters.append(char1)
	all_characters.append(char2)
	all_characters.append(char3)
	all_characters.append(char4)
	
	active_party_order = all_characters.duplicate()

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
