#!/usr/bin/env python3
"""Mastered 48kHz Streaming Guofeng OST (with Vertical Stems) & Layered Round-Robin Combat Foley Builder.

Outputs under .local/audio_stream/ (copied to web/audio_stream/ by build_chapter1_web.py -> index.pck +0 KB):
  - music/*.ogg   : 48kHz stereo mastered Guofeng leitmotif compositions (32-42s seamless A-B-A' loops)
                    plus phase-locked vertical intensity stems (*_intense.ogg / *_p2.ogg).
  - foley/*.ogg   : 48kHz mono/stereo layered combat Foley (3 round-robin variants per flagship cue),
                    blending real repository acoustic recordings (assets/audio/ink_practice, bridge,
                    formation, street_opera, chengdu_walk) with modal steel resonance & sub-bass punch.
  - manifest.json : Deterministic lookup manifest for WuxiaMusicDirector and WuxiaCombatAudio.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import subprocess
import sys
import tempfile
import wave
from pathlib import Path
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sf2_acoustic_engine import ErhuMultisampleBank, SF2Bank, ensure_acoustic_sources

ROOT = Path(__file__).resolve().parents[1]
OUT_ROOT = ROOT / ".local" / "audio_stream"
MUSIC_DIR = OUT_ROOT / "music"
FOLEY_DIR = OUT_ROOT / "foley"
FFMPEG = "/usr/bin/ffmpeg"
SR = 48000

_SF2: SF2Bank | None = None
_ERHU: ErhuMultisampleBank | None = None
_GONG_REC: np.ndarray | None = None
_SHADOW_GONG_REC: np.ndarray | None = None
_ACOUSTIC_MODE: str = "procedural_fallback"

# D-major / B-minor pentatonic across 4 octaves:
# 0..4: D2..B2 | 5..9: D3..B3 | 10..14: D4..B4 | 15..19: D5..B5 | 20..22: D6..F#6
PENTA_D = [
    73.42, 82.41, 92.50, 110.00, 123.47,
    146.83, 164.81, 185.00, 220.00, 246.94,
    293.66, 329.63, 369.99, 440.00, 493.88,
    587.33, 659.25, 739.99, 880.00, 987.77,
    1174.66, 1318.51, 1479.98,
]

# Dramatic D-minor / Qing-Shang hexatonic flavor for boss / tension themes
PENTA_DM = [
    73.42, 82.41, 87.31, 110.00, 130.81,
    146.83, 164.81, 174.61, 220.00, 261.63,
    293.66, 329.63, 349.23, 440.00, 523.25,
    587.33, 659.25, 698.46, 880.00, 1046.50,
    1174.66, 1318.51, 1396.91,
]


def load_audio_mono(rel_path: str, sr: int = SR) -> np.ndarray | None:
    p = ROOT / rel_path
    if not p.is_file():
        return None
    cmd = [
        FFMPEG, "-v", "error", "-i", str(p),
        "-ac", "1", "-ar", str(sr), "-f", "f32le", "pipe:1",
    ]
    proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if proc.returncode != 0 or not proc.stdout:
        return None
    arr = np.frombuffer(proc.stdout, dtype=np.float32).copy()
    pk = float(np.max(np.abs(arr))) if arr.size else 0.0
    if pk > 1e-5:
        arr /= pk
    return arr


def fft_bandpass(x: np.ndarray, lo_hz: float, hi_hz: float, sr: int = SR) -> np.ndarray:
    n = x.size
    if n < 8:
        return x
    freqs = np.fft.rfftfreq(n, 1.0 / sr)
    spec = np.fft.rfft(x)
    mask = np.ones_like(freqs)
    if lo_hz > 0.0:
        mask *= 1.0 / (1.0 + (lo_hz / np.maximum(freqs, 1e-3)) ** 4)
    if hi_hz > 0.0 and hi_hz < sr * 0.49:
        mask *= 1.0 / (1.0 + (freqs / hi_hz) ** 4)
    return np.fft.irfft(spec * mask, n=n).astype(np.float32)


def make_hall_ir(rt60: float = 1.65, predelay_ms: float = 18.0, damp: float = 0.55, seed: int = 77) -> tuple[np.ndarray, np.ndarray]:
    rng = np.random.default_rng(seed)
    n = int(SR * rt60)
    t = np.arange(n, dtype=np.float32) / SR
    decay = np.exp(-6.907 * t / max(0.25, rt60))
    ir_l = rng.standard_normal(n).astype(np.float32) * decay
    ir_r = rng.standard_normal(n).astype(np.float32) * decay
    # Early reflections (wooden mountain corridor / hall geometry)
    for ms, g_l, g_r in [(11.0, 0.52, 0.34), (17.5, 0.30, 0.48), (27.0, 0.38, 0.28), (39.0, 0.22, 0.35), (54.0, 0.18, 0.22)]:
        idx = int(ms * 0.001 * SR)
        if idx < n:
            ir_l[idx] += g_l
            ir_r[idx] += g_r
    ir_l = fft_bandpass(ir_l, 95.0, 6200.0 * (1.2 - 0.5 * damp))
    ir_r = fft_bandpass(ir_r, 95.0, 6200.0 * (1.2 - 0.5 * damp))
    pd = int(predelay_ms * 0.001 * SR)
    if pd > 0:
        ir_l = np.concatenate([np.zeros(pd, dtype=np.float32), ir_l[:-pd]])
        ir_r = np.concatenate([np.zeros(pd, dtype=np.float32), ir_r[:-pd]])
    norm = max(1e-5, float(np.sqrt(np.sum(ir_l ** 2) + np.sum(ir_r ** 2))) * 0.65)
    return ir_l / norm, ir_r / norm


def convolve_stereo_circular(buf_l: np.ndarray, buf_r: np.ndarray, ir_l: np.ndarray, ir_r: np.ndarray, wet: float) -> tuple[np.ndarray, np.ndarray]:
    """Circular FFT convolution so reverb tails wrap seamlessly across the loop boundary."""
    n = buf_l.size
    pad_ir_l = np.zeros(n, dtype=np.float32)
    pad_ir_r = np.zeros(n, dtype=np.float32)
    m = min(n, ir_l.size)
    pad_ir_l[:m] = ir_l[:m]
    pad_ir_r[:m] = ir_r[:m]
    wl = np.fft.irfft(np.fft.rfft(buf_l) * np.fft.rfft(pad_ir_l), n=n).astype(np.float32)
    wr = np.fft.irfft(np.fft.rfft(buf_r) * np.fft.rfft(pad_ir_r), n=n).astype(np.float32)
    # Cross-blend 18% hall crossfeed for natural stereo acoustic space
    out_l = buf_l * (1.0 - wet * 0.45) + (wl * 0.82 + wr * 0.18) * wet
    out_r = buf_r * (1.0 - wet * 0.45) + (wr * 0.82 + wl * 0.18) * wet
    return out_l, out_r


def add_circular(buf_l: np.ndarray, buf_r: np.ndarray, sig: np.ndarray, start: int, pan: float, gain: float) -> None:
    n = buf_l.size
    m = sig.size
    if m == 0 or n == 0:
        return
    # Constant-power pan (-1..+1)
    ang = (pan * 0.5 + 0.5) * (math.pi * 0.5)
    gl = math.cos(ang) * gain
    gr = math.sin(ang) * gain
    s0 = start % n
    end = s0 + m
    if end <= n:
        buf_l[s0:end] += sig * gl
        buf_r[s0:end] += sig * gr
    else:
        k = n - s0
        buf_l[s0:] += sig[:k] * gl
        buf_r[s0:] += sig[:k] * gr
        rem = m - k
        if rem <= n:
            buf_l[:rem] += sig[k:] * gl
            buf_r[:rem] += sig[k:] * gr
        else:
            buf_l[:] += sig[k:k + n] * gl
            buf_r[:] += sig[k:k + n] * gr


def init_acoustic_engines(allow_download: bool = True) -> str:
    """Load verified MIT MuseScore_General.sf2 + CC0 aliexpress-erhu multisample banks."""
    global _SF2, _ERHU, _GONG_REC, _SHADOW_GONG_REC, _ACOUSTIC_MODE
    _GONG_REC = load_audio_mono("assets/audio/street_opera/gong.wav")
    _SHADOW_GONG_REC = load_audio_mono("assets/audio/chengdu_walk/shadow_gong.wav")
    sf2_path, erhu_dir = ensure_acoustic_sources(auto_download=allow_download)
    parts: list[str] = []
    if sf2_path is not None:
        _SF2 = SF2Bank(sf2_path)
        parts.append("sf2_musescore_general_mit")
    if erhu_dir is not None:
        _ERHU = ErhuMultisampleBank(erhu_dir)
        parts.append("aliexpress_erhu_cc0")
    _ACOUSTIC_MODE = "+".join(parts) if parts else "procedural_fallback"
    print(f"[audio_stream] Acoustic instrument engine: {_ACOUSTIC_MODE}")
    return _ACOUSTIC_MODE


def _align_mix(a: np.ndarray, b: np.ndarray, ga: float, gb: float) -> np.ndarray:
    n = max(a.size, b.size)
    out = np.zeros(n, dtype=np.float32)
    out[:a.size] += a * ga
    out[:b.size] += b * gb
    return out


# --- Acoustic Multisample + Physical-Modeling Chinese Instrument Renderers (48kHz) ---

def synth_guqin(freq: float, dur: float, vel: float = 0.85, slide_semi: float = 0.0, harmonic_flag: bool = False, rng: np.random.Generator | None = None) -> np.ndarray:
    """Acoustic Guqin/Guzheng: real Koto (0:107) + Orchestral Harp (0:46) + Taisho Koto (8:107) with 绰/注 slide."""
    if _SF2 is not None:
        if harmonic_flag:
            h_harp = _SF2.render_note(0, 46, freq * 2.0, dur, vel * 0.78, slide_semi=0.0, vib_depth=0.0, attack_override=0.004, release_override=0.45)
            h_tk = _SF2.render_note(8, 107, freq * 2.0, dur * 0.85, vel * 0.36, slide_semi=0.0, vib_depth=0.0, attack_override=0.004, release_override=0.35)
            return _align_mix(h_harp, h_tk, 0.82, 0.42)
        koto = _SF2.render_note(0, 107, freq, dur, vel, slide_semi=slide_semi, vib_depth=0.0032, vib_rate=4.8, vib_delay=0.18, attack_override=0.003, release_override=0.42)
        harp = _SF2.render_note(0, 46, freq, dur, vel, slide_semi=slide_semi * 0.5, vib_depth=0.0, attack_override=0.006, release_override=0.50)
        # Warm low-mid silk-and-cedar blend
        sig = _align_mix(koto, harp, 0.76, 0.44)
        return fft_bandpass(sig, 65.0, 9200.0)
    rng = rng or np.random.default_rng(1)
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float32) / SR
    slide_ratio = 2.0 ** (slide_semi / 12.0)
    slide_env = np.exp(-t * 9.5)
    vib = 1.0 + 0.0042 * np.sin(2.0 * np.pi * 4.8 * t) * np.clip((t - 0.14) * 3.5, 0.0, 1.0) * np.exp(-t * 0.6)
    f_inst = freq * (1.0 + (slide_ratio - 1.0) * slide_env) * vib
    phase = np.cumsum(2.0 * np.pi * f_inst / SR)

    sig = np.zeros(n, dtype=np.float32)
    if harmonic_flag:
        for h, amp, dec in [(2.0, 0.72, 1.5), (4.0, 0.22, 3.2), (6.0, 0.07, 5.5)]:
            sig += amp * np.sin(phase * h) * np.exp(-t * dec)
    else:
        harmonics = [
            (1.0, 0.56, 1.15), (2.0, 0.34, 1.85), (3.0, 0.20, 2.75),
            (4.0, 0.12, 3.90), (5.0, 0.065, 5.40), (6.0, 0.035, 7.20), (7.0, 0.020, 9.50),
        ]
        for h, amp, dec in harmonics:
            b_inharm = 1.0 + 0.00018 * (h * h)
            sig += amp * np.sin(phase * h * b_inharm) * np.exp(-t * dec)
        nail = fft_bandpass(rng.standard_normal(n).astype(np.float32), 900.0, 4600.0) * np.exp(-t * 95.0) * 0.26
        body_thump = np.sin(2.0 * np.pi * 195.0 * t) * np.exp(-t * 32.0) * 0.18
        sig += nail + body_thump

    atk = 1.0 - np.exp(-t * 320.0)
    rel = np.clip((dur - t) / 0.08, 0.0, 1.0)
    return (sig * atk * rel * vel).astype(np.float32)


def synth_pipa(freq: float, dur: float, vel: float = 0.8, tremolo: bool = False, rng: np.random.Generator | None = None) -> np.ndarray:
    """Acoustic Pipa pluck or 轮指 tremolo using real Shamisen (0:106) + Taisho Koto (8:107) multisamples."""
    rng = rng or np.random.default_rng(2)
    n = int(SR * dur)
    if tremolo and dur > 0.22:
        out = np.zeros(n + int(0.18 * SR), dtype=np.float32)
        step = int(SR * 0.072)
        pos = 0
        idx = 0
        while pos < n - int(SR * 0.04):
            sub_dur = min(0.16, max(0.06, (n - pos) / SR))
            v_sub = vel * (0.74 + 0.26 * math.sin(idx * 0.9)) * (0.68 + 0.32 * (pos / max(1, n)))
            pl = synth_pipa(freq, sub_dur, v_sub, False, rng)
            k = min(pl.size, out.size - pos)
            out[pos:pos + k] += pl[:k]
            pos += int(step * (0.94 + 0.12 * rng.random()))
            idx += 1
        return out
    if _SF2 is not None:
        shami = _SF2.render_note(0, 106, freq, max(0.12, dur), vel, attack_override=0.002, release_override=0.16)
        tk = _SF2.render_note(8, 107, freq, max(0.12, dur * 0.85), vel * 0.55, attack_override=0.002, release_override=0.14)
        sig = _align_mix(shami, tk, 0.84, 0.36)
        return fft_bandpass(sig, 140.0, 10500.0)
    t = np.arange(n, dtype=np.float32) / SR
    phase = 2.0 * np.pi * freq * t
    sig = (
        0.44 * np.sin(phase) * np.exp(-t * 5.2)
        + 0.34 * np.sin(phase * 2.001) * np.exp(-t * 6.8)
        + 0.22 * np.sin(phase * 3.004) * np.exp(-t * 9.5)
        + 0.14 * np.sin(phase * 4.009) * np.exp(-t * 13.0)
        + 0.08 * np.sin(phase * 5.015) * np.exp(-t * 18.0)
    )
    pick = fft_bandpass(rng.standard_normal(n).astype(np.float32), 1800.0, 6800.0) * np.exp(-t * 185.0) * 0.34
    wood = np.sin(2.0 * np.pi * 380.0 * t) * np.exp(-t * 48.0) * 0.14
    atk = 1.0 - np.exp(-t * 650.0)
    rel = np.clip((dur - t) / 0.04, 0.0, 1.0)
    return ((sig + pick + wood) * atk * rel * vel).astype(np.float32)


def synth_xiao_dizi(freq: float, dur: float, vel: float = 0.75, bright: bool = False, grace_semi: float = 0.0, rng: np.random.Generator | None = None) -> np.ndarray:
    """Acoustic Dongxiao (real Shakuhachi 0:77) or Dizi (real Concert Flute 0:73 + Pan Flute 0:75)."""
    if _SF2 is not None:
        if bright:
            fl = _SF2.render_note(0, 73, freq, dur, vel, slide_semi=grace_semi, vib_depth=0.0068, vib_rate=5.7, vib_delay=0.14, attack_override=0.045, release_override=0.18)
            pan = _SF2.render_note(0, 75, freq, dur, vel * 0.72, slide_semi=grace_semi, vib_depth=0.0068, vib_rate=5.7, vib_delay=0.14, attack_override=0.045, release_override=0.18)
            sig = _align_mix(fl, pan, 0.72, 0.42)
            # Subtle traditional Dizi breath arch shaping
            t = np.arange(sig.size, dtype=np.float32) / SR
            arch = 0.72 + 0.28 * np.sin(np.clip(t / max(0.08, dur), 0.0, 1.0) * np.pi)
            return fft_bandpass(sig * arch, 220.0, 11500.0)
        else:
            shaku = _SF2.render_note(0, 77, freq, dur, vel, slide_semi=grace_semi, vib_depth=0.0052, vib_rate=4.9, vib_delay=0.18, attack_override=0.085, release_override=0.24)
            t = np.arange(shaku.size, dtype=np.float32) / SR
            arch = 0.68 + 0.32 * np.sin(np.clip(t / max(0.08, dur), 0.0, 1.0) * np.pi)
            return fft_bandpass(shaku * arch, 160.0, 7800.0)
    rng = rng or np.random.default_rng(3)
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float32) / SR
    arch = np.sin(np.clip(t / max(0.05, dur), 0.0, 1.0) * np.pi) ** 0.45
    atk = np.clip(t / (0.055 if bright else 0.11), 0.0, 1.0) ** 1.3
    rel = np.clip((dur - t) / 0.14, 0.0, 1.0)
    env = (0.35 + 0.65 * arch) * atk * rel

    grace_r = 2.0 ** (grace_semi / 12.0)
    grace_env = np.exp(-t * 24.0)
    vib_depth = 0.0085 if bright else 0.0065
    vib_rate = 5.6 if bright else 4.9
    vib = 1.0 + vib_depth * np.sin(2.0 * np.pi * vib_rate * t) * np.clip((t - 0.16) * 2.8, 0.0, 1.0)
    f_inst = freq * (1.0 + (grace_r - 1.0) * grace_env) * vib
    phase = np.cumsum(2.0 * np.pi * f_inst / SR)

    if bright:
        tone = 0.58 * np.sin(phase) + 0.28 * np.sin(phase * 2.0) + 0.14 * np.sin(phase * 3.0) + 0.06 * np.sin(phase * 4.0) + 0.03 * np.sin(phase * 5.0)
        breath_lo, breath_hi, breath_g = 1400.0, 6400.0, 0.16
    else:
        tone = 0.74 * np.sin(phase) + 0.17 * np.sin(phase * 2.0) + 0.06 * np.sin(phase * 3.0)
        breath_lo, breath_hi, breath_g = 750.0, 3800.0, 0.22

    air = fft_bandpass(rng.standard_normal(n).astype(np.float32), breath_lo, breath_hi)
    chiff = air * np.exp(-t * 16.0) * 0.25 + air * breath_g * env
    return ((tone * env + chiff) * vel * 0.72).astype(np.float32)


def synth_erhu(freq: float, dur: float, vel: float = 0.75, slide_semi: float = -1.5, rng: np.random.Generator | None = None) -> np.ndarray:
    """Real close-miked CC0 Erhu multisample (sfzinstruments/aliexpress-erhu), F0-calibrated to concert pitch."""
    if _ERHU is not None:
        # Keep Erhu in its sweet singing register [290 Hz .. 1180 Hz]
        f_play = freq
        while f_play < 275.0:
            f_play *= 2.0
        while f_play > 1250.0:
            f_play *= 0.5
        sig = _ERHU.render_note(f_play, dur, vel, slide_semi=slide_semi * 0.75)
        return fft_bandpass(sig, 220.0, 8600.0)
    rng = rng or np.random.default_rng(4)
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float32) / SR
    atk = np.clip(t / 0.10, 0.0, 1.0) ** 1.4
    rel = np.clip((dur - t) / 0.14, 0.0, 1.0)
    swell = 0.55 + 0.45 * np.sin(np.clip(t / max(0.05, dur), 0.0, 1.0) * np.pi)
    env = atk * rel * swell
    slide_r = 2.0 ** (slide_semi / 12.0)
    vib = 1.0 + 0.0115 * np.sin(2.0 * np.pi * 5.8 * t) * np.clip((t - 0.14) * 3.2, 0.0, 1.0)
    f_inst = freq * (1.0 + (slide_r - 1.0) * np.exp(-t * 12.0)) * vib
    phase = np.cumsum(2.0 * np.pi * f_inst / SR)
    raw = np.zeros(n, dtype=np.float32)
    for k in range(1, 10):
        fk = freq * k
        fg = 1.0 + 1.35 * math.exp(-((fk - 880.0) / 360.0) ** 2) + 0.85 * math.exp(-((fk - 2200.0) / 620.0) ** 2)
        raw += (fg / (k ** 1.12)) * np.sin(phase * k)
    rosin = fft_bandpass(rng.standard_normal(n).astype(np.float32), 2000.0, 5600.0) * 0.075
    return ((raw * 0.34 + rosin) * env * vel).astype(np.float32)


def synth_drone_pad(freq: float, dur: float, vel: float = 0.25) -> np.ndarray:
    """Warm orchestral Cello (0:42) + Strings Slow (0:49) open-fifth bed."""
    if _SF2 is not None:
        cello_root = _SF2.render_note(0, 42, freq, dur, vel * 0.95, attack_override=0.45, release_override=0.65)
        str_fifth = _SF2.render_note(0, 49, freq * 1.5, dur, vel * 0.68, attack_override=0.55, release_override=0.65)
        str_oct = _SF2.render_note(0, 49, freq * 2.0, dur, vel * 0.42, attack_override=0.65, release_override=0.65)
        sig = _align_mix(_align_mix(cello_root, str_fifth, 0.72, 0.46), str_oct, 1.0, 0.32)
        return fft_bandpass(sig, 55.0, 3200.0)
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float32) / SR
    env = np.clip(t / 0.8, 0.0, 1.0) * np.clip((dur - t) / 0.9, 0.0, 1.0)
    f5 = freq * 1.5
    ph1 = 2.0 * np.pi * freq * t
    ph2 = 2.0 * np.pi * f5 * t
    sig = 0.55 * np.sin(ph1) + 0.22 * np.sin(ph1 * 2.0) + 0.30 * np.sin(ph2) + 0.10 * np.sin(ph2 * 2.0)
    lfo = 0.88 + 0.12 * np.sin(2.0 * np.pi * 0.22 * t)
    return (sig * env * lfo * vel).astype(np.float32)


def synth_war_drum(kind: str = "heavy", vel: float = 0.9, rng: np.random.Generator | None = None) -> np.ndarray:
    """Acoustic Taiko Drum (0:116) + Concert Bass Drum (8:116), Woodblock (0:115), Tubular/Church Bell (0/8:14), and real bronze gong."""
    rng = rng or np.random.default_rng(5)
    if _SF2 is not None:
        if kind == "heavy":
            taiko = _SF2.render_note(0, 116, 82.41, 0.75, vel, force_oneshot=True)
            cbd = _SF2.render_note(8, 116, 65.41, 0.85, vel * 0.85, force_oneshot=True)
            sig = _align_mix(taiko, cbd, 0.85, 0.62)
            return fft_bandpass(sig, 36.0, 4800.0)
        if kind == "rim":
            wb = _SF2.render_note(0, 115, 587.33 * (0.96 + 0.08 * rng.random()), 0.22, vel * 0.82, force_oneshot=True)
            return fft_bandpass(wb, 280.0, 7500.0)
        if kind == "bell":
            tb = _SF2.render_note(0, 14, 293.66, 2.8, vel * 0.78, attack_override=0.004, release_override=0.65)
            cb = _SF2.render_note(8, 14, 146.83, 3.0, vel * 0.48, attack_override=0.006, release_override=0.65)
            return fft_bandpass(_align_mix(tb, cb, 0.78, 0.45), 110.0, 6800.0)
        if kind == "gong":
            n = int(SR * 3.0)
            out = np.zeros(n, dtype=np.float32)
            if _SHADOW_GONG_REC is not None:
                k = min(n, _SHADOW_GONG_REC.size)
                out[:k] += _SHADOW_GONG_REC[:k] * 0.72
            if _GONG_REC is not None:
                k = min(n, _GONG_REC.size)
                out[:k] += _GONG_REC[:k] * 0.35
            cb = _SF2.render_note(8, 14, 73.42, 2.6, 0.45, attack_override=0.015, release_override=0.65)
            k2 = min(n, cb.size)
            out[:k2] += cb[:k2] * 0.42
            t = np.arange(n, dtype=np.float32) / SR
            out *= np.exp(-t * 0.85) * vel * 0.92
            return fft_bandpass(out, 65.0, 7500.0)
    if kind == "gong":
        dur = 3.2
        n = int(SR * dur)
        t = np.arange(n, dtype=np.float32) / SR
        modes = [(132.0, 0.48, 0.85), (197.0, 0.36, 1.1), (288.0, 0.28, 1.4), (412.0, 0.22, 1.9), (625.0, 0.16, 2.7), (945.0, 0.12, 3.8)]
        sig = np.zeros(n, dtype=np.float32)
        for f, a, d in modes:
            bloom = 1.0 - 0.38 * np.exp(-t * 5.0)
            sig += a * np.sin(2.0 * np.pi * f * t + 0.15 * np.sin(2.0 * np.pi * 3.1 * t)) * np.exp(-t * d) * bloom
        shimmer = fft_bandpass(rng.standard_normal(n).astype(np.float32), 1200.0, 5200.0) * np.exp(-t * 3.2) * 0.18
        return ((sig + shimmer) * (1.0 - np.exp(-t * 140.0)) * vel * 0.65).astype(np.float32)
    if kind == "bell":
        dur = 2.8
        n = int(SR * dur)
        t = np.arange(n, dtype=np.float32) / SR
        sig = (
            0.55 * np.sin(2.0 * np.pi * 293.66 * t) * np.exp(-t * 1.1)
            + 0.32 * np.sin(2.0 * np.pi * 587.33 * t) * np.exp(-t * 1.8)
            + 0.18 * np.sin(2.0 * np.pi * 881.5 * t) * np.exp(-t * 2.9)
            + 0.10 * np.sin(2.0 * np.pi * 1405.0 * t) * np.exp(-t * 4.5)
        )
        return (sig * (1.0 - np.exp(-t * 420.0)) * vel * 0.55).astype(np.float32)
    if kind == "rim":
        dur = 0.18
        n = int(SR * dur)
        t = np.arange(n, dtype=np.float32) / SR
        sig = (0.55 * np.sin(2.0 * np.pi * 620.0 * t) + 0.45 * np.sin(2.0 * np.pi * 985.0 * t)) * np.exp(-t * 42.0)
        snap = fft_bandpass(rng.standard_normal(n).astype(np.float32), 1600.0, 5400.0) * np.exp(-t * 130.0) * 0.45
        return ((sig + snap) * vel * 0.65).astype(np.float32)
    dur = 0.62
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float32) / SR
    f_drop = 52.0 + 96.0 * np.exp(-t * 24.0)
    ph = np.cumsum(2.0 * np.pi * f_drop / SR)
    skin = np.sin(ph) * np.exp(-t * 6.8) * 0.90 + 0.25 * np.sin(ph * 1.59) * np.exp(-t * 14.0)
    slap = fft_bandpass(rng.standard_normal(n).astype(np.float32), 240.0, 2600.0) * np.exp(-t * 58.0) * 0.36
    return ((skin + slap) * (1.0 - np.exp(-t * 480.0)) * vel).astype(np.float32)


def master_eq_stereo(buf_l: np.ndarray, buf_r: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Gentle acoustic concert mastering EQ: clean sub-34Hz rumble, warm 220Hz wood body, silky 6.5kHz air."""
    n = buf_l.size
    if n < 64:
        return buf_l, buf_r
    freqs = np.fft.rfftfreq(n, 1.0 / SR)
    hp = 1.0 / (1.0 + (34.0 / np.maximum(freqs, 1.0)) ** 4)
    warm = 1.0 + 0.12 * np.exp(-((freqs - 220.0) / 140.0) ** 2)
    presence_tame = 1.0 - 0.10 * np.exp(-((freqs - 2900.0) / 950.0) ** 2)
    air = 1.0 + 0.10 * np.exp(-((freqs - 7200.0) / 2800.0) ** 2)
    curve = (hp * warm * presence_tame * air).astype(np.float32)
    out_l = np.fft.irfft(np.fft.rfft(buf_l) * curve, n=n).astype(np.float32)
    out_r = np.fft.irfft(np.fft.rfft(buf_r) * curve, n=n).astype(np.float32)
    return out_l, out_r


