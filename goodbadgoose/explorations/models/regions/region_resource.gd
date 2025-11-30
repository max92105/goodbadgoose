class_name RegionResource extends Resource

@export var region_id: String
@export var region_name: String

@export_group("Encounters")
@export var encounter_pool: Array[EncounterResource] = []
@export var min_steps: int = 10
@export var max_steps: int = 30
@export var encounter_enabled: bool = true

@export_group("Battle Settings")
@export var background_texture: Texture2D
@export var slot_layout_scene: PackedScene
@export var battle_music: AudioStream

@export_group("Audio")
@export var exploration_music: AudioStream
@export var ambient_sounds: Array[AudioStream] = []
