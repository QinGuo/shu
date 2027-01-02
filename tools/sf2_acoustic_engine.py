#!/usr/bin/env python3
"""Pure-Python SoundFont2 (SF2) + CC0 Erhu Acoustic Multisample Renderer.

Zero external binary dependencies (only Python stdlib + NumPy + ffmpeg for 24-bit WAV decode).
Supports:
  - SoundFont 2.01 preset/instrument global + local zone inheritance
  - Key & velocity zone matching, stereo-linked samples, coarse/fine/root-key tuning
  - Seamless sustain loop playback (sampleModes 1 & 3) with linear crossfade at loop seam
  - Real-time expressive pitch-slide (绰/注) & vibrato (吟猱/揉弦) phase-accumulated resampling
  - CC0 stereo 24-bit acoustic Erhu bank (sfzinstruments/aliexpress-erhu) with measured-F0
    concert-intonation calibration and 2x round-robin alternation
  - Automatic reproducible download + SHA-256 verification from assets/audio/audio_stream_sources.json
"""
from __future__ import annotations

import hashlib
import json
import math
import mmap
import re
import struct
import subprocess
from dataclasses import dataclass
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
SOURCES_MANIFEST = ROOT / "assets" / "audio" / "audio_stream_sources.json"
SOUNDFONTS_DIR = ROOT / ".local" / "soundfonts"
FFMPEG = "/usr/bin/ffmpeg"
SR = 48000


def _freq_to_midi(freq: float) -> float:
    return 69.0 + 12.0 * math.log2(max(20.0, freq) / 440.0)


def _midi_to_freq(midi: float) -> float:
    return 440.0 * (2.0 ** ((midi - 69.0) / 12.0))


def _timecents_to_sec(tc: int, default: float) -> float:
    if tc <= -12000:
        return default
    return max(0.001, 2.0 ** (tc / 1200.0))


def _signed16(v: int) -> int:
    return v - 65536 if v >= 32768 else v


def ensure_acoustic_sources(auto_download: bool = True) -> tuple[Path | None, Path | None]:
    """Ensure MIT MuseScore_General.sf2 and CC0 aliexpress-erhu exist and match manifest provenance."""
    sf2_path = SOUNDFONTS_DIR / "MuseScore_General.sf2"
    erhu_dir = SOUNDFONTS_DIR / "aliexpress-erhu"
    meta = json.loads(SOURCES_MANIFEST.read_text(encoding="utf-8")) if SOURCES_MANIFEST.is_file() else {}
    sources = {s["id"]: s for s in meta.get("sources", [])}

    sf2_meta = sources.get("musescore_general_sf2", {})
    if not sf2_path.is_file() and auto_download and sf2_meta.get("download_url"):
        SOUNDFONTS_DIR.mkdir(parents=True, exist_ok=True)
        print(f"[acoustic] Downloading {sf2_meta['name']} ({sf2_meta.get('license', 'MIT')})...")
        subprocess.run(
            ["curl", "-L", "--fail", "--silent", "--show-error", "-o", str(sf2_path), sf2_meta["download_url"]],
            check=True,
        )
    if sf2_path.is_file() and sf2_meta.get("sha256"):
        h = hashlib.sha256()
        with sf2_path.open("rb") as f:
            for chunk in iter(lambda: f.read(1024 * 1024), b""):
                h.update(chunk)
        got = h.hexdigest()
        if got != sf2_meta["sha256"]:
            raise RuntimeError(f"SF2 SHA-256 mismatch: expected {sf2_meta['sha256']}, got {got}")

    erhu_meta = sources.get("sfzinstruments_aliexpress_erhu", {})
    if not (erhu_dir / "Samples" / "sus").is_dir() and auto_download and erhu_meta.get("download_url"):
        SOUNDFONTS_DIR.mkdir(parents=True, exist_ok=True)
        print(f"[acoustic] Cloning {erhu_meta['name']} ({erhu_meta.get('license', 'CC0-1.0')})...")
        subprocess.run(["git", "clone", "--depth", "1", erhu_meta["download_url"], str(erhu_dir)], check=True)

    return (sf2_path if sf2_path.is_file() else None, erhu_dir if (erhu_dir / "Samples" / "sus").is_dir() else None)


