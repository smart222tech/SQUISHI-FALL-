# Build Report — Build 1

## 1. Cycle
Build 1 — playable core prototype.

## 2. Baseline inspection
The repository initially contained a concept README and an empty workflow file; no Godot project or Android export configuration was present.

## 3. Implemented
Created the Godot project, main scene, gameplay script, procedural slime/rock visuals, Android export preset and CI workflow.

## 4. Gameplay
Player steering, obstacle spawning, collision handling, distance scoring, saved best score and restart are implemented.

## 5. UI and art
Portrait HUD, touch buttons, game-over panel, mountain silhouettes and procedural character/obstacle drawings.

## 6. Automated checks
GitHub Actions imports the project, performs a headless startup check and exports a debug APK.

## 7. Build status
First CI run completed Godot import and startup validation but failed Android export. The export preset validation returned an empty configuration error. Diagnosis: ETC2/ASTC texture compression was disabled in project settings, which Android export requires. Enabled `rendering/textures/vram_compression/import_etc2_astc=true`; rebuild pending.

## 8. Documentation
README, CHANGELOG, ROADMAP, DEVELOPMENT_STATUS and this report updated.

## 9. Next steps
Inspect CI logs, fix any engine/export issues, download and install the APK, then use playtest feedback for Build 2.
