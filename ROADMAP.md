# Roadmap\n\n## Build 1 — Core prototype\n- [x] Android export and core loop\n\n## Build 2 — Perspective prototype\n- [x] Title screen and icon\n- [x] Touch drag and double-tap jump\n- [x] Collectibles, skin shop and procedural audio\n\n## Build 3 — Real 3D mountain fall\n- [x] Replace lane illusion with a wide 3D terrain mesh\n- [x] Generate irregular slope, ridges and height variation\n- [x] Use terrain collision and gravity-driven CharacterBody3D movement\n- [x] Add third-person follow camera and 3D obstacles/collectibles\n- [ ] Verify runtime stability and performance on Android device\n\n## Build 4 — Gameplay production pass\n- [ ] Add robust terrain chunk streaming for effectively endless downhill runs\n- [ ] Add proper physical obstacle collision and richer character fall/recovery animations\n- [ ] Add sound mix, settings, pause and accessibility controls\n- [ ] Tune mountain difficulty and performance from device playtests\n

## Build 3.1 — CC0 audio upgrade (completed)
- [x] Add seven curated CC0 SFX for core gameplay events.
- [x] Download and bundle samples during Android CI for offline playback.
- [x] Keep procedural fallback and existing background music.
- [x] Preserve movement, terrain physics, controls and save data.
- [x] Export Android version 0.3.1 / code 4.
- [ ] Physical Android device test of audio volume and event timing.

## Next visual asset pass
- [ ] Review CC0 character, terrain, obstacle and environment assets before integration.
- [ ] Keep the existing 3D terrain and movement model unchanged while testing visual replacements.
