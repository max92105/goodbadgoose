class_name VfxSpec
extends Resource

# optional pieces — use what you need
@export var cast_scene: String = ""        # optional: plays on caster first
@export var projectile_scene: String = ""  # optional: travels from caster to target
@export var impact_scene: String = ""      # plays on each target on hit
@export var speed_px_s: float = 900.0
@export var caster_offset := Vector2(0, -8)
@export var target_offset := Vector2(0, -8)

# Audio effects
@export var cast_sfx: String = ""          # Sound effect when spell is cast
@export var impact_sfx: String = ""        # Sound effect when spell impacts target
@export var cast_sfx_volume: float = 0.0   # Volume for cast SFX (in dB)
@export var impact_sfx_volume: float = 0.0 # Volume for impact SFX (in dB)
