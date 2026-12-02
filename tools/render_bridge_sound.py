#!/usr/bin/env python3
"""Render the original river and weapon sounds for Shu's stone bridge."""

import json
import wave
from hashlib import sha256
from math import exp, pi, sin
from pathlib import Path
from random import Random
from struct import pack

from render_formation_sfx import RATE, tone


ROOT = Path(__file__).resolve().parents[1]
CUES = {
    "stone-step": (0.102, 0.52, "Boot heel and a short slip of stone grit"),
    "saber": (0.131, 0.57, "Light curved blade cutting across the air"),
    "club": (0.146, 0.58, "Low rush from the raised wooden club"),
    "wicker": (0.184, 0.72, "Club contact followed by shaking wicker and strap"),
    "spill": (0.283, 0.75, "Wicker and the small cargo that falls on the bridge"),
    "river": (7.6, 0.62, "Seamless low current below the bridge"),
}


def struck_wicker(time, low, mid, grit):
    body = (0.68 * tone(144, time) + 0.25 * tone(271, time) + 0.58 * low) * exp(-41 * time)
    rim = (0.44 * tone(530, time) + 0.43 * mid) * exp(-100 * time)
    fiber = 0.33 * (mid + 0.40 * grit) * exp(-23 * time) * (0.6 + 0.4 * tone(29, time))
    return body + rim + fiber


def event_sample(cue, time, progress, low, mid, grit):
    if cue == "stone-step":
        heel = (0.50 * tone(128, time) + low) * exp(-72 * time)
        grit_fall = (0.55 * mid + 0.28 * grit) * exp(-34 * abs(time - 0.022))
        return heel + grit_fall
    if cue == "saber":
        attack = sin(pi * progress**0.76) ** 3
        return attack * (0.80 * mid + 0.22 * grit + 0.035 * tone(2230 - 7800 * time, time))
    if cue == "club":
        attack = sin(pi * progress**0.53) ** 2
        return attack * (0.95 * low + 0.16 * mid + 0.045 * tone(177 - 510 * time, time))
    impact = struck_wicker(time, low, mid, grit)
    if cue == "spill":
        for delay, frequency, volume in ((0.037, 840, 0.44), (0.069, 470, 0.59), (0.116, 268, 0.50), (0.158, 172, 0.32)):
            age = time - delay
            if age > 0:
                impact += volume * (0.6 * tone(frequency, age) + mid + 0.32 * grit) * min(1, age * 880) * exp(-47 * age)
    return impact


def render_event(cue, seconds):
    noise = Random(cue)
    low = mid = 0.0
    for index in range(round(RATE * seconds)):
        value = noise.uniform(-1, 1)
        low += 0.039 * (value - low)
        mid += 0.245 * (value - mid)
        time = index / RATE
        fade = min(1.0, time / 0.0025, (seconds - time) / 0.013)
        yield fade * event_sample(cue, time, time / seconds, low, mid - low, value - mid)


def render_river(seconds):
    frames = round(RATE * seconds)
    noise = Random("stone-bridge-current")
    source = [noise.uniform(-1, 1) for _ in range(frames)]
    low = middle = upper = 0.0
    # Warm the three filters with the same complete period before writing.
    for cursor in range(2 * frames):
        frame = cursor % frames
        value = source[frame]
        low += 0.0054 * (value - low)
        middle += 0.048 * (value - middle)
        upper += 0.16 * (value - upper)
        phase = frame / frames
        swell = 0.78 + 0.13 * tone(5, phase) + 0.08 * tone(8, phase)
        if cursor >= frames:
            yield swell * (0.78 * low + 0.25 * (middle - low) + 0.10 * (upper - middle))


def main():
    directory = ROOT / "assets/audio/bridge"
    directory.mkdir(parents=True, exist_ok=True)
    assets = {}
    for cue, (seconds, peak, description) in CUES.items():
        path = directory / f"{cue}.wav"
        samples = list(render_river(seconds) if cue == "river" else render_event(cue, seconds))
        scale = peak * 32767 / max(abs(value) for value in samples)
        with wave.open(str(path), "wb") as target:
            target.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
            target.writeframes(pack(f"<{len(samples)}h", *(round(value * scale) for value in samples)))
        assets[path.name] = {"description": description, "seconds": seconds, "sha256": sha256(path.read_bytes()).hexdigest()}
    provenance = {
        "author": "Shu project with Codex",
        "license": "Original Shu project effects, synthesized without external audio samples",
        "generator": "tools/render_bridge_sound.py",
        "oscillator_source": "tools/render_formation_sfx.py",
        "version": "0.4.159",
        "format": "32 kHz, mono, signed 16-bit PCM",
        "assets": assets,
    }
    (directory / "source.json").write_text(json.dumps(provenance, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
