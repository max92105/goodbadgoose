# Audio System Implementation

This document describes the new audio system added to support SFX for spell effects and battle music.

## Overview

The audio system consists of:
1. **AudioManager**: Centralized audio management
2. **Enhanced VfxSpec**: Support for spell SFX
3. **BattleVFX**: Integrated audio playback with visual effects
4. **Battle Music**: Automatic music management during battles

## Components

### AudioManager (`scripts/audio_manager.gd`)
- Manages music and SFX playback
- Supports fade in/out for music transitions
- Handles overlapping sound effects
- Accessible globally via `Globals.audio_manager`

### Enhanced VfxSpec (`scripts/battles/vfxs/vfx_spec.gd`)
New fields added:
- `cast_sfx`: Sound effect when spell is cast
- `impact_sfx`: Sound effect when spell impacts target
- `cast_sfx_volume`: Volume for cast SFX (in dB)
- `impact_sfx_volume`: Volume for impact SFX (in dB)

### BattleVFX Updates (`scripts/battles/vfxs/battle_vfx.gd`)
New methods:
- `play_one_shot_with_sfx()`: Play VFX with optional SFX
- `play_on_targets_with_sfx()`: Play VFX on multiple targets with SFX
- Enhanced `play_for_skill()`: Automatically plays SFX when configured in VfxSpec

### Battle Music Integration (`scripts/battles/battle_manager.gd`)
- **Battle Start**: Plays `battle_music.ogg` with fade-in
- **Battle End**: Stops battle music with fade-out, resumes exploration music
- **Attack SFX**: Plays attack sound effects for physical attacks

## File Structure

```
assets/audio/
├── README.md                    # Audio asset documentation
├── VfxSpec_SFX_Examples.md     # Configuration examples
├── music/
│   ├── battle_music.ogg        # Battle background music
│   └── exploration_music.ogg   # Exploration background music
└── sfx/
    ├── attack_hit.wav          # Physical attack sound
    └── spells/
        ├── heal_cast.wav       # Healing spell cast sound
        ├── heal_impact.wav     # Healing spell impact sound
        ├── fire_cast.wav       # Fire spell cast sound
        └── fire_impact.wav     # Fire spell impact sound
```

## Usage

### Adding Spell SFX

1. **Place audio files** in appropriate folders under `assets/audio/sfx/spells/`
2. **Configure VfxSpec** resource in Godot editor:
   ```gdscript
   cast_sfx = "res://assets/audio/sfx/spells/heal_cast.wav"
   impact_sfx = "res://assets/audio/sfx/spells/heal_impact.wav"
   cast_sfx_volume = 0.0  # Normal volume
   impact_sfx_volume = -3.0  # Slightly quieter
   ```
3. **Assign VfxSpec** to your Skill resource

### Playing Custom SFX

```gdscript
# Play a sound effect anywhere in the game
if Globals.audio_manager:
    Globals.audio_manager.play_sfx("res://assets/audio/sfx/menu_select.wav", 0.0)
```

### Managing Music

```gdscript
# Play music with fade-in
Globals.audio_manager.play_music("res://assets/audio/music/battle_music.ogg", 1.0, true)

# Stop music with fade-out
Globals.audio_manager.stop_music(1.5)

# Adjust volume
Globals.audio_manager.set_music_volume(-6.0)  # Half volume
```

## Volume Guidelines

- **0.0 dB**: Normal/reference volume
- **-6.0 dB**: Half volume (good for ambient effects)
- **-12.0 dB**: Quarter volume
- **3.0 dB**: Roughly twice as loud (use sparingly)
- **-80.0 dB**: Effectively silent

## Supported Audio Formats

- **OGG Vorbis** (`.ogg`): Recommended for music (compressed, loopable)
- **WAV** (`.wav`): Recommended for SFX (uncompressed, low latency)
- **MP3** (`.mp3`): Supported but OGG preferred

## Automatic Features

- **Battle transitions**: Music automatically changes when entering/leaving battles
- **SFX integration**: Spell effects automatically play associated sounds
- **Fade transitions**: Smooth music transitions between different game states
- **Overlap support**: Multiple SFX can play simultaneously
- **Error handling**: Missing audio files are gracefully handled with console warnings

The system is designed to be simple to use while providing comprehensive audio support for the game's combat and exploration systems.