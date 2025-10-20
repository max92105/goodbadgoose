extends Node

var is_initialized : bool = false

var game_manager : GameManager = null : set = set_game_manager

func set_game_manager(value: GameManager) -> void:
	if game_manager == null:
		game_manager = value

var map_manager : MapManager
var encounter_manager : EncounterManager
var battle_manager : BattleManager
var party_manager : PartyManager
var inventory_manager : InventoryManager

func init_manager() -> bool:
	if(!is_initialized):
		map_manager = MapManager.new()
		encounter_manager = EncounterManager.new()
		battle_manager = BattleManager.new()
		party_manager = PartyManager.new()
		inventory_manager = InventoryManager.new()
		
		is_initialized = true
		
	return is_initialized
