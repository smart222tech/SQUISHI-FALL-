# SQUISHI FALL — continuous development
## Goal
Deliver a playable third-person 3D mountain falling game, not a lane runner or a prototype.
## Cycle
1. Inspect main, README, ROADMAP, DEVELOPMENT_STATUS, BUILD_REPORT, recent commits and CI. Identify the latest successful APK and unresolved failures.
2. Select ONE measurable improvement from the roadmap. Preserve existing controls, audio, shop, saves and menus.
3. Implement in a feature branch; do not delete existing assets or overwrite unrelated work. Use Godot 4.4.1 compatible APIs.
4. Run import, headless scene validation and Android export. Inspect logs for errors; a green export alone is not device QA. Fix failures before proceeding.
5. Update README, CHANGELOG, ROADMAP, DEVELOPMENT_STATUS and BUILD_REPORT; increment version/build, document tests and limitations in English.
6. Publish an APK artifact with a unique build number and report the run URL, artifact name, commit and remaining device tests in Russian. Do not claim device testing without evidence.
7. After a successful cycle, select the next bounded task. Stop on repeated failures, missing permissions or a change requiring user input. Do not merge unreviewed changes to main automatically.
## Initial cycles
- Cycle 1: verify current 3D build and correct build numbering and export errors.
- Cycle 2: physical obstacle collision and recoverable fall, with clear feedback.
- Cycle 3: improve third-person camera and airborne/landing animation on uneven terrain.
- Cycle 4: chunked terrain streaming with bounded memory; preserve downhill movement.
## Acceptance
No fixed lane; character falls downhill over uneven 3D terrain. Touch drag steers, double tap jumps. No startup errors in headless logs. Each cycle has a separate commit and APK artifact. Device testing remains pending until tested on a real phone.