def master_and_encode_ogg(buf_l: np.ndarray, buf_r: np.ndarray | None, out_path: Path, target_rms: float = 0.12, q: float = 5.0) -> dict:
    """Soft-clip master limiter + RMS normalization + Ogg Vorbis 48kHz encode."""
    out_path.parent.mkdir(parents=True, exist_ok=True)
    if buf_r is None:
        rms = float(np.sqrt(np.mean(buf_l ** 2))) + 1e-7
        x = buf_l * min(4.0, target_rms / rms)
        x = np.tanh(x * 1.15) * 0.88
        pcm = np.clip(x * 32767.0, -32768, 32767).astype(np.int16)
        ch = 1
        dur = buf_l.size / SR
    else:
        rms = float(np.sqrt(0.5 * (np.mean(buf_l ** 2) + np.mean(buf_r ** 2)))) + 1e-7
        gain = min(4.5, target_rms / rms)
        xl = np.tanh(buf_l * gain * 1.12) * 0.88
        xr = np.tanh(buf_r * gain * 1.12) * 0.88
        pcm = np.empty(xl.size * 2, dtype=np.int16)
        pcm[0::2] = np.clip(xl * 32767.0, -32768, 32767).astype(np.int16)
        pcm[1::2] = np.clip(xr * 32767.0, -32768, 32767).astype(np.int16)
        ch = 2
        dur = buf_l.size / SR

    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tf:
        wav_path = Path(tf.name)
    try:
        with wave.open(str(wav_path), "wb") as wf:
            wf.setnchannels(ch)
            wf.setsampwidth(2)
            wf.setframerate(SR)
            wf.writeframes(pcm.tobytes())
        cmd = [
            FFMPEG, "-v", "error", "-y", "-i", str(wav_path),
            "-c:a", "libvorbis", "-q:a", f"{q:.1f}", "-ar", str(SR),
            str(out_path),
        ]
        subprocess.run(cmd, check=True)
    finally:
        wav_path.unlink(missing_ok=True)
    size_bytes = out_path.stat().st_size
    sha = hashlib.sha256(out_path.read_bytes()).hexdigest()[:12]
    return {"file": out_path.name, "duration_sec": round(dur, 2), "bytes": size_bytes, "sha256": sha}


