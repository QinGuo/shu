#!/usr/bin/env python3
"""Render the original, short effects used on Shu's sword court."""

from hashlib import sha256
from math import exp, pi, sin
from pathlib import Path
from random import Random
from struct import pack
import json
import wave


RATE = 32000
ROOT = Path(__file__).resolve().parents[1]
DESTINATION = ROOT / "assets/audio/formation"
CUES = {
    "step": (0.091, 0.44, "Boot landing on the stone court"),
    "swing": (0.119, 0.48, "A short sweep of air"),
    "thrust": (0.112, 0.44, "A narrow thrust"),
    "arrow": (0.121, 0.42, "The release and flight of the training bolt"),
    "contact": (0.104, 0.61, "A dull blade contact during practice"),
    "guard": (0.138, 0.58, "Blade caught on a guard"),
    "wood": (0.122, 0.65, "Blade striking a wooden figure or gate"),
    "break": (0.226, 0.74, "The gate snapping and dropping onto stone"),
}


def tone(frequency, time):
    return sin(2 * pi * frequency * time)


def knock(time, slow_noise, broad_noise):
    return (
        0.42 * tone(255, time) * exp(-31 * time)
        + 0.28 * tone(493, time) * exp(-53 * time)
        + 0.19 * slow_noise * exp(-55 * time)
        + 0.21 * broad_noise * exp(-112 * time)
    )


def sample(cue, time, phase, slow_noise, broad_noise, hiss):
    if cue == "step":
        return (0.76 * slow_noise + 0.24 * broad_noise + 0.16 * tone(109, time)) * exp(-46 * time)
    if cue == "swing":
        return (0.72 * broad_noise + 0.28 * slow_noise) * sin(phase * pi) ** 2
    if cue == "thrust":
        return (0.60 * broad_noise + 0.40 * hiss) * sin(phase**0.63 * pi) ** 3
    if cue == "arrow":
        release = 0.55 * tone(656, time) * exp(-55 * time)
        return release + (0.23 * tone(1730 - 6100 * time, time) + 0.44 * hiss) * exp(-28 * time)
    if cue == "contact":
        weight = (0.32 * tone(165, time) + 0.65 * slow_noise) * exp(-49 * time)
        scrape = (0.35 * tone(859, time) + 0.23 * broad_noise) * exp(-102 * time)
        return weight + scrape
    if cue == "guard":
        return (0.48 * tone(1013, time) + 0.28 * tone(1499, time)) * exp(-30 * time) + 0.24 * hiss * exp(-97 * time)
    if cue == "wood":
        return knock(time, slow_noise, broad_noise)
    hit = knock(time, slow_noise, broad_noise)
    for delay, amount, frequency in ((0.033, 0.52, 580), (0.083, 0.48, 181), (0.135, 0.25, 113)):
        onset = time - delay
        if onset > 0:
            hit += amount * (0.64 * tone(frequency, onset) + 0.56 * broad_noise) * min(onset * 620, 1) * exp(-56 * onset)
    return hit


def render(cue, duration, peak):
    noise = Random(cue)
    low = mid = 0.0
    output = []
    frames = round(RATE * duration)
    for index in range(frames):
        value = noise.uniform(-1, 1)
        low += 0.043 * (value - low)
        mid += 0.23 * (value - mid)
        time = index / RATE
        envelope = max(0.0, min(1.0, time / 0.003, (duration - time) / 0.013))
        output.append(sample(cue, time, time / duration, low, mid - low, value - mid) * envelope)
    scale = peak * 32767 / max(abs(value) for value in output)
    return pack(f"<{len(output)}h", *(round(value * scale) for value in output))


def main():
    DESTINATION.mkdir(parents=True, exist_ok=True)
    assets = {}
    for cue, (duration, peak, description) in CUES.items():
        file = DESTINATION / f"{cue}.wav"
        with wave.open(str(file), "wb") as target:
            target.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
            target.writeframes(render(cue, duration, peak))
        assets[file.name] = {
            "description": description,
            "seconds": duration,
            "sha256": sha256(file.read_bytes()).hexdigest(),
        }
    provenance = {
        "author": "Shu project with Codex",
        "license": "Original Shu project effects, generated from the included source",
        "generator": "tools/render_formation_sfx.py",
        "version": "0.4.65",
        "format": "32 kHz, mono, signed 16-bit PCM",
        "assets": assets,
    }
    (DESTINATION / "source.json").write_text(json.dumps(provenance, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