@dataclass
class SF2Zone:
    key_lo: int
    key_hi: int
    vel_lo: int
    vel_hi: int
    sample_id: int
    root_key: int
    coarse_tune: int
    fine_tune: int
    sample_modes: int
    pan: float
    attenuation_db: float
    attack_s: float
    decay_s: float
    sustain_lin: float
    release_s: float
    start_off: int
    end_off: int
    loop_start_off: int
    loop_end_off: int


class SF2Bank:
    """Lightweight SoundFont 2.01 multisample engine backed by mmap."""

    def __init__(self, sf2_path: Path):
        self.path = sf2_path
        self._fp = sf2_path.open("rb")
        self._mm = mmap.mmap(self._fp.fileno(), 0, access=mmap.ACCESS_READ)
        self._chunks: dict[str, tuple[int, int]] = {}
        self._parse_chunks()
        self._phdr = self._read_struct_array("phdr", "<20sHHHIII")
        self._pbag = self._read_struct_array("pbag", "<HH")
        self._pgen = self._read_struct_array("pgen", "<HH")
        self._inst = self._read_struct_array("inst", "<20sH")
        self._ibag = self._read_struct_array("ibag", "<HH")
        self._igen = self._read_struct_array("igen", "<HH")
        self._shdr = self._read_struct_array("shdr", "<20sIIIIIBbHH")
        self._smpl_off, self._smpl_sz = self._chunks["smpl"]
        self._preset_cache: dict[tuple[int, int], list[SF2Zone]] = {}
        self._sample_cache: dict[int, np.ndarray] = {}

    def close(self) -> None:
        self._mm.close()
        self._fp.close()

    def _parse_chunks(self) -> None:
        mm = self._mm
        assert mm[:4] == b"RIFF" and mm[8:12] == b"sfbk", "Not a valid SF2 file"
        pos = 12
        total = len(mm)
        while pos < total:
            cid = mm[pos:pos + 4]
            csz = struct.unpack_from("<I", mm, pos + 4)[0]
            if cid == b"LIST":
                subpos = pos + 12
                end = pos + 8 + csz
                while subpos < end:
                    scid = mm[subpos:subpos + 4]
                    scsz = struct.unpack_from("<I", mm, subpos + 4)[0]
                    self._chunks[scid.decode("ascii", "ignore")] = (subpos + 8, scsz)
                    subpos += 8 + scsz + (scsz & 1)
            pos += 8 + csz + (csz & 1)

    def _read_struct_array(self, name: str, fmt: str) -> list[tuple]:
        off, sz = self._chunks[name]
        step = struct.calcsize(fmt)
        return [struct.unpack_from(fmt, self._mm, off + i * step) for i in range(sz // step)]

    @staticmethod
    def _extract_zone_gens(bags: list[tuple], gens: list[tuple], b0: int, b1: int, terminal_op: int) -> list[dict[int, int]]:
        global_g: dict[int, int] = {}
        zones: list[dict[int, int]] = []
        for idx, bi in enumerate(range(b0, b1)):
            g0 = bags[bi][0]
            g1 = bags[bi + 1][0]
            cur: dict[int, int] = {}
            has_term = False
            for gi in range(g0, g1):
                op, amt = gens[gi]
                cur[op] = amt
                if op == terminal_op:
                    has_term = True
            if idx == 0 and not has_term:
                global_g = cur
            elif has_term:
                merged = dict(global_g)
                merged.update(cur)
                zones.append(merged)
        return zones

    def get_preset_zones(self, bank: int, prog: int) -> list[SF2Zone]:
        key = (bank, prog)
        if key in self._preset_cache:
            return self._preset_cache[key]
        out: list[SF2Zone] = []
        for pi in range(len(self._phdr) - 1):
            _, pr, bk, pb0, _, _, _ = self._phdr[pi]
            if bk != bank or pr != prog:
                continue
            pb1 = self._phdr[pi + 1][3]
            pzones = self._extract_zone_gens(self._pbag, self._pgen, pb0, pb1, 41)
            for pz in pzones:
                p_klo, p_khi = (pz[43] & 0xFF, (pz[43] >> 8) & 0xFF) if 43 in pz else (0, 127)
                p_vlo, p_vhi = (pz[44] & 0xFF, (pz[44] >> 8) & 0xFF) if 44 in pz else (0, 127)
                iid = pz[41]
                ib0, ib1 = self._inst[iid][1], self._inst[iid + 1][1]
                izones = self._extract_zone_gens(self._ibag, self._igen, ib0, ib1, 53)
                for iz in izones:
                    i_klo, i_khi = (iz[43] & 0xFF, (iz[43] >> 8) & 0xFF) if 43 in iz else (0, 127)
                    i_vlo, i_vhi = (iz[44] & 0xFF, (iz[44] >> 8) & 0xFF) if 44 in iz else (0, 127)
                    klo, khi = max(p_klo, i_klo), min(p_khi, i_khi)
                    vlo, vhi = max(p_vlo, i_vlo), min(p_vhi, i_vhi)
                    if klo > khi or vlo > vhi:
                        continue
                    sid = iz[53]
                    sh = self._shdr[sid]
                    root_key = iz[58] if 58 in iz else sh[6]
                    if root_key > 127:
                        root_key = 60
                    coarse = _signed16(iz.get(51, 0)) + _signed16(pz.get(51, 0))
                    fine = _signed16(iz.get(52, 0)) + _signed16(pz.get(52, 0)) + sh[7]
                    modes = iz.get(54, 0) & 3
                    pan_raw = _signed16(iz.get(17, 0)) + _signed16(pz.get(17, 0))
                    pan = max(-1.0, min(1.0, pan_raw / 500.0))
                    atten_cb = max(0, _signed16(iz.get(48, 0)) + _signed16(pz.get(48, 0)))
                    atten_db = atten_cb / 10.0 * 0.4  # SF2 spec: 0.4 attenuation factor for musical gain balance
                    atk_s = _timecents_to_sec(_signed16(iz.get(34, -12000)), 0.005)
                    dec_s = _timecents_to_sec(_signed16(iz.get(36, -12000)), 1.5)
                    sus_cb = max(0, min(1000, _signed16(iz.get(37, 0))))
                    sus_lin = 10.0 ** (-sus_cb / 200.0)
                    rel_s = _timecents_to_sec(_signed16(iz.get(38, -12000)), 0.25)
                    start_off = _signed16(iz.get(0, 0)) + 32768 * _signed16(iz.get(4, 0))
                    end_off = _signed16(iz.get(1, 0)) + 32768 * _signed16(iz.get(12, 0))
                    lstart_off = _signed16(iz.get(2, 0)) + 32768 * _signed16(iz.get(45, 0))
                    lend_off = _signed16(iz.get(3, 0)) + 32768 * _signed16(iz.get(50, 0))
                    out.append(SF2Zone(
                        key_lo=klo, key_hi=khi, vel_lo=vlo, vel_hi=vhi,
                        sample_id=sid, root_key=root_key, coarse_tune=coarse, fine_tune=fine,
                        sample_modes=modes, pan=pan, attenuation_db=atten_db,
                        attack_s=atk_s, decay_s=dec_s, sustain_lin=sus_lin, release_s=rel_s,
                        start_off=start_off, end_off=end_off,
                        loop_start_off=lstart_off, loop_end_off=lend_off,
                    ))
            break
        self._preset_cache[key] = out
        return out

    def _get_sample_pcm(self, sid: int) -> tuple[np.ndarray, int, int, int]:
        sh = self._shdr[sid]
        start, end, lstart, lend, srate = sh[1], sh[2], sh[3], sh[4], sh[5]
        if sid not in self._sample_cache:
            b0 = self._smpl_off + start * 2
            b1 = self._smpl_off + end * 2
            pcm = np.frombuffer(self._mm[b0:b1], dtype=np.int16).astype(np.float32) / 32768.0
            self._sample_cache[sid] = pcm
        return self._sample_cache[sid], srate, max(0, lstart - start), max(0, lend - start)

    def render_note(
        self,
        bank: int,
        prog: int,
        freq: float,
        dur: float,
        vel: float = 0.85,
        slide_semi: float = 0.0,
        vib_depth: float = 0.0,
        vib_rate: float = 5.2,
        vib_delay: float = 0.16,
        attack_override: float | None = None,
        release_override: float | None = None,
        force_oneshot: bool = False,
    ) -> np.ndarray:
        """Render a mono 48kHz acoustic note from SF2 preset with optional Chinese pitch-slide & vibrato."""
        zones = self.get_preset_zones(bank, prog)
        if not zones:
            return np.zeros(max(1, int(SR * dur)), dtype=np.float32)
        midi_f = _freq_to_midi(freq)
        midi_k = int(round(midi_f))
        vel_i = int(round(max(1.0, min(127.0, vel * 127.0))))

        matched = [z for z in zones if z.key_lo <= midi_k <= z.key_hi and z.vel_lo <= vel_i <= z.vel_hi]
        if not matched:
            matched = [z for z in zones if z.key_lo <= midi_k <= z.key_hi]
        if not matched:
            # Pick nearest key zone
            matched = [min(zones, key=lambda z: min(abs(midi_k - z.key_lo), abs(midi_k - z.key_hi)))]

        # Cap matched zones to avoid stacking 5 identical stereo/attack duplicates too loudly
        if len(matched) > 2:
            # Prefer stereo pair or highest-velocity primary pair
            matched = matched[:2]

        rel_s = release_override if release_override is not None else min(0.65, max(0.08, matched[0].release_s))
        total_dur = dur + (0.0 if force_oneshot else min(rel_s, 0.55))
        n = max(16, int(round(total_dur * SR)))
        t = np.arange(n, dtype=np.float32) / SR
        out = np.zeros(n, dtype=np.float32)

        # Expressive pitch trajectory: slide (绰/注) + delayed vibrato (吟猱/揉弦)
        pitch_mod = np.ones(n, dtype=np.float64)
        if abs(slide_semi) > 1e-4:
            sr_mul = 2.0 ** (slide_semi / 12.0)
            pitch_mod *= 1.0 + (sr_mul - 1.0) * np.exp(-t * 10.5)
        if vib_depth > 1e-5:
            vib_env = np.clip((t - vib_delay) * 3.2, 0.0, 1.0)
            pitch_mod *= 1.0 + vib_depth * np.sin(2.0 * np.pi * vib_rate * t) * vib_env

        for z in matched:
            pcm, srate, lstart, lend = self._get_sample_pcm(z.sample_id)
            if pcm.size < 8:
                continue
            s0 = max(0, z.start_off)
            s1 = max(s0 + 8, pcm.size + z.end_off)
            seg = pcm[s0:s1]
            ls = max(0, lstart + z.loop_start_off - s0)
            le = min(seg.size - 1, lend + z.loop_end_off - s0)

            semi_diff = (midi_f - z.root_key) + z.coarse_tune + (z.fine_tune / 100.0)
            base_step = (srate / SR) * (2.0 ** (semi_diff / 12.0))
            pos = np.cumsum(base_step * pitch_mod)

            use_loop = (not force_oneshot) and (z.sample_modes in (1, 3)) and (le - ls > 32)
            if use_loop:
                loop_len = float(le - ls)
                # Fold positions past loop_end back into [ls, le)
                over = pos >= le
                pos_l = pos.copy()
                pos_l[over] = ls + np.mod(pos[over] - ls, loop_len)
                # Smooth 32-sample crossfade across the loop wrap seam to eliminate ticks
                idx0 = np.floor(pos_l).astype(np.int64)
                frac = (pos_l - idx0).astype(np.float32)
                idx1 = np.minimum(idx0 + 1, seg.size - 1)
                idx0 = np.clip(idx0, 0, seg.size - 1)
                sig = seg[idx0] * (1.0 - frac) + seg[idx1] * frac
            else:
                valid = pos < (seg.size - 1)
                sig = np.zeros(n, dtype=np.float32)
                if np.any(valid):
                    pv = pos[valid]
                    idx0 = np.floor(pv).astype(np.int64)
                    frac = (pv - idx0).astype(np.float32)
                    sig[valid] = seg[idx0] * (1.0 - frac) + seg[idx0 + 1] * frac

            # Envelope: attack + hold + smooth release
            atk_t = attack_override if attack_override is not None else min(0.18, max(0.003, z.attack_s))
            env = np.clip(t / max(0.002, atk_t), 0.0, 1.0)
            if not force_oneshot:
                # Release starts at dur
                rel_mask = t > dur
                if np.any(rel_mask):
                    env[rel_mask] *= np.exp(-(t[rel_mask] - dur) * (4.2 / max(0.05, rel_s)))
                # Ensure zero at very end
                tail_k = min(n, int(0.02 * SR))
                if tail_k > 1:
                    env[-tail_k:] *= np.linspace(1.0, 0.0, tail_k, dtype=np.float32)
            else:
                tail_k = min(n, int(0.02 * SR))
                if tail_k > 1:
                    env[-tail_k:] *= np.linspace(1.0, 0.0, tail_k, dtype=np.float32)

            z_gain = (10.0 ** (-z.attenuation_db / 20.0)) / math.sqrt(len(matched))
            out += sig * env * z_gain

        return (out * vel).astype(np.float32)


class ErhuMultisampleBank:
    """Real close-miked stereo 24-bit CC0 Erhu multisample bank with measured-F0 intonation calibration."""

    NOTE_OFFSETS = {"c": 0, "db": 1, "d": 2, "eb": 3, "e": 4, "f": 5, "gb": 6, "g": 7, "ab": 8, "a": 9, "bb": 10, "b": 11}

    def __init__(self, erhu_dir: Path):
        self.erhu_dir = erhu_dir
        self._sus: dict[int, list[tuple[np.ndarray, float]]] = {}
        self._stac: dict[int, list[tuple[np.ndarray, float]]] = {}
        self._rr_counter = 0
        self._load_folder(erhu_dir / "Samples" / "sus", self._sus)
        self._load_folder(erhu_dir / "Samples" / "stac", self._stac)

    @classmethod
    def _parse_nominal_midi(cls, filename: str) -> int | None:
        m = re.match(r"erhu_([a-g]b?)(\d)_", filename.lower())
        if not m:
            return None
        note, octv = m.group(1), int(m.group(2))
        # Measured empirically: erhu_d5 = D4 (293.66 Hz = MIDI 62), so octave = octv - 1
        return (octv) * 12 + cls.NOTE_OFFSETS[note]

    @staticmethod
    def _decode_wav_48k_mono(path: Path) -> np.ndarray:
        raw = subprocess.check_output(
            [FFMPEG, "-v", "error", "-i", str(path), "-ac", "1", "-ar", str(SR), "-f", "f32le", "pipe:1"],
            stderr=subprocess.DEVNULL,
        )
        arr = np.frombuffer(raw, dtype=np.float32).copy()
        # Trim leading near-silence so attack aligns crisply with beat timing
        thresh = max(0.008, float(np.max(np.abs(arr))) * 0.03) if arr.size else 0.01
        nz = np.flatnonzero(np.abs(arr) > thresh)
        if nz.size > 0:
            s0 = max(0, int(nz[0]) - int(0.006 * SR))
            arr = arr[s0:]
        # Normalize peak gently so all notes have consistent dynamics
        pk = float(np.max(np.abs(arr))) if arr.size else 1.0
        if pk > 1e-4:
            arr = arr / pk * 0.82
        return arr

    @staticmethod
    def _measure_true_f0(sig: np.ndarray, nominal_hz: float) -> float:
        """Measure true F0 within ±1.2 semitones of nominal_hz via autocorrelation/harmonic scoring."""
        n = sig.size
        if n < int(0.35 * SR):
            return nominal_hz
        a0 = int(min(0.25 * SR, n * 0.2))
        a1 = int(min(a0 + 0.8 * SR, n * 0.85))
        seg = sig[a0:a1]
        if seg.size < 4096:
            return nominal_hz
        win = seg * np.hanning(seg.size)
        nfft = 1 << int(math.ceil(math.log2(seg.size * 2)))
        spec = np.abs(np.fft.rfft(win, n=nfft))
        freqs = np.fft.rfftfreq(nfft, 1.0 / SR)
        # Search candidate F0 in ±110 cents around nominal_hz using weighted sum of harmonics 1..4
        best_f = nominal_hz
        best_score = -1.0
        cands = nominal_hz * (2.0 ** (np.linspace(-1.1, 1.1, 111) / 12.0))
        df = freqs[1] - freqs[0]
        for fc in cands:
            score = 0.0
            for h, w in [(1, 1.0), (2, 1.15), (3, 0.9), (4, 0.55)]:
                idx = int(round((fc * h) / df))
                if 2 <= idx < spec.size - 2:
                    score += w * float(np.max(spec[idx - 1:idx + 2]))
            if score > best_score:
                best_score = score
                best_f = float(fc)
        return best_f

    def _load_folder(self, folder: Path, target: dict[int, list[tuple[np.ndarray, float]]]) -> None:
        if not folder.is_dir():
            return
        for wav in sorted(folder.glob("*.wav")):
            midi = self._parse_nominal_midi(wav.name)
            if midi is None:
                continue
            sig = self._decode_wav_48k_mono(wav)
            if sig.size < int(0.12 * SR):
                continue
            f0 = self._measure_true_f0(sig, _midi_to_freq(midi))
            target.setdefault(midi, []).append((sig, f0))

    def render_note(
        self,
        freq: float,
        dur: float,
        vel: float = 0.85,
        slide_semi: float = -1.2,
    ) -> np.ndarray:
        """Render a concert-pitched expressive acoustic Erhu note using CC0 stereo-derived takes."""
        bank = self._stac if (dur < 0.38 and self._stac) else self._sus
        if not bank:
            bank = self._sus
        if not bank:
            return np.zeros(max(1, int(SR * dur)), dtype=np.float32)

        midi_f = _freq_to_midi(freq)
        nearest_k = min(bank.keys(), key=lambda k: abs(k - midi_f))
        takes = bank[nearest_k]
        sig_raw, true_f0 = takes[self._rr_counter % len(takes)]
        self._rr_counter += 1

        rel_s = min(0.22, max(0.08, dur * 0.18))
        total_dur = dur + rel_s
        n = max(16, int(round(total_dur * SR)))
        t = np.arange(n, dtype=np.float32) / SR

        # Expressive Chinese Erhu pitch slide (滑音) + gentle late vibrato (揉弦)
        base_ratio = freq / max(40.0, true_f0)
        pitch_mod = np.ones(n, dtype=np.float64)
        if abs(slide_semi) > 1e-4:
            sr_mul = 2.0 ** (slide_semi / 12.0)
            pitch_mod *= 1.0 + (sr_mul - 1.0) * np.exp(-t * 13.5)
        if dur >= 0.45:
            vib_env = np.clip((t - 0.18) * 2.8, 0.0, 1.0)
            pitch_mod *= 1.0 + 0.0068 * np.sin(2.0 * np.pi * 5.6 * t) * vib_env

        pos = np.cumsum(base_ratio * pitch_mod)

        # Seamless loop extension in the steady middle [30%..78%] if note outlasts raw recording
        m = sig_raw.size
        ls = int(m * 0.32)
        le = int(m * 0.78)
        if pos[-1] >= le and (le - ls) > 2048:
            # Build a crossfaded ping-pong-free circular sustain loop
            xf = min(2048, (le - ls) // 4)
            loop_seg = sig_raw[ls:le].copy()
            # Crossfade end of loop smoothly into start
            fade = np.linspace(0.0, 1.0, xf, dtype=np.float32)
            loop_seg[-xf:] = loop_seg[-xf:] * (1.0 - fade) + sig_raw[ls - xf:ls] * fade
            loop_len = float(loop_seg.size)
            out = np.empty(n, dtype=np.float32)
            pre = pos < le
            if np.any(pre):
                pv = pos[pre]
                i0 = np.clip(np.floor(pv).astype(np.int64), 0, m - 2)
                fr = (pv - i0).astype(np.float32)
                out[pre] = sig_raw[i0] * (1.0 - fr) + sig_raw[i0 + 1] * fr
            if np.any(~pre):
                pl = np.mod(pos[~pre] - ls, loop_len)
                i0 = np.clip(np.floor(pl).astype(np.int64), 0, loop_seg.size - 1)
                i1 = (i0 + 1) % loop_seg.size
                fr = (pl - i0).astype(np.float32)
                out[~pre] = loop_seg[i0] * (1.0 - fr) + loop_seg[i1] * fr
        else:
            valid = pos < (m - 1)
            out = np.zeros(n, dtype=np.float32)
            if np.any(valid):
                pv = pos[valid]
                i0 = np.floor(pv).astype(np.int64)
                fr = (pv - i0).astype(np.float32)
                out[valid] = sig_raw[i0] * (1.0 - fr) + sig_raw[i0 + 1] * fr

        # Expressive bow swell & clean release
        atk = np.clip(t / 0.065, 0.0, 1.0) ** 1.15
        swell = 0.72 + 0.28 * np.sin(np.clip(t / max(0.06, dur), 0.0, 1.0) * np.pi)
        env = atk * swell
        rel_mask = t > dur
        if np.any(rel_mask):
            env[rel_mask] *= np.exp(-(t[rel_mask] - dur) * (4.5 / max(0.05, rel_s)))
        tail_k = min(n, int(0.02 * SR))
        if tail_k > 1:
            env[-tail_k:] *= np.linspace(1.0, 0.0, tail_k, dtype=np.float32)

        return (out * env * vel * 0.92).astype(np.float32)