# --- Musical Composition Engine: Leitmotif "听雨青锋" & Variations ---

def render_piece(
    bpm: float,
    bars: int,
    scale: list[float],
    melody_events: list[tuple[float, int, float, str, float]],
    guqin_events: list[tuple[float, int, float, float, bool]],
    pipa_events: list[tuple[float, int, float, bool]],
    drum_events: list[tuple[float, str, float]],
    drone_roots: list[tuple[float, int, float]],
    reverb_rt60: float = 1.7,
    reverb_wet: float = 0.28,
    seed: int = 101,
) -> tuple[np.ndarray, np.ndarray]:
    rng = np.random.default_rng(seed)
    beat_sec = 60.0 / bpm
    total_beats = bars * 4.0
    total_samples = int(round(total_beats * beat_sec * SR))
    buf_l = np.zeros(total_samples, dtype=np.float32)
    buf_r = np.zeros(total_samples, dtype=np.float32)

    for b_start, deg, b_dur in drone_roots:
        sig = synth_drone_pad(scale[deg], b_dur * beat_sec, 0.22)
        add_circular(buf_l, buf_r, sig, int(b_start * beat_sec * SR), 0.0, 1.0)

    for b_start, deg, b_dur, slide, harm in guqin_events:
        human_t = max(0.0, b_start * beat_sec + rng.uniform(-0.008, 0.008))
        vel = rng.uniform(0.72, 0.92)
        sig = synth_guqin(scale[deg], b_dur * beat_sec, vel, slide, harm, rng)
        add_circular(buf_l, buf_r, sig, int(human_t * SR), -0.34, 0.85)

    for b_start, deg, b_dur, trem in pipa_events:
        human_t = max(0.0, b_start * beat_sec + rng.uniform(-0.005, 0.005))
        vel = rng.uniform(0.65, 0.86)
        sig = synth_pipa(scale[deg], b_dur * beat_sec, vel, trem, rng)
        add_circular(buf_l, buf_r, sig, int(human_t * SR), 0.36, 0.72)

    for b_start, deg, b_dur, inst, vel_mul in melody_events:
        human_t = max(0.0, b_start * beat_sec + rng.uniform(-0.010, 0.010))
        dur_s = b_dur * beat_sec
        if inst == "xiao":
            sig = synth_xiao_dizi(scale[deg], dur_s, 0.82 * vel_mul, bright=False, grace_semi=-2.0 if rng.random() < 0.35 else 0.0, rng=rng)
            pan = 0.14
        elif inst == "dizi":
            sig = synth_xiao_dizi(scale[deg], dur_s, 0.80 * vel_mul, bright=True, grace_semi=2.0 if rng.random() < 0.3 else 0.0, rng=rng)
            pan = 0.18
        else:
            sig = synth_erhu(scale[deg], dur_s, 0.82 * vel_mul, slide_semi=-1.8 if rng.random() < 0.45 else 1.2, rng=rng)
            pan = -0.16
        add_circular(buf_l, buf_r, sig, int(human_t * SR), pan, 0.90)

    for b_start, dkind, vel in drum_events:
        human_t = max(0.0, b_start * beat_sec + rng.uniform(-0.004, 0.004))
        sig = synth_war_drum(dkind, vel, rng)
        pan = 0.0 if dkind in ("heavy", "gong") else (-0.22 if dkind == "rim" else 0.25)
        add_circular(buf_l, buf_r, sig, int(human_t * SR), pan, 0.90)

    ir_l, ir_r = make_hall_ir(reverb_rt60, 18.0, 0.50, seed=seed + 11)
    buf_l, buf_r = convolve_stereo_circular(buf_l, buf_r, ir_l, ir_r, reverb_wet)
    buf_l, buf_r = master_eq_stereo(buf_l, buf_r)
    return buf_l, buf_r


