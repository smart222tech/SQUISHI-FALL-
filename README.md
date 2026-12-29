# SQUISHI FALL\n\n**Build 3.1 — true 3D mountain fall + CC0 audio**  \nGodot 4.4.1 · Android · Portrait · PVUL\n\n## Gameplay\n- A real 3D third-person camera follows Squishi down a wide, uneven mountain slope.\n- The ground is a generated 3D terrain mesh with irregular ridges, bumps and changing elevation — there is no fixed lane or road.\n- Gravity and character-body movement make Squishi descend, briefly leave the ground over terrain changes, and land again.\n- Drag left/right to steer across the mountain; double-tap while grounded to jump.\n- Avoid rocks and trees, collect Squishi coins, unlock skins and keep your best distance.\n\n## Android APK\nGitHub Actions exports a debug APK as SQUISHI-FALL-Build-3-APK. Package com.pvul.squishifall, version 0.3.1 (4).\n\n## Development\nOpen project.godot in Godot 4.4.1. Desktop: mouse drag and double click. Procedural terrain and objects are generated at runtime.\n

## Build 3.1 — Offline CC0 sound effects
- Added seven SFXMint CC0-1.0 samples for jump, blocked action, game start, game over, coins/skin unlock, shield/magnet and avalanche.
- Audio is downloaded and bundled during Android CI, then plays offline.
- Existing procedural background music, terrain, gravity, steering, double-tap jump, coins, skins and save data are preserved.
- Procedural tones remain as a fallback if a sample is unavailable.
- Android version: 0.3.1 / versionCode 4.
- Validation and APK export passed: [GitHub Actions run #52562618280](https://github.com/smart222tech/SQUISHI-FALL-/actions/runs/52562618280).
- Download the `SQUISHI-FALL-Android-56` artifact from that run.

See [AUDIO_CREDITS.md](AUDIO_CREDITS.md) for asset source and event mapping.
