# PVUL Game Asset Credits — SQUISHI FALL

## Curated sound effects

Source: [SFXMint CC0 Sound Effects](https://huggingface.co/datasets/flreey/sfxmint-cc0-sound-effects)

Dataset card declares **CC0-1.0**. Selected preview samples are downloaded by the Android GitHub Actions workflow into `res://audio/` before Godot import. They are bundled in the APK and work offline.

| File | In-game use |
|---|---|
| `cartoon-boing-01.mp3` | Jump |
| `cartoon-bonk-01.mp3` | Insufficient coins / blocked action |
| `body-fall-01.mp3` | Game over |
| `casino-jackpot-chime-01.mp3` | Coins and skin unlock |
| `angelic-choir-01.mp3` | Magnet / shield |
| `blizzard-wind-01.mp3` | Avalanche warning |
| `cartoon-pop-01.mp3` | Run start |

The procedural fallback remains enabled if a downloaded asset is unavailable. Existing generated background music, gameplay controls, mountain physics, and save data are unchanged.

Dataset license and description: https://huggingface.co/datasets/flreey/sfxmint-cc0-sound-effects
