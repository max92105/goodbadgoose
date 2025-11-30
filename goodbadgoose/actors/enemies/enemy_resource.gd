class_name EnemyResource extends Resource

@export var enemy_id: String
@export var display_name: String
@export_multiline var description: String

@export_group("Stats")
@export var max_hp: int = 10
@export var max_resource: int = 0  # Most enemies don't use resources
@export var power: int = 5
@export var defense: int = 3
@export var initiative_min: int = 5
@export var initiative_max: int = 15
@export var size: Slot.Size = Slot.Size.SMALL

@export_group("Visual")
@export var battle_sprite_scene: PackedScene
@export var sprite_offset: Vector2 = Vector2.ZERO

@export_group("Skills")
@export var skills: Array[Skill] = []

@export_group("AI")
enum AIPattern {
	RANDOM,
	AGGRESSIVE,
	DEFENSIVE,
	HEALER
}
@export var ai_pattern: AIPattern = AIPattern.RANDOM

@export_group("Rewards")
@export var xp_reward: int = 10
@export var gold_min: int = 5
@export var gold_max: int = 10
@export var loot_table: LootTable

@export_group("Audio")
@export var hit_sound: AudioStream
@export var death_sound: AudioStream
