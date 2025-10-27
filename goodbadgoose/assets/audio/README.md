# Audio Assets

This folder contains all audio assets for the game.

## Folder Structure

- `music/` - Background music files (battle music, exploration music, etc.)
- `sfx/` - Sound effects
  - `spells/` - Sound effects for spell casting and impacts
  - Other SFX categories can be added as needed

## Supported Formats

Godot supports the following audio formats:
- `.ogg` (Ogg Vorbis) - Recommended for music (compressed, good quality)
- `.wav` - Recommended for short SFX (uncompressed, low latency)
- `.mp3` - Also supported but OGG is preferred

## File Naming Convention

### Music
- `battle_music.ogg` - Main battle theme
- `exploration_music.ogg` - Overworld/exploration theme
- `victory_music.ogg` - Victory fanfare

### Spell SFX
- `{spell_name}_cast.wav` - Sound when spell is being cast
- `{spell_name}_impact.wav` - Sound when spell hits target
- `heal_cast.wav` - Example: Healing spell cast sound
- `heal_impact.wav` - Example: Healing spell impact sound

### General SFX
- `attack_hit.wav` - Physical attack sounds
- `menu_select.wav` - UI interaction sounds
- `footsteps.wav` - Movement sounds