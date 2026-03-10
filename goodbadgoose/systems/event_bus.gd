class_name EventBus
extends Node

# Title Screen
signal start_new_game_pressed()

# Game States
signal game_state_changed(old_state: GameState.States, current_state :  GameState.States)

# Game Menu
signal resume_game_pressed()

# Battle Events
signal battle_started(battle_config: BattleConfig)
signal battle_ended(victory: bool, rewards: BattleReward)
signal turn_started(actor: BattleActor)
signal turn_ended(actor: BattleActor)
signal skill_used(user: BattleActor, skill: Skill, targets: Array)
signal actor_died(actor: BattleActor)

# Map Events
signal map_changed(map_path: String)
signal encounter_triggered(encounter: EncounterResource)

# Audio Events
signal music_change_requested(music_path: String, fade_duration: float)
signal sfx_play_requested(sfx_path: String, volume_db: float)