def build_all_music() -> dict:
    """Compose 8 iconic leitmotif suites + 3 vertical intensity/Boss-P2 stems."""
    tracks_meta: dict[str, dict] = {}

    # 1. Shu Main Leitmotif ("听雨青锋" — 16 bars @ 72 BPM = 53.3s? Keep crisp 12 bars @ 74 BPM = 38.9s)
    # Phrase A (bars 0-3): D4 - E4 - A4 - F#4 | E4 - D4 - B3 - A3 (serene mountain rain)
    # Phrase B (bars 4-7): A4 - B4 - D5 - B4 | A4 - F#4 - E4 - F#4 (rising resolve)
    # Phrase A' (bars 8-11): D5 - B4 - A4 - F#4 | E4 - D4 - B3 - D4 (warm homecoming)
    mel_calm = [
        # Bar 0-3 (Xiao)
        (0.5, 10, 1.5, "xiao", 0.9), (2.0, 11, 1.0, "xiao", 0.85), (3.0, 13, 2.2, "xiao", 1.0),
        (5.5, 12, 1.2, "xiao", 0.88), (6.75, 11, 0.75, "xiao", 0.8), (7.5, 10, 2.0, "xiao", 0.92),
        (10.0, 9, 1.5, "xiao", 0.82), (11.5, 8, 2.5, "xiao", 0.85),
        # Bar 4-7 (Erhu enters tenderly)
        (16.0, 13, 1.8, "erhu", 0.88), (18.0, 14, 1.2, "erhu", 0.92), (19.25, 15, 2.2, "erhu", 1.0),
        (21.75, 14, 1.2, "erhu", 0.9), (23.0, 13, 1.5, "erhu", 0.88), (24.5, 12, 1.5, "erhu", 0.84),
        (26.0, 11, 2.0, "erhu", 0.86), (28.5, 12, 2.5, "erhu", 0.82),
        # Bar 8-11 (Xiao returns higher, resolves to D)
        (32.5, 15, 1.8, "xiao", 0.95), (34.5, 14, 1.0, "xiao", 0.9), (35.5, 13, 1.8, "xiao", 0.92),
        (37.5, 12, 1.2, "xiao", 0.85), (39.0, 11, 1.5, "xiao", 0.84), (40.5, 10, 2.0, "xiao", 0.9),
        (43.0, 9, 1.2, "xiao", 0.78), (44.5, 10, 3.0, "xiao", 0.86),
    ]
    guqin_calm = []
    chords_calm = [5, 8, 9, 7, 8, 9, 10, 8, 5, 9, 8, 5]
    for bar, root in enumerate(chords_calm):
        b = bar * 4.0
        guqin_calm.append((b, root, 3.6, -1.0 if bar % 3 == 0 else 0.0, False))
        guqin_calm.append((b + 1.5, root + 3, 2.4, 0.0, bar % 4 == 2))
        guqin_calm.append((b + 2.5, root + 5, 2.6, 0.0, bar % 4 == 3))
        if bar % 2 == 1:
            guqin_calm.append((b + 3.5, root + 2, 1.8, 0.0, False))
    drones_calm = [(0.0, 0, 16.0), (16.0, 3, 16.0), (32.0, 0, 16.0)]
    drums_calm = [(0.0, "bell", 0.42), (16.0, "bell", 0.36), (32.0, "bell", 0.42)]
    l, r = render_piece(74.0, 12, PENTA_D, mel_calm, guqin_calm, [], drums_calm, drones_calm, 2.1, 0.34, 101)
    tracks_meta["shushan_leitmotif_calm"] = master_and_encode_ogg(l, r, MUSIC_DIR / "shushan_leitmotif_calm.ogg", 0.115)

    # 2. Spring / Summer / Festival Night (12 bars @ 96 BPM = 30.0s, bright Dizi + sparkling Pipa)
    mel_spring = [
        (0.0, 15, 1.0, "dizi", 0.9), (1.0, 16, 0.5, "dizi", 0.85), (1.5, 17, 1.5, "dizi", 0.95),
        (3.0, 15, 1.0, "dizi", 0.85), (4.0, 14, 1.5, "dizi", 0.9), (5.5, 13, 1.5, "dizi", 0.85),
        (8.0, 13, 1.0, "dizi", 0.88), (9.0, 14, 0.5, "dizi", 0.85), (9.5, 15, 1.5, "dizi", 0.92),
        (11.0, 17, 1.0, "dizi", 0.95), (12.0, 18, 2.0, "dizi", 1.0), (14.5, 17, 1.2, "dizi", 0.85),
        (16.0, 18, 1.0, "dizi", 0.95), (17.0, 17, 0.5, "dizi", 0.9), (17.5, 15, 1.5, "dizi", 0.92),
        (19.0, 14, 1.0, "dizi", 0.88), (20.0, 15, 2.0, "dizi", 0.95), (22.5, 13, 1.2, "dizi", 0.84),
        (24.0, 12, 1.0, "dizi", 0.85), (25.0, 13, 1.0, "dizi", 0.88), (26.0, 14, 1.0, "dizi", 0.9),
        (27.0, 15, 2.5, "dizi", 0.95), (30.0, 14, 1.5, "dizi", 0.85),
        (32.0, 15, 1.5, "xiao", 0.9), (33.5, 17, 1.0, "xiao", 0.92), (34.5, 15, 1.5, "xiao", 0.88),
        (36.0, 13, 1.5, "xiao", 0.85), (37.5, 14, 1.5, "xiao", 0.88), (39.0, 12, 2.0, "xiao", 0.85),
        (41.5, 11, 1.5, "xiao", 0.82), (43.0, 10, 3.5, "xiao", 0.88),
    ]
    guqin_spr, pipa_spr, drums_spr = [], [], []
    for bar in range(12):
        b = bar * 4.0
        rt = [5, 8, 9, 7, 8, 10, 9, 8, 5, 7, 8, 5][bar]
        guqin_spr.append((b, rt, 3.2, 0.0, False))
        guqin_spr.append((b + 2.0, rt + 3, 2.2, 0.0, False))
        for k, deg in enumerate([rt + 5, rt + 7, rt + 8, rt + 7, rt + 5, rt + 8]):
            pipa_spr.append((b + k * 0.66, min(19, deg), 0.55, False))
        if bar % 2 == 0:
            drums_spr.append((b + 2.0, "rim", 0.32))
            drums_spr.append((b + 3.5, "rim", 0.24))
    l, r = render_piece(96.0, 12, PENTA_D, mel_spring, guqin_spr, pipa_spr, drums_spr, [(0, 0, 24), (24, 3, 24)], 1.6, 0.28, 102)
    tracks_meta["shushan_spring_breeze"] = master_and_encode_ogg(l, r, MUSIC_DIR / "shushan_spring_breeze.ogg", 0.115)

    # 3. Autumn / Winter Frost (10 bars @ 66 BPM = 36.4s, meditative low Xiao + crystal harmonics)
    mel_frost = [
        (1.0, 13, 2.5, "xiao", 0.85), (4.0, 12, 1.5, "xiao", 0.82), (5.5, 10, 2.5, "xiao", 0.88),
        (9.0, 9, 2.0, "xiao", 0.80), (11.5, 8, 3.0, "xiao", 0.84),
        (16.0, 14, 2.2, "erhu", 0.78), (18.5, 13, 1.5, "erhu", 0.82), (20.0, 11, 2.5, "erhu", 0.85),
        (23.5, 10, 2.5, "erhu", 0.80), (27.0, 12, 2.0, "xiao", 0.82), (29.5, 11, 1.8, "xiao", 0.80),
        (32.0, 10, 2.5, "xiao", 0.86), (35.0, 8, 3.5, "xiao", 0.78),
    ]
    guqin_fr = []
    for bar in range(10):
        b = bar * 4.0
        rt = [5, 7, 8, 9, 5, 8, 7, 9, 8, 5][bar]
        guqin_fr.append((b, rt, 3.8, -1.0, False))
        guqin_fr.append((b + 2.0, rt + 5, 3.0, 0.0, True))
        if bar % 2 == 1:
            guqin_fr.append((b + 3.0, rt + 7, 2.4, 0.0, True))
    l, r = render_piece(66.0, 10, PENTA_D, mel_frost, guqin_fr, [], [(0.0, "bell", 0.48), (20.0, "bell", 0.42)], [(0, 0, 40)], 2.4, 0.38, 103)
    tracks_meta["shushan_autumn_frost"] = master_and_encode_ogg(l, r, MUSIC_DIR / "shushan_autumn_frost.ogg", 0.11)

    # 4. Two Cups Elegy (《两盏茶》 — 10 bars @ 60 BPM = 40.0s, intimate tearful Erhu + solo Guqin)
    mel_tea = [
        (1.0, 13, 2.5, "erhu", 0.86), (3.5, 12, 1.5, "erhu", 0.82), (5.0, 11, 2.8, "erhu", 0.90),
        (8.5, 9, 1.5, "erhu", 0.80), (10.0, 8, 3.5, "erhu", 0.88),
        (15.0, 10, 1.5, "xiao", 0.78), (16.5, 11, 1.5, "xiao", 0.82), (18.0, 13, 2.5, "xiao", 0.88),
        (21.0, 14, 1.5, "erhu", 0.95), (22.5, 13, 2.0, "erhu", 0.92), (24.5, 11, 3.0, "erhu", 0.90),
        (28.5, 12, 1.5, "erhu", 0.84), (30.0, 10, 2.5, "erhu", 0.86),
        (33.5, 9, 1.8, "erhu", 0.78), (35.5, 8, 3.8, "erhu", 0.82),
    ]
    guqin_tea = []
    for bar, rt in enumerate([9, 8, 7, 5, 9, 8, 10, 8, 7, 5]):
        b = bar * 4.0
        guqin_tea.append((b, rt, 3.8, -1.5 if bar in (0, 4, 8) else 0.0, False))
        guqin_tea.append((b + 1.5, rt + 3, 2.6, 0.0, False))
        guqin_tea.append((b + 3.0, rt + 5, 2.4, 0.0, bar in (3, 9)))
    l, r = render_piece(60.0, 10, PENTA_D, mel_tea, guqin_tea, [], [(0.0, "bell", 0.30)], [(0, 4, 20), (20, 0, 20)], 2.3, 0.36, 104)
    tracks_meta["two_cups_elegy"] = master_and_encode_ogg(l, r, MUSIC_DIR / "two_cups_elegy.ogg", 0.112)

    # 5. Cities: Jinjiang / West Lake / Shanxia (12 bars @ 106 BPM = 27.2s, lively Pipa + Dizi + light percussion)
    mel_city = [
        (0.0, 15, 0.75, "dizi", 0.9), (0.75, 16, 0.75, "dizi", 0.88), (1.5, 17, 1.0, "dizi", 0.95), (2.5, 15, 1.0, "dizi", 0.86),
        (4.0, 14, 1.0, "dizi", 0.88), (5.0, 15, 0.5, "dizi", 0.85), (5.5, 13, 1.8, "dizi", 0.90),
        (8.0, 12, 0.75, "dizi", 0.85), (8.75, 13, 0.75, "dizi", 0.88), (9.5, 14, 1.0, "dizi", 0.92), (10.5, 15, 1.5, "dizi", 0.95),
        (12.5, 17, 1.5, "dizi", 0.95), (14.0, 16, 1.5, "dizi", 0.86),
        (16.0, 18, 1.0, "dizi", 0.98), (17.0, 17, 0.75, "dizi", 0.90), (17.75, 15, 1.25, "dizi", 0.92), (19.0, 14, 1.0, "dizi", 0.88),
        (20.0, 13, 1.5, "erhu", 0.85), (21.5, 14, 1.0, "erhu", 0.88), (22.5, 15, 1.5, "erhu", 0.92),
        (24.0, 17, 1.0, "erhu", 0.95), (25.0, 15, 1.0, "erhu", 0.90), (26.0, 14, 1.0, "erhu", 0.88), (27.0, 13, 1.8, "erhu", 0.86),
        (32.0, 15, 1.0, "dizi", 0.92), (33.0, 13, 0.75, "dizi", 0.88), (33.75, 14, 0.75, "dizi", 0.90), (34.5, 15, 1.5, "dizi", 0.95),
        (36.0, 17, 1.2, "dizi", 0.94), (37.5, 15, 1.0, "dizi", 0.88), (38.5, 14, 1.0, "dizi", 0.86), (39.5, 13, 1.5, "dizi", 0.88),
        (41.5, 12, 1.0, "dizi", 0.85), (42.5, 11, 1.0, "dizi", 0.84), (43.5, 10, 3.0, "dizi", 0.90),
    ]
    guqin_c, pipa_c, drums_c = [], [], []
    for bar in range(12):
        b = bar * 4.0
        rt = [5, 8, 7, 9, 8, 10, 9, 8, 5, 8, 7, 5][bar]
        guqin_c.append((b, rt, 2.8, 0.0, False))
        guqin_c.append((b + 2.0, rt + 3, 2.0, 0.0, False))
        for step in range(8):
            deg = [rt + 5, rt + 7, rt + 8, rt + 10, rt + 8, rt + 7, rt + 5, rt + 8][step]
            pipa_c.append((b + step * 0.5, min(20, deg), 0.42, (step == 0 and bar in (3, 7))))
        drums_c.append((b + 0.0, "heavy", 0.42))
        drums_c.append((b + 1.5, "rim", 0.36))
        drums_c.append((b + 2.5, "rim", 0.32))
        drums_c.append((b + 3.0, "heavy", 0.34))
    l, r = render_piece(106.0, 12, PENTA_D, mel_city, guqin_c, pipa_c, drums_c, [(0, 0, 24), (24, 3, 24)], 1.4, 0.24, 105)
    tracks_meta["cities_jinjiang_westlake"] = master_and_encode_ogg(l, r, MUSIC_DIR / "cities_jinjiang_westlake.ogg", 0.12)

    # 6. Tactical Skirmish Base + Phase-Locked Intense Layer (12 bars @ 126 BPM = 22.86s)
    mel_sk_base = [
        (0.0, 15, 1.0, "dizi", 0.92), (1.0, 17, 0.5, "dizi", 0.9), (1.5, 18, 1.5, "dizi", 1.0),
        (3.0, 17, 1.0, "dizi", 0.92), (4.0, 15, 1.5, "dizi", 0.95), (5.5, 14, 1.0, "dizi", 0.88), (6.5, 13, 1.5, "dizi", 0.90),
        (8.0, 15, 0.75, "dizi", 0.92), (8.75, 14, 0.75, "dizi", 0.88), (9.5, 13, 1.0, "dizi", 0.90), (10.5, 12, 1.5, "dizi", 0.88),
        (12.0, 13, 1.5, "dizi", 0.92), (13.5, 15, 2.0, "dizi", 0.96),
        (16.0, 18, 1.0, "dizi", 1.0), (17.0, 19, 0.5, "dizi", 0.95), (17.5, 20, 1.5, "dizi", 1.0),
        (19.0, 18, 1.0, "dizi", 0.94), (20.0, 17, 1.5, "dizi", 0.92), (21.5, 15, 2.0, "dizi", 0.95),
        (24.0, 14, 1.0, "dizi", 0.90), (25.0, 15, 1.0, "dizi", 0.92), (26.0, 17, 1.5, "dizi", 0.96),
        (28.0, 15, 1.5, "dizi", 0.92), (29.5, 13, 2.0, "dizi", 0.90),
        (32.0, 15, 1.0, "dizi", 0.95), (33.0, 17, 1.0, "dizi", 0.95), (34.0, 18, 1.5, "dizi", 1.0),
        (36.0, 17, 1.0, "dizi", 0.92), (37.0, 15, 1.0, "dizi", 0.90), (38.0, 14, 1.5, "dizi", 0.90),
        (40.0, 13, 1.0, "dizi", 0.88), (41.0, 14, 1.0, "dizi", 0.90), (42.0, 15, 1.5, "dizi", 0.95), (44.0, 13, 3.0, "dizi", 0.90),
    ]
    guqin_sk, pipa_sk, drums_sk = [], [], []
    for bar in range(12):
        b = bar * 4.0
        rt = [5, 5, 8, 7, 9, 8, 7, 5, 5, 8, 9, 5][bar]
        guqin_sk.append((b, rt, 1.8, 0.0, False))
        guqin_sk.append((b + 2.0, rt + 2, 1.8, 0.0, False))
        for step in range(8):
            deg = [rt + 5, rt + 8, rt + 10, rt + 8, rt + 7, rt + 10, rt + 8, rt + 5][step]
            pipa_sk.append((b + step * 0.5, min(20, deg), 0.36, False))
        drums_sk.append((b + 0.0, "heavy", 0.72))
        drums_sk.append((b + 1.0, "rim", 0.45))
        drums_sk.append((b + 2.0, "heavy", 0.65))
        drums_sk.append((b + 2.5, "rim", 0.42))
        drums_sk.append((b + 3.5, "rim", 0.50))
    l, r = render_piece(126.0, 12, PENTA_D, mel_sk_base, guqin_sk, pipa_sk, drums_sk, [(0, 0, 24), (24, 3, 24)], 1.35, 0.22, 106)
    tracks_meta["sword_skirmish_base"] = master_and_encode_ogg(l, r, MUSIC_DIR / "sword_skirmish_base.ogg", 0.13)

    # Phase-locked intense stem (Erhu soaring counter-melody + fierce war drums + tremolo pipa)
    mel_sk_int = [(bt, min(20, dg + 2), dr, "erhu", 1.05) for (bt, dg, dr, _, _) in mel_sk_base]
    pipa_int = [(bar * 4.0 + s * 0.5, min(20, 10 + (s % 4) * 2), 0.45, s % 4 == 0) for bar in range(12) for s in range(8)]
    drums_int = [(bar * 4.0 + s * 0.5, "heavy" if s in (0, 3, 4, 6) else "rim", 0.85 if s in (0, 4) else 0.52) for bar in range(12) for s in range(8)]
    drums_int.append((0.0, "gong", 0.55))
    drums_int.append((24.0, "gong", 0.55))
    l2, r2 = render_piece(126.0, 12, PENTA_D, mel_sk_int, [], pipa_int, drums_int, [(0, 0, 48)], 1.4, 0.24, 107)
    tracks_meta["sword_skirmish_intense"] = master_and_encode_ogg(l2, r2, MUSIC_DIR / "sword_skirmish_intense.ogg", 0.135)

    # 7. Boss Storm (D-Minor Dramatic Epic: Base + Boss Phase 2 Climax Stem, 12 bars @ 136 BPM = 21.18s)
    mel_boss = [
        (0.0, 15, 1.5, "erhu", 1.0), (1.5, 17, 0.5, "erhu", 0.95), (2.0, 18, 1.5, "erhu", 1.05), (3.5, 17, 0.5, "erhu", 0.95),
        (4.0, 15, 1.0, "erhu", 0.95), (5.0, 14, 1.0, "erhu", 0.92), (6.0, 13, 2.0, "erhu", 0.98),
        (8.0, 14, 1.0, "erhu", 0.95), (9.0, 15, 1.0, "erhu", 0.98), (10.0, 17, 1.5, "erhu", 1.02), (11.5, 18, 0.5, "erhu", 0.95),
        (12.0, 19, 2.0, "erhu", 1.05), (14.0, 18, 2.0, "erhu", 0.98),
        (16.0, 20, 1.5, "dizi", 1.02), (17.5, 19, 0.5, "dizi", 0.95), (18.0, 18, 1.5, "dizi", 1.0), (19.5, 17, 0.5, "dizi", 0.92),
        (20.0, 15, 1.5, "dizi", 0.96), (21.5, 17, 1.0, "dizi", 0.94), (22.5, 18, 1.5, "dizi", 0.98),
        (24.0, 17, 1.0, "erhu", 0.98), (25.0, 15, 1.0, "erhu", 0.95), (26.0, 14, 1.0, "erhu", 0.94), (27.0, 13, 1.0, "erhu", 0.95),
        (28.0, 12, 1.5, "erhu", 0.94), (29.5, 13, 2.5, "erhu", 0.98),
        (32.0, 15, 1.0, "erhu", 1.0), (33.0, 17, 1.0, "erhu", 1.0), (34.0, 18, 1.5, "erhu", 1.05), (35.5, 20, 0.5, "erhu", 1.0),
        (36.0, 19, 1.5, "erhu", 1.02), (37.5, 18, 1.0, "erhu", 0.96), (38.5, 17, 1.5, "erhu", 0.96),
        (40.0, 15, 1.5, "erhu", 0.98), (41.5, 14, 1.0, "erhu", 0.94), (42.5, 13, 1.5, "erhu", 0.96), (44.0, 15, 3.5, "erhu", 1.02),
    ]
    guqin_b, pipa_b, drums_b = [], [], []
    for bar in range(12):
        b = bar * 4.0
        rt = [5, 5, 7, 8, 9, 8, 7, 5, 5, 7, 8, 5][bar]
        guqin_b.append((b, rt, 1.6, 0.0, False))
        guqin_b.append((b + 1.5, rt + 3, 1.4, 0.0, False))
        guqin_b.append((b + 3.0, rt + 2, 1.2, 0.0, False))
        for step in range(8):
            deg = [rt + 5, rt + 8, rt + 7, rt + 10, rt + 8, rt + 7, rt + 5, rt + 8][step]
            pipa_b.append((b + step * 0.5, min(20, deg), 0.34, False))
        drums_b.append((b + 0.0, "heavy", 0.88))
        drums_b.append((b + 0.5, "rim", 0.48))
        drums_b.append((b + 1.5, "heavy", 0.78))
        drums_b.append((b + 2.0, "heavy", 0.82))
        drums_b.append((b + 3.0, "rim", 0.55))
        drums_b.append((b + 3.5, "heavy", 0.72))
    drums_b.append((0.0, "gong", 0.72))
    drums_b.append((16.0, "gong", 0.65))
    drums_b.append((32.0, "gong", 0.72))
    l, r = render_piece(136.0, 12, PENTA_DM, mel_boss, guqin_b, pipa_b, drums_b, [(0, 0, 24), (24, 3, 24)], 1.55, 0.25, 108)
    tracks_meta["boss_storm_base"] = master_and_encode_ogg(l, r, MUSIC_DIR / "boss_storm_base.ogg", 0.14)

    # Boss Phase 2 Vertical Climax Stem (octave-high Dizi + dramatic double drums + relentless Pipa 轮指)
    mel_bp2 = [(bt, min(22, dg + 2), dr, "dizi" if i % 2 == 0 else "erhu", 1.1) for i, (bt, dg, dr, _, _) in enumerate(mel_boss)]
    pipa_bp2 = [(bar * 4.0 + s * 0.5, min(21, 12 + (s % 4) * 2), 0.42, s % 2 == 0) for bar in range(12) for s in range(8)]
    drums_bp2 = [(bar * 4.0 + s * 0.25, "heavy" if s % 4 in (0, 2) else "rim", 0.85 if s % 4 == 0 else 0.46) for bar in range(12) for s in range(0, 16, 2)]
    drums_bp2.extend([(0.0, "gong", 0.82), (16.0, "gong", 0.75), (32.0, "gong", 0.82)])
    l2, r2 = render_piece(136.0, 12, PENTA_DM, mel_bp2, [], pipa_bp2, drums_bp2, [(0, 0, 48)], 1.6, 0.26, 109)
    tracks_meta["boss_storm_p2"] = master_and_encode_ogg(l2, r2, MUSIC_DIR / "boss_storm_p2.ogg", 0.145)

    # 8. North Pass Finale Heroic Anthem ("雁门归真" — Returns Shu Leitmotif in soaring triumph! 12 bars @ 118 BPM = 24.4s)
    mel_np = [
        (0.0, 15, 1.5, "erhu", 1.05), (1.5, 16, 0.5, "erhu", 0.98), (2.0, 18, 2.0, "erhu", 1.10),
        (4.0, 17, 1.0, "erhu", 1.0), (5.0, 16, 1.0, "erhu", 0.95), (6.0, 15, 2.0, "erhu", 1.02),
        (8.0, 13, 1.5, "dizi", 0.96), (9.5, 14, 0.5, "dizi", 0.95), (10.0, 15, 1.5, "dizi", 1.02), (11.5, 17, 0.5, "dizi", 0.98),
        (12.0, 18, 2.5, "dizi", 1.08), (14.5, 17, 1.5, "dizi", 0.96),
        (16.0, 20, 2.0, "erhu", 1.10), (18.0, 19, 1.0, "erhu", 1.02), (19.0, 18, 1.0, "erhu", 1.00),
        (20.0, 17, 1.5, "erhu", 0.98), (21.5, 18, 1.0, "erhu", 1.02), (22.5, 15, 1.5, "erhu", 0.98),
        (24.0, 14, 1.5, "dizi", 0.96), (25.5, 15, 1.0, "dizi", 0.98), (26.5, 17, 1.5, "dizi", 1.02),
        (28.0, 18, 2.0, "dizi", 1.05), (30.0, 17, 2.0, "dizi", 0.96),
        (32.0, 15, 1.5, "erhu", 1.05), (33.5, 17, 0.5, "erhu", 1.00), (34.0, 18, 1.5, "erhu", 1.08), (35.5, 20, 0.5, "erhu", 1.05),
        (36.0, 19, 1.5, "erhu", 1.04), (37.5, 18, 1.0, "erhu", 1.00), (38.5, 17, 1.5, "erhu", 0.98),
        (40.0, 15, 1.5, "dizi", 1.02), (41.5, 14, 1.0, "dizi", 0.96), (42.5, 15, 1.5, "dizi", 1.02), (44.0, 15, 3.5, "erhu", 1.06),
    ]
    guqin_np, pipa_np, drums_np = [], [], []
    for bar in range(12):
        b = bar * 4.0
        rt = [5, 8, 9, 8, 10, 9, 8, 7, 5, 9, 8, 5][bar]
        guqin_np.append((b, rt, 2.4, 0.0, False))
        guqin_np.append((b + 2.0, rt + 3, 2.0, 0.0, False))
        for step in range(8):
            deg = [rt + 5, rt + 7, rt + 8, rt + 10, rt + 12, rt + 10, rt + 8, rt + 7][step]
            pipa_np.append((b + step * 0.5, min(21, deg), 0.38, step == 0))
        drums_np.append((b + 0.0, "heavy", 0.90))
        drums_np.append((b + 1.0, "heavy", 0.65))
        drums_np.append((b + 2.0, "heavy", 0.85))
        drums_np.append((b + 2.5, "rim", 0.55))
        drums_np.append((b + 3.0, "heavy", 0.72))
        drums_np.append((b + 3.5, "rim", 0.58))
    drums_np.extend([(0.0, "gong", 0.78), (16.0, "gong", 0.72), (32.0, "gong", 0.78)])
    l, r = render_piece(118.0, 12, PENTA_D, mel_np, guqin_np, pipa_np, drums_np, [(0, 0, 24), (24, 3, 24)], 1.85, 0.28, 110)
    tracks_meta["north_pass_anthem"] = master_and_encode_ogg(l, r, MUSIC_DIR / "north_pass_anthem.ogg", 0.14)

    mel_npp2 = [(bt, min(22, dg + 2), dr, "dizi", 1.1) for (bt, dg, dr, _, _) in mel_np]
    drums_npp2 = [(bar * 4.0 + s * 0.5, "heavy" if s % 2 == 0 else "rim", 0.88 if s % 2 == 0 else 0.52) for bar in range(12) for s in range(8)]
    drums_npp2.extend([(0.0, "gong", 0.85), (16.0, "gong", 0.80), (32.0, "gong", 0.85)])
    l2, r2 = render_piece(118.0, 12, PENTA_D, mel_npp2, [], pipa_np, drums_npp2, [(0, 0, 48)], 1.9, 0.29, 111)
    tracks_meta["north_pass_p2"] = master_and_encode_ogg(l2, r2, MUSIC_DIR / "north_pass_p2.ogg", 0.145)

    return tracks_meta


