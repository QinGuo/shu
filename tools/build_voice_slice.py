#!/usr/bin/env python3
"""Build the First Playable In-Game Streaming Voice Slice for 《蜀道侠客行》.

Uses:
  - 13 read-only Golden Anchor WAVs frozen under .local/voice_bible/anchors/
  - openbmb/VoxCPM2 Controllable Voice Cloning with cached prompt latents
  - 48kHz mono Ogg Vorbis (`libvorbis -q:a 3`) for native Godot 4.7 AudioStreamOggVorbis
  - Automated librosa.pyin anti-夹子音 F0 gate for female speakers + RMS 0.095 normalization
  - Exact MD5[:12] keys matching Chapter1StoryTheatreOverlay display texts

Outputs:
  - .local/voices/<clip_id>.ogg
  - .local/voices/manifest.json
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import time
from pathlib import Path

import librosa
import numpy as np
import soundfile as sf
import torch

# PyTorch 2.16 removed legacy torch.jit.script; provide a no-op decorator shim for eager CPU inference.
if not hasattr(torch.jit, "script"):
    def _jit_script_shim(obj=None, *args, **kwargs):
        return obj if obj is not None else (lambda fn: fn)
    torch.jit.script = _jit_script_shim

from voxcpm import VoxCPM

ROOT = Path(__file__).resolve().parents[1]
ANCHORS_DIR = ROOT / ".local" / "voice_bible" / "anchors"
OUT_DIR = ROOT / ".local" / "voices"
FFMPEG = "/usr/bin/ffmpeg"
REPO_ID = "openbmb/VoxCPM2"

CFG_VALUE = 2.0
INFERENCE_TIMESTEPS = 8
TARGET_RMS = 0.095
PEAK_LIMIT = 0.92
FEMALE_SPEAKERS = {"chuxi", "xiaotang", "hongying", "tinglan", "xie_qingqiu"}
FEMALE_MAX_F0 = 255.0

DEFAULT_CONTROLS = {
    "narrator": "语气醇厚温和，如雨夜茶寮娓娓道来，不急不躁",
    "jiang": "语气平实真诚，自然清朗",
    "ye_zhixian": "语气慈和从容，语速舒缓沉稳",
    "tinglan": "语气冷静干练，克制利落",
    "xiaotang": "正常中音真声，明快利落不尖细",
    "yunzhou": "语气儒雅平和，条理分明",
    "uncle_guantao": "语气浑厚实在，中气十足",
    "chuxi": "真声自然平和，沉静克制不拔高",
    "hongying": "语气明快豪爽，大气坦荡",
    "xiaozhige": "语气威严深沉，庄重克制",
    "moxiaosheng": "语气散漫戏谑，似笑非笑",
    "lu_chenzhou": "语气浑厚阳刚，干脆痛快",
    "xie_qingqiu": "真声温润沉静，从容淡雅",
}

STORY_CH1_INITIATION_BEATS = [
    ("叶知闲", "dialogue", "晨雾散尽，蜀山山门青石阶前松风微动。掌门叶知闲含笑点头：「江砚秋，自今日起你正式入我蜀山门墙，授你青松木剑一柄。」"),
    ("沈听岚", "dialogue", "大师姐沈听岚提剑上前含笑示意：「往后晨课练剑、闯阵破敌，若需护翼合击，随时唤我同阵。」"),
    ("唐小棠 · 顾云舟", "dialogue", "唐小棠晃着青囊药箱笑闹，顾云舟轻摇折扇在旁附和：「山门六艺茶会、药谷山泉，还有川蜀成都与江南杭州的传闻，正等你一一游历！」"),
    ("叶知闲", "dialogue", "叶知闲温声问道：「拜师入门之际，须立下第一道剑心志向。少侠且择定今日习武路数，日后出蜀入江湖便以此为基！」"),
]

BATTLE_BARKS: list[tuple[str, str, str, str]] = [
    ("bark_jiang_sig", "jiang", "果断沉稳出剑低喝", "青松守正，这一剑绝不退！"),
    ("bark_jiang_ult", "jiang", "热血高昂，拔剑破阵高喝", "松风归元，剑破万法！"),
    ("bark_chuxi_yanyu", "chuxi", "气息扎实沉稳，不高声嘶吼，真声干净果断", "这一次不再躲在伞下了。清澜出鞘，烟雨归荷。"),
    ("bark_chuxi_gushan", "chuxi", "真声清澈沉静，轻巧果断", "清风卷荷，护住身侧之人。"),
    ("bark_hongying_chihuang", "hongying", "豪迈飒爽，充满爆发力地破阵高喝", "赤卫长枪，寸步不让！破阵！"),
    ("bark_hongying_liuhuo", "hongying", "明快利落，爽辣出刀", "尝尝锦里双刀的火候！"),
    ("bark_tinglan_skill", "tinglan", "冷静干练，沉稳护阵低喝", "你左翼三步，有我的寒霜剑！"),
    ("bark_xiaotang_skill", "xiaotang", "正常中音真声，明快利落不尖细", "百草银针，替你稳住气脉。"),
    ("bark_yunzhou_skill", "yunzhou", "从容沉着，儒雅落子破招", "生门已算清，落笔破阵。"),
    ("bark_guantao_awaken", "uncle_guantao", "浑厚爽朗，长辈试剑沉喝", "小家伙不错，接师叔这记青松真传！"),
    ("bark_xiaozhige_seal", "xiaozhige", "威严深沉如古钟，庄重不狂躁", "止戈为武，收兵定气。"),
    ("bark_moxiaosheng_phantom", "moxiaosheng", "似笑非笑，冷嘲跌宕", "撕下画皮时，唱的不都是同一出荒唐戏？"),
    ("bark_luchenzhou_awaken", "lu_chenzhou", "浑厚阳刚，痛快豪迈", "痛快！万里桥头接我十成重刀！"),
    ("bark_xieqingqiu_awaken", "xie_qingqiu", "从容清雅女中音，不疾不徐", "烟雨起势，跟紧我这十招步法。"),
]


def md5_12(text: str) -> str:
    return hashlib.md5(text.strip().encode("utf-8")).hexdigest()[:12]


def strip_brackets(text: str) -> str:
    return re.sub(r"[「」『』]", "", text).strip()


def map_dialogue_speaker(speaker_lbl: str) -> tuple[str, str]:
    s = speaker_lbl.strip()
    if "青衣老丈" in s or "叶知闲" in s:
        return "ye_zhixian", DEFAULT_CONTROLS["ye_zhixian"]
    if "沈听岚" in s:
        return "tinglan", DEFAULT_CONTROLS["tinglan"]
    if "唐小棠" in s:
        return "xiaotang", DEFAULT_CONTROLS["xiaotang"]
    if "顾云舟" in s:
        return "yunzhou", DEFAULT_CONTROLS["yunzhou"]
    if "周师傅" in s:
        return "uncle_guantao", "语气温厚朴实，像关照自家晚辈的老木匠"
    if "余观涛" in s:
        return "uncle_guantao", DEFAULT_CONTROLS["uncle_guantao"]
    if "林楚汐" in s:
        return "chuxi", DEFAULT_CONTROLS["chuxi"]
    if "祝红缨" in s:
        return "hongying", DEFAULT_CONTROLS["hongying"]
    if "萧止戈" in s:
        return "xiaozhige", DEFAULT_CONTROLS["xiaozhige"]
    if "莫笑生" in s:
        return "moxiaosheng", DEFAULT_CONTROLS["moxiaosheng"]
    if "陆沉舟" in s:
        return "lu_chenzhou", DEFAULT_CONTROLS["lu_chenzhou"]
    if "谢清秋" in s:
        return "xie_qingqiu", DEFAULT_CONTROLS["xie_qingqiu"]
    return "narrator", DEFAULT_CONTROLS["narrator"]


def make_story_job(clip_id: str, scene_id: str, beat_idx: int, speaker_lbl: str, kind: str, display_text: str) -> dict:
    # Special Case 1:冯六 short quote inside long stage action -> narrator reads full paragraph
    if scene_id == "story_ch0_breakout" and beat_idx == 1:
        return {
            "clip_id": clip_id,
            "display_text": display_text,
            "scene_id": scene_id,
            "segments": [("narrator", DEFAULT_CONTROLS["narrator"], strip_brackets(display_text))],
        }
    # Special Case 2: Joint 唐小棠 · 顾云舟 duet beats
    if "唐小棠" in speaker_lbl and "顾云舟" in speaker_lbl:
        quotes = re.findall(r"「([^」]+)」", display_text)
        joined = quotes[0] if quotes else strip_brackets(display_text)
        if "！" in joined:
            p1, p2 = joined.split("！", 1)
            p1 = p1.strip() + "！"
            p2 = p2.strip()
        elif "，" in joined:
            p1, p2 = joined.split("，", 1)
            p1 = p1.strip() + "。"
            p2 = p2.strip()
        else:
            p1, p2 = joined, ""
        segs = [("xiaotang", DEFAULT_CONTROLS["xiaotang"], p1)]
        if p2:
            segs.append(("yunzhou", DEFAULT_CONTROLS["yunzhou"], p2))
        return {
            "clip_id": clip_id,
            "display_text": display_text,
            "scene_id": scene_id,
            "segments": segs,
        }
    if kind == "narration":
        return {
            "clip_id": clip_id,
            "display_text": display_text,
            "scene_id": scene_id,
            "segments": [("narrator", DEFAULT_CONTROLS["narrator"], strip_brackets(display_text))],
        }
    if kind == "monologue":
        return {
            "clip_id": clip_id,
            "display_text": display_text,
            "scene_id": scene_id,
            "segments": [("jiang", "语气低缓内省，略带思考与决意", strip_brackets(display_text))],
        }
    # Regular dialogue: extract spoken quotes inside 「...」
    quotes = [q.strip() for q in re.findall(r"「([^」]+)」", display_text) if q.strip()]
    if not quotes:
        return {
            "clip_id": clip_id,
            "display_text": display_text,
            "scene_id": scene_id,
            "segments": [("narrator", DEFAULT_CONTROLS["narrator"], strip_brackets(display_text))],
        }
    spk, ctrl = map_dialogue_speaker(speaker_lbl)
    return {
        "clip_id": clip_id,
        "display_text": display_text,
        "scene_id": scene_id,
        "segments": [(spk, ctrl, " ".join(quotes))],
    }


def collect_jobs() -> list[dict]:
    jobs: list[dict] = []

    def add_scene_from_json(json_path: Path, scene_id: str, short_prefix: str) -> None:
        doc = json.loads(json_path.read_text(encoding="utf-8"))
        sc = doc["scenes"][scene_id]
        for bi, beat in enumerate(sc.get("beats", [])):
            spk = str(beat.get("speaker", ""))
            kind = str(beat.get("kind", "dialogue"))
            base_txt = str(beat.get("text", "")).strip()
            if base_txt:
                jobs.append(make_story_job(f"{short_prefix}_b{bi:02d}", scene_id, bi, spk, kind, base_txt))
            ov = beat.get("origin_variants")
            if isinstance(ov, dict):
                for orig_k, orig_txt in ov.items():
                    ot = str(orig_txt).strip()
                    if ot and ot != base_txt:
                        jobs.append(make_story_job(f"{short_prefix}_b{bi:02d}_{orig_k}", scene_id, bi, spk, kind, ot))

    ch0_path = ROOT / "trunk" / "chapters" / "ch00_teahouse_rain.json"
    ch1_path = ROOT / "trunk" / "chapters" / "ch01_shushan_initiation.json"
    add_scene_from_json(ch0_path, "story_ch0_teahouse_open", "ch0_open")
    add_scene_from_json(ch0_path, "story_ch0_breakout", "ch0_break")
    add_scene_from_json(ch0_path, "story_ch0_oath_and_dawn", "ch0_oath")
    add_scene_from_json(ch0_path, "story_ch0_mist_pass", "ch0_mist")

    for bi, (spk, kind, txt) in enumerate(STORY_CH1_INITIATION_BEATS):
        jobs.append(make_story_job(f"ch1_init_b{bi:02d}", "story_shushan_initiation", bi, spk, kind, txt))

    add_scene_from_json(ch1_path, "story_ch1_baishi_post_ch0", "ch1_baishi")

    for clip_id, spk, ctrl, text in BATTLE_BARKS:
        jobs.append({
            "clip_id": clip_id,
            "display_text": None,
            "scene_id": "battle_bark",
            "segments": [(spk, ctrl, text)],
        })

    return jobs


def normalize_rms(wav: np.ndarray, target_rms: float = TARGET_RMS, peak_limit: float = PEAK_LIMIT) -> np.ndarray:
    arr = np.asarray(wav, dtype=np.float32).squeeze()
    rms = float(np.sqrt(np.mean(np.square(arr)))) if arr.size else 0.0
    if rms > 1e-6:
        arr = arr * (target_rms / rms)
    peak = float(np.max(np.abs(arr))) if arr.size else 0.0
    if peak > peak_limit:
        arr = arr * (peak_limit / peak)
    return arr.astype(np.float32)


def measure_f0(wav: np.ndarray, sr: int) -> float:
    y = np.asarray(wav, dtype=np.float32).squeeze()
    y_24 = librosa.resample(y, orig_sr=sr, target_sr=24000) if sr != 24000 else y
    f0, _, _ = librosa.pyin(y_24, fmin=80, fmax=420, sr=24000)
    valid = f0[~np.isnan(f0)]
    return float(np.median(valid)) if valid.size else 0.0


def encode_vorbis_ogg(wav_arr: np.ndarray, sr: int, out_ogg: Path) -> tuple[float, float, float]:
    tmp_wav = out_ogg.with_suffix(".tmp.wav")
    arr = normalize_rms(wav_arr, TARGET_RMS, PEAK_LIMIT)
    rms = float(np.sqrt(np.mean(np.square(arr)))) if arr.size else 0.0
    dur = float(arr.size) / float(sr)
    if dur < 0.45 or rms < 0.03:
        raise RuntimeError(f"Audio sanity check failed for {out_ogg.name}: dur={dur:.2f}s rms={rms:.4f}")
    sf.write(str(tmp_wav), arr, sr, subtype="FLOAT")
    subprocess.run(
        [FFMPEG, "-y", "-hide_banner", "-loglevel", "error",
         "-i", str(tmp_wav), "-ac", "1", "-ar", str(sr),
         "-c:a", "libvorbis", "-q:a", "3", str(out_ogg)],
        check=True,
    )
    tmp_wav.unlink(missing_ok=True)
    return dur, rms, out_ogg.stat().st_size / 1024.0


def synth_segment(model: VoxCPM, prompt_cache_map: dict, spk: str, ctrl: str, spoken_text: str, sr: int, base_seed: int) -> tuple[np.ndarray, float]:
    if spk not in prompt_cache_map:
        anchor_p = ANCHORS_DIR / f"{spk}_anchor.wav"
        if not anchor_p.is_file():
            raise FileNotFoundError(f"Locked anchor WAV missing: {anchor_p}")
        prompt_cache_map[spk] = model.tts_model.build_prompt_cache(reference_wav_path=str(anchor_p))
    p_cache = prompt_cache_map[spk]
    target_text = f"({ctrl}){spoken_text}" if ctrl else spoken_text

    max_tries = 3 if spk in FEMALE_SPEAKERS else 1
    best_wav: np.ndarray | None = None
    best_f0 = 999.0

    for attempt in range(max_tries):
        torch.manual_seed(base_seed + attempt * 17)
        wav_t, _, _ = model.tts_model.generate_with_prompt_cache(
            target_text=target_text,
            prompt_cache=p_cache,
            inference_timesteps=INFERENCE_TIMESTEPS,
            cfg_value=CFG_VALUE,
            retry_badcase=True,
        )
        arr = np.asarray(wav_t.squeeze().cpu().numpy(), dtype=np.float32)
        if spk in FEMALE_SPEAKERS:
            f0 = measure_f0(arr, sr)
            if best_wav is None or f0 < best_f0:
                best_wav = arr
                best_f0 = f0
            if 100.0 <= f0 <= FEMALE_MAX_F0:
                return arr, f0
            print(f"      [F0 gate retry {attempt+1}/{max_tries}] {spk} F0={f0:.1f}Hz > {FEMALE_MAX_F0}Hz", flush=True)
        else:
            return arr, 0.0

    assert best_wav is not None
    return best_wav, best_f0


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--no-resume", action="store_true", help="Re-synthesize even if clip .ogg already exists.")
    parser.add_argument("--only", type=str, default="", help="Comma-separated clip_ids to synthesize.")
    args = parser.parse_args()

    only_set = {x.strip() for x in args.only.split(",") if x.strip()}
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    jobs = collect_jobs()
    print(f"Collected {len(jobs)} voice slice jobs.", flush=True)

    manifest_path = OUT_DIR / "manifest.json"
    prev_clips: dict[str, dict] = {}
    if manifest_path.is_file():
        old_m = json.loads(manifest_path.read_text(encoding="utf-8"))
        prev_clips = dict(old_m.get("clips", {}))

    to_synth = []
    for j in jobs:
        cid = j["clip_id"]
        if only_set and cid not in only_set:
            continue
        ogg_p = OUT_DIR / f"{cid}.ogg"
        if not args.no_resume and ogg_p.is_file() and ogg_p.stat().st_size > 2048:
            continue
        to_synth.append(j)

    model: VoxCPM | None = None
    sr = 48000
    prompt_cache_map: dict = {}

    if to_synth:
        torch.set_num_threads(8)
        t_load = time.perf_counter()
        try:
            model = VoxCPM.from_pretrained(REPO_ID, load_denoiser=False, optimize=False, device="cpu", local_files_only=True)
        except Exception:
            model = VoxCPM.from_pretrained(REPO_ID, load_denoiser=False, optimize=False, device="cpu", local_files_only=False)
        sr = int(model.tts_model.sample_rate)
        print(f"VoxCPM2 loaded in {time.perf_counter() - t_load:.2f}s (sr={sr}), synthesizing {len(to_synth)} clips...", flush=True)
    else:
        print("All clips already present on disk — rebuilding manifest.json only.", flush=True)

    gap = np.zeros(int(sr * 0.28), dtype=np.float32)
    clips_meta: dict[str, dict] = {}
    text_md5_map: dict[str, str] = {}

    for idx, j in enumerate(jobs):
        cid = j["clip_id"]
        ogg_p = OUT_DIR / f"{cid}.ogg"
        disp_txt = j.get("display_text")
        if disp_txt:
            text_md5_map[md5_12(disp_txt)] = cid

        if (not args.no_resume and ogg_p.is_file() and ogg_p.stat().st_size > 2048) or (only_set and cid not in only_set):
            if cid in prev_clips:
                clips_meta[cid] = prev_clips[cid]
            elif ogg_p.is_file():
                info = sf.info(str(ogg_p))
                clips_meta[cid] = {
                    "speaker": j["segments"][0][0],
                    "scene_id": j["scene_id"],
                    "duration": round(float(info.duration), 2),
                    "kb": round(ogg_p.stat().st_size / 1024.0, 1),
                    "f0_hz": 0.0,
                }
            continue

        assert model is not None
        t0 = time.perf_counter()
        chunks: list[np.ndarray] = []
        f0_notes: list[float] = []
        for s_i, (spk, ctrl, spoken) in enumerate(j["segments"]):
            if chunks:
                chunks.append(gap)
            seg_arr, seg_f0 = synth_segment(model, prompt_cache_map, spk, ctrl, spoken, sr, 1000 + idx * 7 + s_i * 3)
            chunks.append(seg_arr)
            if seg_f0 > 0.0:
                f0_notes.append(round(seg_f0, 1))
        full_arr = np.concatenate(chunks)
        dur, rms, kb = encode_vorbis_ogg(full_arr, sr, ogg_p)
        synth_sec = time.perf_counter() - t0
        rtf = synth_sec / max(dur, 0.01)
        f0_val = f0_notes[0] if f0_notes else 0.0
        spk_label = "+".join(s[0] for s in j["segments"])
        print(
            f"[{idx+1:2d}/{len(jobs)}] {cid:26s} | {spk_label:16s} | dur={dur:5.2f}s | synth={synth_sec:5.1f}s (RTF {rtf:.2f}) | {kb:5.1f}KB"
            + (f" | F0={f0_val:.1f}Hz" if f0_val else ""),
            flush=True,
        )
        clips_meta[cid] = {
            "speaker": spk_label,
            "scene_id": j["scene_id"],
            "duration": round(dur, 2),
            "kb": round(kb, 1),
            "f0_hz": f0_val,
        }

    manifest = {
        "version": "v1",
        "codec": "libvorbis",
        "sample_rate": sr,
        "updated_at": time.strftime("%Y-%m-%d %H:%M:%S"),
        "clip_count": len(clips_meta),
        "text_md5": text_md5_map,
        "clips": clips_meta,
    }
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
    total_kb = sum(float(v.get("kb", 0.0)) for v in clips_meta.values())
    total_dur = sum(float(v.get("duration", 0.0)) for v in clips_meta.values())
    print(f"\n=== VOICE SLICE DONE: {len(clips_meta)} clips, {total_dur:.1f}s audio, {total_kb/1024.0:.2f} MB total -> {manifest_path} ===", flush=True)


if __name__ == "__main__":
    main()
