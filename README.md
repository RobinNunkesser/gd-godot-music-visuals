# Agentic Music Visuals (`gd-godot-music-visuals`)

Audio-visual co-compositions built in **Godot 4.7 (`Forward+`)** synchronized with [`agentic-asset-pipeline`](https://pypi.org/project/agentic-asset-pipeline/).

## Compositions

### 1. Astral Resonance (`entries/astral_resonance/`)
- **Style:** Melodic Trance / Progressive Electronic (126 BPM, D natural minor, 32 bars, ~61 s)
- **Track spec:** `tracks/astral_resonance.track.json` (generated via `scripts/compose_astral_resonance.py`)
- **Visuals:** FBM starfield sky shader, audio-reactive displaced crystal core, orbital rings, perspective horizon grid with radial kick waves, and 180 `MultiMesh` crystal shards driven by 60-fps `bands` (`rms`/`low`/`mid`/`high`), `kicks`, `sections`, `events`, and `tracks.astral_bells`.

## Reproducing Audio & 60-fps Video

```bash
# 1. Generate & verify track
python3 scripts/compose_astral_resonance.py
harmony-check --strict tracks/astral_resonance.track.json
render-track tracks/astral_resonance.track.json --out-dir assets/audio --ogg --viz
audio-qa check assets/audio/astral_resonance.wav

# 2. Multi-shot QA & 60-fps MP4 capture
godot-shot-qa --project . --scene res://entries/astral_resonance/main.tscn --times 2.0,16.0,32.0 --out qa_shots
godot-shot-qa --project . --scene res://entries/astral_resonance/main.tscn --out renders/astral_resonance.mp4 --duration 60.95 --fps 60
```