# --- Layered Real-Sample + Modal Acoustic Round-Robin Combat Foley ---

def mix_sample_into(dst: np.ndarray, src: np.ndarray | None, offset_s: float, gain: float, rate: float = 1.0) -> None:
    if src is None or src.size < 4:
        return
    if abs(rate - 1.0) > 1e-3:
        new_n = max(4, int(round(src.size / rate)))
        xp = np.linspace(0.0, 1.0, src.size, dtype=np.float32)
        x = np.linspace(0.0, 1.0, new_n, dtype=np.float32)
        s = np.interp(x, xp, src).astype(np.float32)
    else:
        s = src
    idx = int(offset_s * SR)
    if idx >= dst.size:
        return
    k = min(s.size, dst.size - idx)
    dst[idx:idx + k] += s[:k] * gain


def build_all_foley() -> dict:
    """Build 3 round-robin layered 48kHz Foley variants for 18 flagship combat cues."""
    # Load genuine acoustic samples already in repo
    rec = {
        "blade": load_audio_mono("assets/audio/ink_practice/blade.wav"),
        "sleeve": load_audio_mono("assets/audio/ink_practice/sleeve.wav"),
        "step_l": load_audio_mono("assets/audio/ink_practice/step_l.wav"),
        "step_r": load_audio_mono("assets/audio/ink_practice/step_r.wav"),
        "wood": load_audio_mono("assets/audio/ink_practice/wood.wav"),
        "saber": load_audio_mono("assets/audio/bridge/saber.wav"),
        "club": load_audio_mono("assets/audio/bridge/club.wav"),
        "wicker": load_audio_mono("assets/audio/bridge/wicker.wav"),
        "guard": load_audio_mono("assets/audio/formation/guard.wav"),
        "contact": load_audio_mono("assets/audio/formation/contact.wav"),
        "fbreak": load_audio_mono("assets/audio/formation/break.wav"),
        "swing": load_audio_mono("assets/audio/formation/swing.wav"),
        "thrust": load_audio_mono("assets/audio/formation/thrust.wav"),
        "gong": load_audio_mono("assets/audio/street_opera/gong.wav"),
        "shadow_gong": load_audio_mono("assets/audio/chengdu_walk/shadow_gong.wav"),
        "boat_bell": load_audio_mono("assets/audio/chengdu_walk/boat_bell.ogg"),
        "dizi_bridge": load_audio_mono("assets/audio/ink_practice/dizi_bridge.wav"),
        "eave1": load_audio_mono("assets/audio/tingyu/eave-drop-1.wav"),
        "cloth": load_audio_mono("assets/audio/tingyu/cloth.wav"),
    }

    cues_meta: dict[str, list[dict]] = {}
    ir_l, _ = make_hall_ir(0.45, 4.0, 0.65, seed=303)

    def add_room_tail(x: np.ndarray, wet: float = 0.16) -> np.ndarray:
        n = x.size
        pad = np.zeros(n, dtype=np.float32)
        m = min(n, ir_l.size)
        pad[:m] = ir_l[:m]
        rev = np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(pad), n=n).astype(np.float32)
        return x * (1.0 - wet * 0.3) + rev * wet

    cue_list = [
        "step_stone", "step_wet", "sword_ring", "blade_slash", "staff_whoosh",
        "parry_clang", "perfect_parry_ring", "flesh_hit", "backstab_crit",
        "stone_boom", "heavy_staff_slam", "crate_smash", "shield_break",
        "cutin_gong", "break_slowmo_boom", "opera_mask_gong",
        "heavy_iron_bell", "heroine_combo_duet",
    ]

    for cue_id in cue_list:
        variants: list[dict] = []
        for vi in range(3):
            rng = np.random.default_rng(abs(hash((cue_id, vi))) % (2 ** 31))
            rate_jit = [0.96, 1.00, 1.05][vi]
            if cue_id == "step_stone":
                dur = 0.16
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["step_l"] if vi % 2 == 0 else rec["step_r"], 0.0, 0.85, rate_jit)
                x += fft_bandpass(rng.standard_normal(x.size).astype(np.float32), 260.0, 2200.0) * np.exp(-t * 48.0) * 0.25
            elif cue_id == "step_wet":
                dur = 0.22
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["step_l"] if vi % 2 == 0 else rec["step_r"], 0.0, 0.65, rate_jit)
                mix_sample_into(x, rec["eave1"], 0.015, 0.55, rate_jit * 1.15)
                x += fft_bandpass(rng.standard_normal(x.size).astype(np.float32), 1800.0, 7800.0) * np.exp(-t * 22.0) * 0.32
            elif cue_id == "sword_ring":
                dur = 0.42
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["blade"], 0.0, 0.80, rate_jit)
                mix_sample_into(x, rec["sleeve"], 0.0, 0.32, rate_jit)
                # Forged steel modal harmonics
                f0 = 1320.0 * rate_jit
                x += (
                    0.34 * np.sin(2.0 * np.pi * f0 * t) * np.exp(-t * 9.5)
                    + 0.22 * np.sin(2.0 * np.pi * f0 * 1.61 * t) * np.exp(-t * 13.0)
                    + 0.14 * np.sin(2.0 * np.pi * f0 * 2.38 * t) * np.exp(-t * 18.0)
                )
                x = add_room_tail(x, 0.18)
            elif cue_id == "blade_slash":
                dur = 0.26
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["saber"], 0.0, 0.72, rate_jit)
                mix_sample_into(x, rec["sleeve"], 0.0, 0.48, rate_jit * 1.1)
                mix_sample_into(x, rec["thrust"], 0.01, 0.35, rate_jit)
                x += fft_bandpass(rng.standard_normal(x.size).astype(np.float32), 1400.0, 6200.0) * np.sin(np.clip(t / dur, 0, 1) * np.pi) ** 1.8 * 0.28
            elif cue_id == "staff_whoosh":
                dur = 0.30
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["swing"], 0.0, 0.75, rate_jit)
                mix_sample_into(x, rec["cloth"], 0.0, 0.40, rate_jit * 0.85)
                x += np.sin(2.0 * np.pi * (105.0 * rate_jit) * t) * np.sin(np.clip(t / dur, 0, 1) * np.pi) ** 1.4 * 0.34
            elif cue_id in ("parry_clang", "perfect_parry_ring"):
                dur = 0.52 if cue_id == "perfect_parry_ring" else 0.40
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["guard"], 0.0, 0.82, rate_jit)
                mix_sample_into(x, rec["blade"], 0.004, 0.65, rate_jit * (1.12 if cue_id == "perfect_parry_ring" else 0.98))
                base_f = (1680.0 if cue_id == "perfect_parry_ring" else 1420.0) * rate_jit
                dec = 6.2 if cue_id == "perfect_parry_ring" else 11.0
                for ratio, amp in [(1.0, 0.48), (1.53, 0.34), (2.29, 0.24), (3.18, 0.16)]:
                    x += amp * np.sin(2.0 * np.pi * base_f * ratio * t) * np.exp(-t * dec * (0.8 + 0.35 * ratio))
                x += fft_bandpass(rng.standard_normal(x.size).astype(np.float32), 2400.0, 9500.0) * np.exp(-t * 95.0) * 0.45
                x = add_room_tail(x, 0.24)
            elif cue_id == "flesh_hit":
                dur = 0.28
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["contact"], 0.0, 0.78, rate_jit)
                mix_sample_into(x, rec["cloth"], 0.0, 0.42, rate_jit)
                f_sub = 155.0 * np.exp(-t * 28.0) + 46.0
                x += 0.75 * np.sin(np.cumsum(2.0 * np.pi * f_sub / SR)) * np.exp(-t * 17.0)
                x += fft_bandpass(rng.standard_normal(x.size).astype(np.float32), 700.0, 4200.0) * np.exp(-t * 90.0) * 0.38
            elif cue_id == "backstab_crit":
                dur = 0.42
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["contact"], 0.0, 0.80, rate_jit)
                mix_sample_into(x, rec["blade"], 0.0, 0.72, rate_jit * 1.18)
                f_sub = 180.0 * np.exp(-t * 22.0) + 42.0
                x += 0.86 * np.sin(np.cumsum(2.0 * np.pi * f_sub / SR)) * np.exp(-t * 12.5)
                x += 0.36 * np.sin(2.0 * np.pi * 2420.0 * rate_jit * t) * np.exp(-t * 18.0)
                x = add_room_tail(x, 0.22)
            elif cue_id in ("stone_boom", "heavy_staff_slam"):
                dur = 0.56
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["club"], 0.0, 0.75, rate_jit * 0.85)
                mix_sample_into(x, rec["fbreak"], 0.01, 0.55, rate_jit * 0.9)
                f_sub = 115.0 * np.exp(-t * 14.0) + 36.0
                x += 0.95 * np.sin(np.cumsum(2.0 * np.pi * f_sub / SR)) * np.exp(-t * 7.8)
                x += fft_bandpass(rng.standard_normal(x.size).astype(np.float32), 180.0, 2800.0) * np.exp(-t * 16.0) * 0.55
                x = add_room_tail(x, 0.26)
            elif cue_id == "crate_smash":
                dur = 0.44
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["fbreak"], 0.0, 0.82, rate_jit)
                mix_sample_into(x, rec["wood"], 0.0, 0.75, rate_jit)
                mix_sample_into(x, rec["wicker"], 0.02, 0.52, rate_jit * 1.08)
                x = add_room_tail(x, 0.18)
            elif cue_id == "shield_break":
                dur = 0.54
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["fbreak"], 0.0, 0.65, rate_jit * 1.25)
                mix_sample_into(x, rec["guard"], 0.0, 0.65, rate_jit * 1.15)
                # Crystalline jade/qi-shield shatter + bass drop
                for f, a, d in [(2180.0, 0.35, 11.0), (3120.0, 0.28, 14.0), (4460.0, 0.20, 19.0)]:
                    x += a * np.sin(2.0 * np.pi * f * rate_jit * t) * np.exp(-t * d)
                x += 0.72 * np.sin(2.0 * np.pi * 56.0 * t) * np.exp(-t * 9.5)
                x = add_room_tail(x, 0.24)
            elif cue_id in ("cutin_gong", "opera_mask_gong"):
                dur = 0.85
                x = np.zeros(int(SR * dur), dtype=np.float32)
                mix_sample_into(x, rec["gong"] if cue_id == "opera_mask_gong" else rec["shadow_gong"], 0.0, 0.78, rate_jit)
                g_syn = synth_war_drum("gong", 0.65, rng)
                x += g_syn[:x.size] * 0.58
                x = add_room_tail(x, 0.28)
            elif cue_id == "break_slowmo_boom":
                dur = 0.72
                x = np.zeros(int(SR * dur), dtype=np.float32)
                t = np.arange(x.size, dtype=np.float32) / SR
                mix_sample_into(x, rec["shadow_gong"], 0.0, 0.45, 0.72 * rate_jit)
                f_sub = 98.0 * np.exp(-t * 9.5) + 32.0
                x += 1.0 * np.sin(np.cumsum(2.0 * np.pi * f_sub / SR)) * np.exp(-t * 5.2)
                d_syn = synth_war_drum("heavy", 0.85, rng)
                dk = min(x.size, d_syn.size)
                x[:dk] += d_syn[:dk]
                x = add_room_tail(x, 0.30)
            elif cue_id == "heavy_iron_bell":
                dur = 0.92
                x = np.zeros(int(SR * dur), dtype=np.float32)
                mix_sample_into(x, rec["boat_bell"], 0.0, 0.75, 0.78 * rate_jit)
                b_syn = synth_war_drum("bell", 0.85, rng)
                x += b_syn[:x.size] * 0.65
                x = add_room_tail(x, 0.30)
            else:  # heroine_combo_duet
                dur = 0.86
                x = np.zeros(int(SR * dur), dtype=np.float32)
                mix_sample_into(x, rec["dizi_bridge"], 0.0, 0.45, 1.05 * rate_jit)
                mix_sample_into(x, rec["blade"], 0.04, 0.68, rate_jit)
                q1 = synth_guqin(587.33 * rate_jit, 0.72, 0.75, 0.0, True, rng)
                q2 = synth_guqin(880.00 * rate_jit, 0.68, 0.72, 0.0, True, rng)
                x[:q1.size] += q1 * 0.55
                off = int(0.08 * SR)
                x[off:off + min(q2.size, x.size - off)] += q2[:min(q2.size, x.size - off)] * 0.55
                x = add_room_tail(x, 0.28)

            out_file = FOLEY_DIR / f"{cue_id}_v{vi}.ogg"
            meta = master_and_encode_ogg(x, None, out_file, target_rms=0.17, q=4.5)
            variants.append(meta)
        cues_meta[cue_id] = variants

    return cues_meta


