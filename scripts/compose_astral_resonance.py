#!/usr/bin/env python3
"""Generate astral_resonance.track.json for agentic-music-visuals Pilot 1."""

import json
from pathlib import Path

OUT_PATH = Path(__file__).resolve().parent.parent / "tracks" / "astral_resonance.track.json"
OUT_PATH.parent.mkdir(parents=True, exist_ok=True)

# D natural minor progression: Dm -> Bb -> F -> C (voiced cleanly above bass+12)
CHORD_CYCLE = [
    ([57, 62, 65, 69], 38),  # Dm (A3, D4, F4, A4)
    ([53, 58, 62, 65], 34),  # Bb (F3, Bb3, D4, F4)
    ([57, 60, 65, 69], 41),  # F  (A3, C4, F4, A4)
    ([55, 60, 64, 67], 36),  # C  (G3, C4, E4, G4)
]

chords = []
for bar in range(32):
    notes, root = CHORD_CYCLE[bar % 4]
    chords.append([notes, root, bar, bar + 1])

# Rolling 16th-note trance bass pattern (relative to chord root, in semitones)
# Syncopated offbeat/rolling octave pattern
bass_pattern = [
    [0.0, 0, 0.25, 0.72],
    [0.5, 12, 0.22, 0.85],
    [0.75, 0, 0.22, 0.65],
    [1.0, 0, 0.25, 0.74],
    [1.5, 12, 0.22, 0.88],
    [1.75, 0, 0.22, 0.65],
    [2.0, 0, 0.25, 0.76],
    [2.5, 12, 0.22, 0.86],
    [2.75, 7, 0.22, 0.70],
    [3.0, 0, 0.25, 0.75],
    [3.5, 12, 0.22, 0.90],
    [3.75, 12, 0.22, 0.68],
]

# Arp pattern (relative to chord notes)
arp_pattern = [
    [0.0, 0, 0.22, 0.80],
    [0.25, 1, 0.22, 0.68],
    [0.5, 2, 0.22, 0.85],
    [0.75, 3, 0.22, 0.72],
    [1.0, 2, 0.22, 0.78],
    [1.25, 1, 0.22, 0.65],
    [1.5, 3, 0.22, 0.88],
    [1.75, 2, 0.22, 0.70],
    [2.0, 0, 0.22, 0.82],
    [2.25, 2, 0.22, 0.70],
    [2.5, 3, 0.22, 0.90],
    [2.75, 1, 0.22, 0.68],
    [3.0, 2, 0.22, 0.80],
    [3.25, 3, 0.22, 0.75],
    [3.5, 2, 0.22, 0.86],
    [3.75, 1, 0.22, 0.72],
]

# Lead melody (bars 8..24) - strictly chord/scale tones in D natural minor
# [bar, beat, midi_note, dur_beats, gain]
lead = []

# Act II (Bars 8-15): Ascending motif introducing the theme
motif_act2 = [
    # Bar 0 (Dm: D F A)
    (0, 0.0, 69, 1.5, 0.78),   # A4
    (0, 1.5, 74, 1.0, 0.84),   # D5
    (0, 2.5, 72, 0.5, 0.76),   # C5 (passing)
    (0, 3.0, 69, 1.0, 0.80),   # A4
    # Bar 1 (Bb: Bb D F)
    (1, 0.0, 70, 1.5, 0.82),   # Bb4
    (1, 1.5, 74, 1.0, 0.86),   # D5
    (1, 2.5, 77, 1.5, 0.88),   # F5
    # Bar 2 (F: F A C)
    (2, 0.0, 72, 1.5, 0.80),   # C5
    (2, 1.5, 77, 1.0, 0.85),   # F5
    (2, 2.5, 76, 0.5, 0.76),   # E5 (passing)
    (2, 3.0, 72, 1.0, 0.80),   # C5
    # Bar 3 (C: C E G)
    (3, 0.0, 72, 1.5, 0.82),   # C5
    (3, 1.5, 76, 1.0, 0.86),   # E5
    (3, 2.5, 79, 1.5, 0.90),   # G5
]

for cycle_start in (8, 12):
    for b_off, beat, note, dur, _gain in motif_act2:
        lead.append([cycle_start + b_off, beat, note, dur])

# Act III (Bars 16-23): Full soaring climax melody (octave lift + expressive phrasing)
motif_act3 = [
    # Bar 0 (Dm: D F A)
    (0, 0.0, 81, 1.5, 0.95),   # A5
    (0, 1.5, 77, 1.0, 0.90),   # F5
    (0, 2.5, 74, 1.5, 0.92),   # D5
    # Bar 1 (Bb: Bb D F)
    (1, 0.0, 77, 1.5, 0.94),   # F5
    (1, 1.5, 74, 1.0, 0.88),   # D5
    (1, 2.5, 70, 1.5, 0.90),   # Bb4
    # Bar 2 (F: F A C)
    (2, 0.0, 77, 1.5, 0.94),   # F5
    (2, 1.5, 81, 1.0, 0.96),   # A5
    (2, 2.5, 84, 1.5, 0.98),   # C6
    # Bar 3 (C: C E G)
    (3, 0.0, 79, 1.5, 0.95),   # G5
    (3, 1.5, 76, 1.0, 0.88),   # E5
    (3, 2.5, 79, 1.5, 0.94),   # G5
]

for cycle_start in (16, 20):
    for b_off, beat, note, dur, _gain in motif_act3:
        lead.append([cycle_start + b_off, beat, note, dur])

