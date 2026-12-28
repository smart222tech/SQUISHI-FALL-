# SQUISHI FALL

**Build 1 — playable Android prototype**  
Godot 4.4.1 · GDScript · Portrait · Android APK

Steer a glossy mint slime through a mountain course, dodge falling rocks, survive as long as possible, and beat your best distance.

## Build 1 gameplay
- Smooth left/right movement with keyboard and on-screen touch buttons.
- Endless obstacle spawning with increasing difficulty.
- Area-based collision detection and Game Over state.
- Distance score and persistent best score saved locally.
- Restart without relaunching the app.
- Procedurally drawn background, slime and rock visuals; no external asset dependencies.

## Run in Godot
1. Install Godot 4.4.1.
2. Import this folder using project.godot.
3. Run scenes/Main.tscn.
4. Desktop controls: Left/Right arrows or A/D. Mobile controls: on-screen arrows.

## Android APK
GitHub Actions builds a debug APK on every push to main and on manual dispatch. Download it from the workflow run's Artifacts section as SQUISHI-FALL-Build-1-APK.

Package: com.pvul.squishifall  
Version: 0.1.0 · Version code: 1

## Project structure
- project.godot
- scenes/Main.tscn
- scripts/Main.gd
- scripts/SlimeVisual.gd
- scripts/RockVisual.gd
- export_presets.cfg
- .github/workflows/android-build.yml

## Roadmap
- Build 1: playable core loop and Android CI.
- Build 2: animation, impact feedback, sound and polished HUD.
- Build 3: menus, pause, power-ups and additional obstacle patterns.
- Build 4: performance, device testing and release preparation.

## License
MIT