def main() -> None:
    parser = argparse.ArgumentParser(description="Build 48kHz Streaming Guofeng OST & Layered Combat Foley")
    parser.add_argument("--offline-fallback", action="store_true", help="Do not download SF2/Erhu if absent; fall back to procedural synth")
    parser.add_argument("--music-only", action="store_true", help="Rebuild only the 11 OST/stem tracks and keep existing Foley entries")
    args = parser.parse_args()

    MUSIC_DIR.mkdir(parents=True, exist_ok=True)
    FOLEY_DIR.mkdir(parents=True, exist_ok=True)
    acoustic_mode = init_acoustic_engines(allow_download=not args.offline_fallback)

    print(f"[audio_stream] Composing 48kHz Acoustic Guofeng Leitmotif OST + Vertical Stems ({acoustic_mode})...")
    music_meta = build_all_music()
    print(f"[audio_stream] Built {len(music_meta)} mastered OST/stem tracks.")

    prev_manifest_path = OUT_ROOT / "manifest.json"
    if args.music_only and prev_manifest_path.is_file():
        foley_meta = json.loads(prev_manifest_path.read_text(encoding="utf-8")).get("foley", {})
        print(f"[audio_stream] Kept existing {sum(len(v) for v in foley_meta.values())} layered Foley clips (--music-only).")
    else:
        print("[audio_stream] Mastering 48kHz Layered Round-Robin Combat Foley...")
        foley_meta = build_all_foley()
        total_foley = sum(len(v) for v in foley_meta.values())
        print(f"[audio_stream] Built {total_foley} layered Foley clips across {len(foley_meta)} cues.")

    if _SF2 is not None:
        _SF2.close()

    # Map every WuxiaMusicDirector suite_id to (base_track, intense_layer_track)
    suite_map = {
        "title_cloud_peaks": {"base": "shushan_leitmotif_calm", "layer": ""},
        "sect_tingyu_zen": {"base": "shushan_leitmotif_calm", "layer": ""},
        "shushan_spring_blossom": {"base": "shushan_spring_breeze", "layer": ""},
        "shushan_summer_breeze": {"base": "shushan_spring_breeze", "layer": ""},
        "shushan_festival_night": {"base": "shushan_spring_breeze", "layer": ""},
        "shushan_autumn_maple": {"base": "shushan_autumn_frost", "layer": ""},
        "shushan_winter_frost": {"base": "shushan_autumn_frost", "layer": ""},
        "two_cups_elegy": {"base": "two_cups_elegy", "layer": ""},
        "shanxia_market_breeze": {"base": "cities_jinjiang_westlake", "layer": ""},
        "chengdu_jinjiang_breeze": {"base": "cities_jinjiang_westlake", "layer": ""},
        "hangzhou_westlake_rain": {"base": "cities_jinjiang_westlake", "layer": ""},
        "sword_skirmish": {"base": "sword_skirmish_base", "layer": "sword_skirmish_intense"},
        "rain_pavilion_clash": {"base": "sword_skirmish_base", "layer": "sword_skirmish_intense"},
        "qingcheng_bell_duel": {"base": "sword_skirmish_base", "layer": "sword_skirmish_intense"},
        "autumn_drum_march": {"base": "sword_skirmish_base", "layer": "sword_skirmish_intense"},
        "wentian_boss_storm": {"base": "boss_storm_base", "layer": "boss_storm_p2"},
        "cangyuan_altar_duel": {"base": "boss_storm_base", "layer": "boss_storm_p2"},
        "ch3_grandmaster_showdown": {"base": "boss_storm_base", "layer": "boss_storm_p2"},
        "tianheng_villains_duel": {"base": "boss_storm_base", "layer": "boss_storm_p2"},
        "north_pass_anthem": {"base": "north_pass_anthem", "layer": "north_pass_p2"},
    }

    manifest = {
        "version": 2,
        "codec": "libvorbis",
        "sample_rate": SR,
        "acoustic_engine": acoustic_mode,
        "sources_manifest": "res://assets/audio/audio_stream_sources.json",
        "music": music_meta,
        "suite_map": suite_map,
        "foley": foley_meta,
    }
    (OUT_ROOT / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
    total_mb = sum(p.stat().st_size for p in OUT_ROOT.rglob("*.ogg")) / (1024 * 1024)
    print(f"[audio_stream] DONE -> {OUT_ROOT / 'manifest.json'} (total {total_mb:.2f} MB external streaming Ogg)")


if __name__ == "__main__":
    main()