# Free track: crystalline bell accents on Act III & IV (strictly chord tones)
bell_notes = [
    [16, 0.0, 86, 3.5],  # D6 (Dm)
    [18, 0.0, 84, 3.5],  # C6 (F)
    [20, 0.0, 86, 3.5],  # D6 (Dm)
    [22, 0.0, 89, 3.5],  # F6 (F)
    [24, 0.0, 81, 4.0],  # A5 (Dm)
    [26, 0.0, 77, 4.0],  # F5 (F)
]

spec = {
    "meta": {
        "title": "Astral Resonance (Pilot 1)",
        "style": "Melodic Trance / Progressive Electronic",
        "bpm": 126,
        "bars": 32,
        "seed": 42,
        "loop": False,
        "swing": 0.02,
    },
    "harmony": {
        "root": "D",
        "scale": "natural_minor",
        "policy": "guided",
        "limits": {
            "max_outside_scale_rate": 0.0,
            "max_outside_chord_rate": 0.2,
            "max_strong_beat_outside_chord_rate": 0.05,
            "max_leap_semitones": 12,
            "max_outside_chord_run": 1,
        },
    },
    "instruments": {
        "drums": {
            "preset": "punch_kit_electronic",
            "style": "none",
        },
        "bass": {
            "preset": "big_saw_bass",
            "gain": 0.42,
        },
        "pad": {
            "preset": "warm_supersaw_pad",
            "gain": 0.34,
            "chorus_voices": 4,
            "lfo_to_cutoff": 500.0,
            "lfo_rate_beats": 4.0,
        },
        "arp": {
            "preset": "drop_saw_pluck",
            "enabled": True,
            "gain": 0.24,
        },
        "lead": {
            "preset": "wide_saw_lead",
            "gain": 0.78,
            "reverb_mix": 0.0,
            "presence_hz": 1600.0,
            "presence_gain": 1.6,
            "presence_q": 1.0,
        },
    },
    "sections": [
        {
            "name": "I · VOID SIGNAL (Intro)",
            "start_bar": 0,
            "end_bar": 4,
            "drums": "none",
            "bass": "none",
            "arp_gain": 0.25,
        },
        {
            "name": "I · VOID SIGNAL (Pulse)",
            "start_bar": 4,
            "end_bar": 8,
            "drums": "half_kick",
            "bass": "sub_pad",
            "arp_gain": 0.55,
        },
        {
            "name": "II · KINETIC ASCENT",
            "start_bar": 8,
            "end_bar": 16,
            "drums": "four_on_the_floor",
            "hats_16th": False,
            "bass": "analog_lead",
            "arp_gain": 0.85,
            "lead_gain": 0.85,
        },
        {
            "name": "III · ASTRAL RESONANCE",
            "start_bar": 16,
            "end_bar": 24,
            "drums": "four_on_the_floor",
            "open_hat": True,
            "hats_16th": True,
            "bass": "analog_lead",
            "arp_gain": 0.95,
            "lead_gain": 1.05,
        },
        {
            "name": "IV · HORIZON DRIFT",
            "start_bar": 24,
            "end_bar": 32,
            "drums": "half_kick",
            "bass": "sub_pad",
            "arp_gain": 0.35,
            "lead_gain": 0.0,
        },
    ],
    "fx": {
        "impacts": [8, 16, 24],
        "risers": [7, 15],
        "snare_rolls": [15],
        "breath_bars": [15],
        "final_kicks": [28],
        "fade_out_bar": 28,
        "fade_out_rate": 0.55,
        "events": [
            {"bar": 7, "beat": 0.0, "voice": "riser", "name": "ascend_riser", "dur_beats": 4.0, "gain": 0.35},
            {"bar": 8, "beat": 0.0, "voice": "impact", "name": "kinetic_drop", "gain": 0.55},
            {"bar": 15, "beat": 0.0, "voice": "riser", "name": "climax_riser", "dur_beats": 4.0, "gain": 0.42},
            {"bar": 16, "beat": 0.0, "voice": "impact", "name": "astral_climax", "gain": 0.65},
            {"bar": 24, "beat": 0.0, "voice": "sub_drop", "name": "horizon_drop", "gain": 0.45},
            {"bar": 28, "beat": 0.0, "voice": "bell", "name": "final_chime", "notes": [74, 81, 86], "dur_beats": 7.0, "gain": 0.22, "post_fade": True},
        ],
    },
    "patterns": {
        "chords": chords,
        "bass": bass_pattern,
        "arp": arp_pattern,
        "lead": lead,
    },
    "tracks": [
        {
            "name": "astral_bells",
            "synth": "bell",
            "gain": 0.18,
            "pan": 0.15,
            "reverb_send": 0.65,
            "delay_send": 0.35,
            "duck": 0.25,
            "gm_program": 14,
            "notes": bell_notes,
        }
    ],
    "dsp": {
        "pad_cutoff_points": [
            [0.0, 500.0],
            [0.25, 1600.0],
            [0.5, 2800.0],
            [0.75, 3600.0],
            [1.0, 600.0],
        ],
        "arp_cutoff_points": [
            [0.0, 700.0],
            [0.25, 1800.0],
            [0.5, 3800.0],
            [0.75, 4400.0],
            [1.0, 1000.0],
        ],
        "sidechain_depth": 0.60,
        "sidechain_release": 9.0,
        "delay_beats": 0.75,
        "delay_fb": 0.35,
        "delay_damp_hz": 2600.0,
        "delay_hp_hz": 220.0,
        "reverb_length_s": 2.4,
        "reverb_rt60": 2.0,
        "reverb_mix": 0.40,
        "mid_side_mono_hz": 125.0,
        "mid_side_width": 1.25,
        "drive": 1.18,
        "peak": 0.72,
        "glue": 0.32,
        "ott_mix": 0.10,
    },
}

OUT_PATH.write_text(json.dumps(spec, indent=2) + "\n", encoding="utf-8")
print(f"Wrote {OUT_PATH}")
