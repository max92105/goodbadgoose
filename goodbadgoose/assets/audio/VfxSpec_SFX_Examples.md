# Example VfxSpec Configuration with SFX

Here's how to configure a VfxSpec resource to include sound effects:

## Heal Spell Example

```gdscript
# In the Godot editor, create a new VfxSpec resource and set:

cast_scene = "res://scenes/battles/vfxs/skills/heal_cast.tscn"
impact_scene = "res://scenes/battles/vfxs/skills/heal_impact.tscn" 
cast_sfx = "res://assets/audio/sfx/spells/heal_cast.wav"
impact_sfx = "res://assets/audio/sfx/spells/heal_impact.wav"
cast_sfx_volume = 0.0  # 0dB (normal volume)
impact_sfx_volume = -3.0  # Slightly quieter impact
```

## Attack Spell Example

```gdscript
# For a damage spell:

cast_scene = "res://scenes/battles/vfxs/skills/fireball_cast.tscn"
projectile_scene = "res://scenes/battles/vfxs/skills/fireball_projectile.tscn"
impact_scene = "res://scenes/battles/vfxs/skills/fire_explosion.tscn"
cast_sfx = "res://assets/audio/sfx/spells/fire_cast.wav"
impact_sfx = "res://assets/audio/sfx/spells/fire_impact.wav"
cast_sfx_volume = 2.0  # Slightly louder for dramatic effect
impact_sfx_volume = 0.0
speed_px_s = 600.0
```

## SFX Only (No Visual Effects)

```gdscript
# For spells that only need sound:

cast_scene = ""  # No visual
impact_scene = ""  # No visual
cast_sfx = "res://assets/audio/sfx/spells/heal_cast.wav"
impact_sfx = "res://assets/audio/sfx/spells/heal_impact.wav"
cast_sfx_volume = 0.0
impact_sfx_volume = 0.0
```

## Volume Guidelines

- **0.0 dB**: Normal volume
- **-6.0 dB**: Half volume (good for background effects)
- **3.0 dB**: Twice as loud (use sparingly)
- **-80.0 dB**: Effectively silent