extends Node

var is_initialized : bool = false

var game_manager : GameManager = null : set = set_game_manager

func set_game_manager(value: GameManager) -> void:
	if game_manager == null:
		game_manager = value

var event_bus : EventBus = null

var exploration_manager : ExplorationManager
var encounter_manager : EncounterManager
var battle_manager : BattleManager
var party_manager : PartyManager
var inventory_manager : InventoryManager
var audio_manager : AudioManager
var vfx_service : VfxService

func init_managers() -> bool:
	if(!is_initialized):
		event_bus = EventBus.new()	

		exploration_manager = ExplorationManager.new()
		encounter_manager = EncounterManager.new()
		battle_manager = BattleManager.new()
		party_manager = PartyManager.new()
		inventory_manager = InventoryManager.new()
		audio_manager = AudioManager.new()
		vfx_service = VfxService.new()
		
		add_child(audio_manager)
		add_child(event_bus)
		add_child(vfx_service)
		add_child(battle_manager)
		
		event_bus.music_change_requested.connect(audio_manager.play_music)
		event_bus.sfx_play_requested.connect(audio_manager.play_sfx)

		is_initialized = true
		
	return is_initialized
