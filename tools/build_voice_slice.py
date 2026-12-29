#!/usr/bin/env python3
"""Build the Full Game Streaming Voice Pack for 《蜀道侠客行》.

Features:
  - 13 read-only Golden Anchor WAVs frozen under .local/voice_bible/anchors/
  - openbmb/VoxCPM2 Controllable Voice Cloning with cached prompt latents
  - Reading-order radio-drama segmenter (narrator reads stage prose + characters speak quotes)
  - spec_sig content-addressed caching & cross-job deduplication (prevents stale .ogg reuse)
  - --tier mainline|all covering all 10 trunk chapters (all 7 variant dicts), Ch0 early endings,
    14 battle barks, Ch6/Ch7 dynamic lines, Ch7 Promise Camp, legacy STORY_SCENES,
    Chengdu/Hangzhou Ten Views, and Shushan Stroll / Side Quests
  - 48kHz mono Ogg Vorbis (`libvorbis -q:a 3`) for native Godot 4.7 AudioStreamOggVorbis
  - Automated librosa.pyin anti-夹子音 F0 gate for female speakers + RMS 0.095 normalization
  - Exact MD5[:12] keys matching in-game display texts
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
import subprocess
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ANCHORS_DIR = ROOT / ".local" / "voice_bible" / "anchors"
OUT_DIR = ROOT / ".local" / "voices"
CACHE_DIR = ROOT / ".local" / "voice_cache"
SIG_DIR = CACHE_DIR / "sigs"
SEG_DIR = CACHE_DIR / "segs"
CORPUS_PATH = OUT_DIR / "corpus_export.json"
FFMPEG = "/usr/bin/ffmpeg"
REPO_ID = "openbmb/VoxCPM2"

CFG_VALUE = 2.0
INFERENCE_TIMESTEPS = 8
TARGET_RMS = 0.095
PEAK_LIMIT = 0.92
FEMALE_SPEAKERS = {"chuxi", "xiaotang", "hongying", "tinglan", "xie_qingqiu", "hua_qianluo", "shen_qiushui"}
FEMALE_MAX_F0 = 255.0

VARIANT_KEYS = (
    "origin_variants",
    "stance_variants",
    "oath_variants",
    "dark_high_variants",
    "promise_variants",
    "key_variants",
    "persona_variants",
)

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
    "situ_qingmo": "语气儒雅沉静，语速舒缓有书卷气",
    "li_cangya": "语气粗粝低沉，刚毅有力",
    "canglan_ke": "语气爽朗豪迈，清亮利落",
    "chisong_zi": "语气洪亮浑厚，豪爽热忱",
    "hua_qianluo": "真声自然偏低，干练冷艳不尖细",
    "pei_qingci": "语气清雅温润，从容有诗意",
    "liu_qianshang": "语气醇厚洒脱，豪迈微带笑意",
    "shen_qiushui": "真声沉静清润，淡雅不甜腻",
}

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
    ("bark_jiang_crash", "jiang", "果断沉稳，震退破阵低喝", "震退撞阵，破绽已开！"),
    ("bark_jiang_borrow", "jiang", "沉着冷峻，借力破敌", "借彼之刃，反破其阵！"),
    ("bark_jiang_banner_break", "jiang", "清朗果断，一剑破眼", "阵眼已破，敌势瓦解！"),
    ("bark_tinglan_duet", "tinglan", "冷静干练，剑随风至", "剑随风至，这一剑合得正好。"),
    ("bark_tinglan_guard", "tinglan", "沉稳护阵，寸步不退", "有我在侧，休想伤他分毫。"),
    ("bark_hongying_duet", "hongying", "明快豪爽，挺枪合击", "痛快，看我红缨破阵。"),
    ("bark_chuxi_duet", "chuxi", "真声沉静温润，从容合招", "清风拂荷，正好合你剑路。"),
    ("bark_xiaotang_duet", "xiaotang", "正常中音真声，语速平稳温和不尖细", "银针已落稳，趁此刻破他气门。"),
    ("bark_yunzhou_duet", "yunzhou", "儒雅沉着，落子破局", "棋眼既开，合击破局！"),
    ("bark_causality_jinli_tea", "uncle_guantao", "热情爽朗的川西茶肆掌柜高声助阵", "少侠接剑，滚茶泼过去喽！"),
]

PROSE_SPEAKER_CUES: list[tuple[tuple[str, ...], str]] = [
    (("江砚秋", "你顺口", "你站在", "你收起", "你接过", "你低声", "你轻声", "你笑道", "你开口", "你抱拳", "你拱手", "你咬牙"), "jiang"),
    (("沈秋水", "秋水姐"), "shen_qiushui"),
    (("司徒清墨", "清墨师兄", "司徒"), "situ_qingmo"),
    (("厉苍崖", "苍崖"), "li_cangya"),
    (("苍澜客", "苍澜"), "canglan_ke"),
    (("赤松子", "赤松"), "chisong_zi"),
    (("花千络", "花堂主", "千络"), "hua_qianluo"),
    (("裴清辞", "裴兄", "清辞"), "pei_qingci"),
    (("柳千盏", "柳先生", "千盏"), "liu_qianshang"),
    (("林楚汐", "楚汐", "林姑娘"), "chuxi"),
    (("祝红缨", "红缨", "祝掌柜"), "hongying"),
    (("沈听岚", "听岚", "沈师姐", "大师姐"), "tinglan"),
    (("叶知闲", "叶掌门", "老掌门", "叶先生", "青衫老丈", "青衣老丈"), "ye_zhixian"),
    (("顾云舟", "顾师弟", "云舟"), "yunzhou"),
    (("唐小棠", "小棠"), "xiaotang"),
    (("余观涛", "余师叔"), "uncle_guantao"),
    (("杜承简",), "yunzhou"),
    (("莫笑生", "笑面客"), "moxiaosheng"),
    (("萧止戈", "黑衣重剑"), "xiaozhige"),
    (("陆沉舟",), "lu_chenzhou"),
    (("谢清秋", "谢楼主"), "xie_qingqiu"),
    (("冯六", "缺耳青年", "缺耳小子"), "lu_chenzhou"),
    (("周师傅", "老木匠", "周老汉", "老船工", "老面摊主", "茶棚老板", "老纤夫", "掌柜", "老铁匠", "说书", "老伯", "老人", "酒剑老人", "老者", "药商", "药铺"), "uncle_guantao"),
    (("孩子", "台下众声", "台下"), "narrator"),
]


def md5_12(text: str) -> str:
    return hashlib.md5(text.strip().encode("utf-8")).hexdigest()[:12]


def spec_signature(segments: list[tuple[str, str, str]]) -> str:
    payload = json.dumps(segments, ensure_ascii=False, separators=(",", ":"))
    return hashlib.md5(payload.encode("utf-8")).hexdigest()[:12]


def count_cjk(text: str) -> int:
    return sum(1 for ch in text if "\u4e00" <= ch <= "\u9fff")


def sanitize_spoken_text(spk: str, text: str) -> str:
    s = re.sub(r"[「」『』]", "", text)
    s = re.sub(r"\s+", " ", s).strip()
    # Remove stray leading/trailing punctuation artifacts like "——" or "："
    s = re.sub(r"^[\s，,；;：:——\-—]+", "", s)
    s = re.sub(r"[\s，,；;：:——\-—]+$", "", s)
    # Anti-夹子音 safeguard: soften exclamation marks for young female speakers so F0 stays < 255 Hz.
    if spk in ("xiaotang", "chuxi", "hua_qianluo", "shen_qiushui"):
        s = s.replace("！", "。").replace("!", "。")
    return s.strip()


def map_dialogue_speaker(speaker_lbl: str) -> tuple[str, str]:
    s = speaker_lbl.strip()
    if any(k in s for k in ("青衣老丈", "青衫老丈", "叶知闲", "叶掌门", "师父")):
        return "ye_zhixian", DEFAULT_CONTROLS["ye_zhixian"]
    if any(k in s for k in ("沈听岚", "听岚", "沈师姐", "大师姐")):
        return "tinglan", DEFAULT_CONTROLS["tinglan"]
    if any(k in s for k in ("唐小棠", "小棠")):
        return "xiaotang", DEFAULT_CONTROLS["xiaotang"]
    if any(k in s for k in ("顾云舟", "云舟")):
        return "yunzhou", DEFAULT_CONTROLS["yunzhou"]
    if "江砚秋" in s:
        return "jiang", DEFAULT_CONTROLS["jiang"]
    if "冯六" in s:
        return "lu_chenzhou", "语气急促朴实的川西随行汉子"
    if "周师傅" in s or "老木匠" in s:
        return "uncle_guantao", "语气温厚朴实，像关照自家晚辈的老木匠"
    if any(k in s for k in ("老船工", "老面摊主", "茶棚老板", "老纤夫", "说书", "老铁匠", "药商", "药铺", "酒剑老人", "掌柜", "船家", "老者", "挑夫", "樵夫", "守卒")):
        return "uncle_guantao", "语气温厚朴实的街坊长者"
    if "杜承简" in s:
        return "yunzhou", "语气斯文沉稳却暗藏城府的官员"
    if any(k in s for k in ("余观涛", "余师叔", "玄霄", "剑灵")):
        if "玄霄" in s or "剑灵" in s:
            return "xiaozhige", DEFAULT_CONTROLS["xiaozhige"]
        return "uncle_guantao", DEFAULT_CONTROLS["uncle_guantao"]
    if any(k in s for k in ("林楚汐", "楚汐")):
        return "chuxi", DEFAULT_CONTROLS["chuxi"]
    if any(k in s for k in ("祝红缨", "红缨")):
        return "hongying", DEFAULT_CONTROLS["hongying"]
    if any(k in s for k in ("萧止戈", "苍玄", "城主", "守将", "掌门")):
        return "xiaozhige", DEFAULT_CONTROLS["xiaozhige"]
    if "莫笑生" in s:
        return "moxiaosheng", DEFAULT_CONTROLS["moxiaosheng"]
    if "陆沉舟" in s:
        return "lu_chenzhou", DEFAULT_CONTROLS["lu_chenzhou"]
    if any(k in s for k in ("谢清秋", "琴师", "画舫", "侍女", "少女", "姑娘", "阿婆")):
        return "xie_qingqiu", DEFAULT_CONTROLS["xie_qingqiu"]
    if "司徒清墨" in s or "清墨" in s:
        return "situ_qingmo", DEFAULT_CONTROLS["situ_qingmo"]
    if "厉苍崖" in s or "苍崖" in s:
        return "li_cangya", DEFAULT_CONTROLS["li_cangya"]
    if "苍澜客" in s or "苍澜" in s:
        return "canglan_ke", DEFAULT_CONTROLS["canglan_ke"]
    if "赤松子" in s or "赤松" in s:
        return "chisong_zi", DEFAULT_CONTROLS["chisong_zi"]
    if "花千络" in s or "千络" in s:
        return "hua_qianluo", DEFAULT_CONTROLS["hua_qianluo"]
    if "裴清辞" in s or "清辞" in s:
        return "pei_qingci", DEFAULT_CONTROLS["pei_qingci"]
    if "柳千盏" in s or "千盏" in s:
        return "liu_qianshang", DEFAULT_CONTROLS["liu_qianshang"]
    if "沈秋水" in s or "秋水" in s:
        return "shen_qiushui", DEFAULT_CONTROLS["shen_qiushui"]
    if s.startswith("沈"):
        return "tinglan", DEFAULT_CONTROLS["tinglan"]
    if s.startswith("唐"):
        return "xiaotang", DEFAULT_CONTROLS["xiaotang"]
    if s.startswith("顾"):
        return "yunzhou", DEFAULT_CONTROLS["yunzhou"]
    if s.startswith("祝"):
        return "hongying", DEFAULT_CONTROLS["hongying"]
    if s.startswith("林"):
        return "chuxi", DEFAULT_CONTROLS["chuxi"]
    if s.startswith("余"):
        return "uncle_guantao", DEFAULT_CONTROLS["uncle_guantao"]
    if s.startswith("陆"):
        return "lu_chenzhou", DEFAULT_CONTROLS["lu_chenzhou"]
    if s.startswith("莫"):
        return "moxiaosheng", DEFAULT_CONTROLS["moxiaosheng"]
    if s.startswith("谢"):
        return "xie_qingqiu", DEFAULT_CONTROLS["xie_qingqiu"]
    return "narrator", DEFAULT_CONTROLS["narrator"]


def _ctrl_for_speaker(spk_id: str, speaker_lbl: str = "") -> str:
    if spk_id == "uncle_guantao" and speaker_lbl:
        if any(k in speaker_lbl for k in ("周师傅", "老木匠")):
            return "语气温厚朴实，像关照自家晚辈的老木匠"
        if any(k in speaker_lbl for k in ("老船工", "老面摊主", "茶棚老板", "掌柜", "老人", "药商", "药铺", "酒剑老人")):
            return "语气温厚朴实的街坊长者"
    if spk_id == "lu_chenzhou" and "冯六" in speaker_lbl:
        return "语气急促朴实的川西随行汉子"
    if spk_id == "yunzhou" and "杜承简" in speaker_lbl:
        return "语气斯文沉稳却暗藏城府的官员"
    return DEFAULT_CONTROLS.get(spk_id, DEFAULT_CONTROLS["narrator"])


def _find_spoken_spans(text: str) -> list[tuple[int, int, str]]:
    """Find balanced top-level spoken dialogue quotes 「...」 (handles nested 「...」 terms)."""
    spans: list[tuple[int, int, str]] = []
    i = 0
    n = len(text)
    while i < n:
        if text[i] != "「":
            i += 1
            continue
        depth = 1
        j = i + 1
        while j < n and depth > 0:
            if text[j] == "「":
                depth += 1
            elif text[j] == "」":
                depth -= 1
            j += 1
        if depth != 0:
            i += 1
            continue
        q = text[i + 1:j - 1].strip()
        start = i
        i = j
        if len(q) < 4:
            continue
        prev_ch = text[start - 1] if start > 0 else ""
        prev_tail = text[max(0, start - 3):start]
        is_intro = (
            start == 0
            or prev_ch in "：:道问曰笑喝叹说声语嘱咐呼喊哼"
            or any(prev_tail.endswith(w) for w in ("低声", "轻声", "朗声", "冷笑", "沉声", "喝道", "问道", "笑道", "说道", "叹道", "嘱道", "喊道", "吼着", "开口", "应声", "道：", "问："))
        )
        ends_sent = q[-1] in "。！？…~—"
        if (is_intro and count_cjk(q) >= 3) or (ends_sent and count_cjk(q) >= 4):
            spans.append((start, j, q))
    return spans


def _infer_quote_speaker(prose_before: str, speaker_lbl: str, quote_idx: int, total_quotes: int) -> tuple[str, str]:
    eff_lbl = "祝红缨 · 林楚汐 · 沈听岚" if "偏室余响" in speaker_lbl else speaker_lbl
    if "·" not in eff_lbl:
        return map_dialogue_speaker(eff_lbl)
    tail = prose_before[-36:]
    # Crowd / child shouting beats
    if any(k in tail[-14:] for k in ("台下", "吼着", "孩子", "发问")):
        return "narrator", DEFAULT_CONTROLS["narrator"]
    # When Feng Liu carries an unconscious Master Zhou, the shouted line is Feng Liu's
    if "冯六" in tail and "奄奄一息的周师傅" in tail:
        return "lu_chenzhou", _ctrl_for_speaker("lu_chenzhou", "冯六")
    best_pos = -1
    best_spk = ""
    for cues, spk_id in PROSE_SPEAKER_CUES:
        for cue in cues:
            pos = tail.rfind(cue)
            if pos > best_pos:
                best_pos = pos
                best_spk = spk_id
    if best_spk:
        return best_spk, _ctrl_for_speaker(best_spk, tail)
    parts = [p.strip() for p in eff_lbl.split("·") if p.strip()]
    if parts:
        idx = min(quote_idx, len(parts) - 1)
        if total_quotes == 1:
            idx = 0
        return map_dialogue_speaker(parts[idx])
    return "narrator", DEFAULT_CONTROLS["narrator"]


def segment_mixed_line(speaker_lbl: str, kind: str, display_text: str) -> list[tuple[str, str, str]]:
    """Convert any display text into reading-order (speaker_id, control, spoken_text) segments."""
    stripped = re.sub(r"^【[^】]*】\s*", "", display_text.strip())
    stripped = stripped.replace("\n", " ").strip()
    if not stripped:
        return []

    if kind == "narration" or "【旁白】" in speaker_lbl:
        s = sanitize_spoken_text("narrator", stripped)
        return [("narrator", DEFAULT_CONTROLS["narrator"], s)] if count_cjk(s) >= 2 else []

    if kind == "monologue":
        s = sanitize_spoken_text("jiang", stripped)
        return [("jiang", "语气低缓内省，略带思考与决意", s)] if count_cjk(s) >= 2 else []

    # Check joint 唐小棠 · 顾云舟 duet with a single shared greeting quote
    spans = _find_spoken_spans(stripped)
    if not spans:
        # Pure unquoted line: if short & clearly spoken without narration markers, let speaker say it; else narrator.
        if count_cjk(stripped) <= 36 and not any(k in stripped for k in ("你", "只见", "忽见", "回到", "走近")):
            spk, ctrl = map_dialogue_speaker(speaker_lbl)
        else:
            spk, ctrl = "narrator", DEFAULT_CONTROLS["narrator"]
        s = sanitize_spoken_text(spk, stripped)
        return [(spk, ctrl, s)] if count_cjk(s) >= 2 else []

    if "唐小棠" in speaker_lbl and "顾云舟" in speaker_lbl and len(spans) == 1:
        s0, e0, q0 = spans[0]
        segs: list[tuple[str, str, str]] = []
        pre = sanitize_spoken_text("narrator", stripped[:s0])
        if count_cjk(pre) >= 4:
            segs.append(("narrator", DEFAULT_CONTROLS["narrator"], pre))
        if "！" in q0:
            p1, p2 = q0.split("！", 1)
            p1 = p1.strip() + "。"
            p2 = p2.strip()
        elif "，" in q0:
            p1, p2 = q0.split("，", 1)
            p1 = p1.strip() + "。"
            p2 = p2.strip()
        else:
            p1, p2 = q0, ""
        p1_c = sanitize_spoken_text("xiaotang", p1)
        if count_cjk(p1_c) >= 2:
            segs.append(("xiaotang", DEFAULT_CONTROLS["xiaotang"], p1_c))
        p2_c = sanitize_spoken_text("yunzhou", p2)
        if count_cjk(p2_c) >= 2:
            segs.append(("yunzhou", DEFAULT_CONTROLS["yunzhou"], p2_c))
        post = sanitize_spoken_text("narrator", stripped[e0:])
        if count_cjk(post) >= 4:
            segs.append(("narrator", DEFAULT_CONTROLS["narrator"], post))
        return segs

    segs = []
    cursor = 0
    for qi, (s_pos, e_pos, q_txt) in enumerate(spans):
        prose_raw = stripped[cursor:s_pos]
        prose_clean = sanitize_spoken_text("narrator", prose_raw)
        if count_cjk(prose_clean) >= 4:
            segs.append(("narrator", DEFAULT_CONTROLS["narrator"], prose_clean))
        spk_id, ctrl = _infer_quote_speaker(stripped[:s_pos], speaker_lbl, qi, len(spans))
        q_clean = sanitize_spoken_text(spk_id, q_txt)
        if count_cjk(q_clean) >= 2:
            segs.append((spk_id, ctrl, q_clean))
        cursor = e_pos

    tail_clean = sanitize_spoken_text("narrator", stripped[cursor:])
    if count_cjk(tail_clean) >= 4:
        segs.append(("narrator", DEFAULT_CONTROLS["narrator"], tail_clean))

    # Fallback if somehow nothing survived
    if not segs:
        s = sanitize_spoken_text("narrator", stripped)
        if count_cjk(s) >= 2:
            segs.append(("narrator", DEFAULT_CONTROLS["narrator"], s))

    # Merge consecutive identical-speaker segments to avoid awkward 0.28s pauses inside the same narrator voice
    merged: list[tuple[str, str, str]] = []
    for spk_id, ctrl, txt in segs:
        if merged and merged[-1][0] == spk_id and merged[-1][1] == ctrl:
            prev_t = merged[-1][2]
            sep = "" if prev_t[-1] in "。！？…；：" else "。"
            merged[-1] = (spk_id, ctrl, prev_t + sep + txt)
        else:
            merged.append((spk_id, ctrl, txt))
    return merged


def make_job(clip_id: str, scene_id: str, speaker_lbl: str, kind: str, display_text: str | None, spoken_override: list[tuple[str, str, str]] | None = None, tier: str = "mainline") -> dict | None:
    if spoken_override is not None:
        segs = [(s, c, sanitize_spoken_text(s, t)) for (s, c, t) in spoken_override if count_cjk(t) >= 2]
    else:
        if not display_text:
            return None
        segs = segment_mixed_line(speaker_lbl, kind, display_text)
    if not segs:
        return None
    return {
        "clip_id": clip_id,
        "display_text": display_text,
        "scene_id": scene_id,
        "tier": tier,
        "segments": segs,
        "spec_sig": spec_signature(segs),
    }


def _short_scene_prefix(ch_num: int, sc_idx: int, scene_id: str) -> str:
    fixed = {
        "story_ch0_teahouse_open": "ch0_open",
        "story_ch0_breakout": "ch0_break",
        "story_ch0_oath_and_dawn": "ch0_oath",
        "story_ch0_mist_pass": "ch0_mist",
        "story_ch1_baishi_post_ch0": "ch1_baishi",
    }
    if scene_id in fixed:
        return fixed[scene_id]
    return f"ch{ch_num}_{sc_idx:02d}"


def collect_jobs(tier: str = "all") -> list[dict]:
    jobs: list[dict] = []

    # 1. All 10 trunk chapter JSONs (ch00..ch09): base + ALL 7 variant dicts + Ch0 early endings
    chapters_dir = ROOT / "trunk" / "chapters"
    for ch_file in sorted(chapters_dir.glob("ch0[0-9]_*.json")):
        m_ch = re.match(r"ch(\d+)_", ch_file.name)
        ch_num = int(m_ch.group(1)) if m_ch else 0
        doc = json.loads(ch_file.read_text(encoding="utf-8"))
        for sc_idx, (scene_id, sc) in enumerate(doc.get("scenes", {}).items()):
            prefix = _short_scene_prefix(ch_num, sc_idx, scene_id)
            for bi, beat in enumerate(sc.get("beats", [])):
                spk = str(beat.get("speaker", ""))
                kind = str(beat.get("kind", "dialogue"))
                base_txt = str(beat.get("text", "")).strip()
                if base_txt:
                    j = make_job(f"{prefix}_b{bi:02d}", scene_id, spk, kind, base_txt, tier="mainline")
                    if j:
                        jobs.append(j)
                seen_v = {base_txt}
                for vk in VARIANT_KEYS:
                    vd = beat.get(vk)
                    if not isinstance(vd, dict):
                        continue
                    vtag = vk.replace("_variants", "")
                    for var_k, var_txt in vd.items():
                        vt = str(var_txt).strip()
                        if not vt or vt in seen_v:
                            continue
                        seen_v.add(vt)
                        cid_v = f"{prefix}_b{bi:02d}_{var_k}" if vk == "origin_variants" else f"{prefix}_b{bi:02d}_{vtag}_{var_k}"
                        j = make_job(cid_v, scene_id, spk, kind, vt, tier="mainline")
                        if j:
                            jobs.append(j)
            # Ch0 early ending epilogue cards
            for ci, ch in enumerate(sc.get("choices", [])):
                ee = ch.get("early_ending")
                if isinstance(ee, dict):
                    ep_txt = str(ee.get("epilogue_text", "")).strip()
                    if ep_txt:
                        eid = str(ee.get("id", f"ee_{ci}"))
                        j = make_job(f"{prefix}_{eid}", scene_id, "【旁白】", "narration", ep_txt, tier="mainline")
                        if j:
                            jobs.append(j)

    # 2. 14 Battle Barks
    for clip_id, spk, ctrl, text in BATTLE_BARKS:
        j = make_job(clip_id, "battle_bark", spk, "dialogue", None, spoken_override=[(spk, ctrl, text)], tier="mainline")
        if j:
            jobs.append(j)

    # 3. Runtime-exported GDScript corpus (mainline dynamic + all legacy/city/stroll)
    if CORPUS_PATH.is_file():
        corpus = json.loads(CORPUS_PATH.read_text(encoding="utf-8"))
        for idx_c, it in enumerate(corpus.get("items", [])):
            it_tier = str(it.get("tier", "all"))
            if tier == "mainline" and it_tier != "mainline":
                continue
            disp = str(it.get("text", "")).strip()
            if not disp:
                continue
            spk = str(it.get("speaker", ""))
            kind = str(it.get("kind", "dialogue"))
            scene_id = str(it.get("scene_id", "gd"))
            explicit_cid = str(it.get("clip_id", "")).strip()
            cid = explicit_cid if explicit_cid else f"gd_{md5_12(disp)}"
            j = make_job(cid, scene_id, spk, kind, disp, tier=it_tier)
            if j:
                jobs.append(j)
    else:
        print(f"[WARN] Missing {CORPUS_PATH}; run `godot --headless --path . -s res://tools/export_voice_corpus.gd` first!", flush=True)

    return jobs


def is_legacy_reusable(job: dict, prev_clips: dict, prev_text_md5: dict, ogg_p: Path) -> bool:
    if not (ogg_p.is_file() and ogg_p.stat().st_size > 2048):
        return False
    cid = job["clip_id"]
    prev_meta = prev_clips.get(cid)
    if not isinstance(prev_meta, dict):
        return False
    if prev_meta.get("spec_sig"):
        return prev_meta["spec_sig"] == job["spec_sig"]
    # Legacy v2-full-10ch clip (no spec_sig): reuse ONLY when single-segment unambiguous match.
    if len(job["segments"]) != 1:
        return False
    if job["scene_id"] == "battle_bark":
        return True
    disp = job.get("display_text") or ""
    if not disp:
        return False
    hk = md5_12(disp)
    if prev_text_md5.get(hk) != cid:
        return False
    dt = disp.strip()
    if "「" not in dt:
        return True
    if dt.startswith("「") and dt.endswith("」") and dt.count("「") == 1:
        return True
    return False


def normalize_rms(wav, target_rms: float = TARGET_RMS, peak_limit: float = PEAK_LIMIT):
    import numpy as np
    arr = np.asarray(wav, dtype=np.float32).squeeze()
    rms = float(np.sqrt(np.mean(np.square(arr)))) if arr.size else 0.0
    if rms > 1e-6:
        arr = arr * (target_rms / rms)
    peak = float(np.max(np.abs(arr))) if arr.size else 0.0
    if peak > peak_limit:
        arr = arr * (peak_limit / peak)
    return arr.astype(np.float32)


def measure_f0(wav, sr: int) -> float:
    import librosa
    import numpy as np
    y = np.asarray(wav, dtype=np.float32).squeeze()
    y_24 = librosa.resample(y, orig_sr=sr, target_sr=24000) if sr != 24000 else y
    f0, _, _ = librosa.pyin(y_24, fmin=80, fmax=420, sr=24000)
    valid = f0[~np.isnan(f0)]
    return float(np.median(valid)) if valid.size else 0.0


def encode_vorbis_ogg(wav_arr, sr: int, out_ogg: Path) -> tuple[float, float, float]:
    import numpy as np
    import soundfile as sf
    tmp_wav = CACHE_DIR / f"{out_ogg.stem}.tmp.wav"
    arr = normalize_rms(wav_arr, TARGET_RMS, PEAK_LIMIT)
    rms = float(np.sqrt(np.mean(np.square(arr)))) if arr.size else 0.0
    dur = float(arr.size) / float(sr)
    if dur < 0.40 or rms < 0.025:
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


def synth_segment(model, prompt_cache_map: dict, spk: str, ctrl: str, spoken_text: str, sr: int, base_seed: int, no_resume: bool = False, timesteps: int = INFERENCE_TIMESTEPS, calm_female: bool = False):
    import numpy as np
    import soundfile as sf
    import torch
    SEG_DIR.mkdir(parents=True, exist_ok=True)
    seg_key = hashlib.md5(f"{spk}|{ctrl}|{spoken_text}".encode("utf-8")).hexdigest()[:16]
    seg_wav = SEG_DIR / f"{seg_key}.wav"
    if not no_resume and not (calm_female and spk in FEMALE_SPEAKERS) and seg_wav.is_file() and seg_wav.stat().st_size > 1024:
        arr_c, _sr_c = sf.read(str(seg_wav), dtype="float32")
        return np.asarray(arr_c, dtype=np.float32).squeeze(), 0.0

    if spk not in prompt_cache_map:
        anchor_p = ANCHORS_DIR / f"{spk}_anchor.wav"
        if not anchor_p.is_file():
            raise FileNotFoundError(f"Locked anchor WAV missing: {anchor_p}")
        prompt_cache_map[spk] = model.tts_model.build_prompt_cache(reference_wav_path=str(anchor_p))
    p_cache = prompt_cache_map[spk]

    max_tries = (6 if calm_female else 3) if spk in FEMALE_SPEAKERS else 1
    best_wav = None
    best_f0 = 999.0

    for attempt in range(max_tries):
        torch.manual_seed(base_seed + (211 if calm_female else 0) + attempt * 37)
        eff_ctrl = ctrl
        if spk in FEMALE_SPEAKERS:
            if calm_female and attempt == 0:
                eff_ctrl = "胸腔自然女中音真声，语速平缓沉着，温润不拔高不尖细"
            elif calm_female or attempt == 1:
                eff_ctrl = "胸腔低沉温润女中音真声，气息平稳舒缓，绝不拔高尖细"
            elif attempt >= 2:
                eff_ctrl = "沉静克制的低音女真声，语调平实低缓，严禁高音"
        tts_spoken = spoken_text
        if spk in FEMALE_SPEAKERS and (calm_female or attempt >= 1):
            tts_spoken = tts_spoken.replace("！", "。").replace("!", "。").replace("——", "，")
        target_text = f"({eff_ctrl}){tts_spoken}" if eff_ctrl else tts_spoken
        wav_t, _, _ = model.tts_model.generate_with_prompt_cache(
            target_text=target_text,
            prompt_cache=p_cache,
            inference_timesteps=timesteps,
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
                sf.write(str(seg_wav), arr, sr, subtype="PCM_16")
                return arr, f0
            print(f"      [F0 gate retry {attempt+1}/{max_tries}] {spk} F0={f0:.1f}Hz > {FEMALE_MAX_F0}Hz", flush=True)
        else:
            sf.write(str(seg_wav), arr, sr, subtype="PCM_16")
            return arr, 0.0

    assert best_wav is not None
    sf.write(str(seg_wav), best_wav, sr, subtype="PCM_16")
    return best_wav, best_f0


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--tier", choices=("mainline", "all"), default="all", help="Voice tier: mainline or all.")
    parser.add_argument("--no-resume", action="store_true", help="Re-synthesize even if spec_sig matches.")
    parser.add_argument("--calm-female-f0", action="store_true", help="Re-synthesize only female segments in selected clips with calm chest-voice control while reusing cached non-female segments.")
    parser.add_argument("--only", type=str, default="", help="Comma-separated clip_ids to synthesize.")
    parser.add_argument("--shard", type=str, default="", help="Optional shard selector like '0/2' or '1/2' (skips manifest write).")
    parser.add_argument("--threads", type=int, default=7, help="CPU torch threads per worker (default: 7).")
    parser.add_argument("--timesteps", type=int, default=INFERENCE_TIMESTEPS, help="DiT inference timesteps (default: 8).")
    parser.add_argument("--manifest-only", action="store_true", help="Rebuild manifest.json from existing .ogg files without loading VoxCPM2.")
    parser.add_argument("--dry-run", action="store_true", help="Print job counts, reuse stats, and sample segments then exit.")
    args = parser.parse_args()

    shard_idx = -1
    num_shards = 1
    if args.shard:
        s_a, s_b = args.shard.split("/", 1)
        shard_idx = int(s_a)
        num_shards = int(s_b)
        if not (0 <= shard_idx < num_shards):
            raise ValueError(f"Invalid --shard value: {args.shard}")

    only_set = {x.strip() for x in args.only.split(",") if x.strip()}
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    SIG_DIR.mkdir(parents=True, exist_ok=True)
    SEG_DIR.mkdir(parents=True, exist_ok=True)
    for stray_sig in OUT_DIR.glob("*.sig"):
        dst_sig = SIG_DIR / stray_sig.name
        if not dst_sig.is_file():
            shutil.move(str(stray_sig), str(dst_sig))
        else:
            stray_sig.unlink(missing_ok=True)
    raw_jobs = collect_jobs(tier=args.tier)

    # Deduplicate by spec_sig: keep one primary job per unique spoken script; map aliases!
    primary_by_sig: dict[str, dict] = {}
    alias_to_primary: dict[str, str] = {}
    text_aliases: list[tuple[str, str]] = []  # (md5_12(display_text), primary_clip_id)
    explicit_copies: list[tuple[dict, str]] = []  # (alias_job, primary_clip_id)
    unique_jobs: list[dict] = []

    for j in raw_jobs:
        sig = j["spec_sig"]
        cid = j["clip_id"]
        disp = j.get("display_text")
        if sig in primary_by_sig:
            prim = primary_by_sig[sig]
            prim_cid = prim["clip_id"]
            if disp:
                text_aliases.append((md5_12(disp), prim_cid))
            if cid != prim_cid and not cid.startswith("gd_"):
                explicit_copies.append((j, prim_cid))
                alias_to_primary[cid] = prim_cid
            continue
        primary_by_sig[sig] = j
        unique_jobs.append(j)
        if disp:
            text_aliases.append((md5_12(disp), cid))

    manifest_path = OUT_DIR / "manifest.json"
    prev_clips: dict[str, dict] = {}
    prev_text_md5: dict[str, str] = {}
    if manifest_path.is_file():
        old_m = json.loads(manifest_path.read_text(encoding="utf-8"))
        prev_clips = dict(old_m.get("clips", {}))
        prev_text_md5 = dict(old_m.get("text_md5", {}))

    # Build reusable index by spec_sig from existing prev_clips + SIG_DIR sidecars + disk .ogg files
    reusable_by_sig: dict[str, str] = {}
    if not args.no_resume:
        for cid_p, meta_p in prev_clips.items():
            if not isinstance(meta_p, dict):
                continue
            psig = meta_p.get("spec_sig")
            if psig and (OUT_DIR / f"{cid_p}.ogg").is_file() and (OUT_DIR / f"{cid_p}.ogg").stat().st_size > 2048:
                reusable_by_sig[psig] = cid_p
        for sig_p in SIG_DIR.glob("*.sig"):
            ogg_cand = OUT_DIR / f"{sig_p.stem}.ogg"
            if ogg_cand.is_file() and ogg_cand.stat().st_size > 2048:
                sval = sig_p.read_text(encoding="utf-8").strip()
                if sval:
                    reusable_by_sig[sval] = sig_p.stem

    reused_jobs = 0
    to_synth: list[dict] = []
    for j in unique_jobs:
        cid = j["clip_id"]
        if only_set and cid not in only_set:
            continue
        ogg_p = OUT_DIR / f"{cid}.ogg"
        sig_p = SIG_DIR / f"{cid}.sig"
        sig_side_ok = (
            ogg_p.is_file()
            and ogg_p.stat().st_size > 2048
            and sig_p.is_file()
            and sig_p.read_text(encoding="utf-8").strip() == j["spec_sig"]
        )
        if not (args.no_resume or args.calm_female_f0) and (
            sig_side_ok
            or is_legacy_reusable(j, prev_clips, prev_text_md5, ogg_p)
            or j["spec_sig"] in reusable_by_sig
        ):
            reused_jobs += 1
            continue
        to_synth.append(j)

    total_chars = sum(len(s[2]) for j in to_synth for s in j["segments"])
    print(
        f"Tier={args.tier}: raw={len(raw_jobs)}, unique={len(unique_jobs)}, "
        f"reused={reused_jobs}, to_synth={len(to_synth)}, synth_chars={total_chars}, "
        f"explicit_aliases={len(explicit_copies)}",
        flush=True,
    )

    if args.dry_run:
        print("\n=== SAMPLE SEGMENTED JOBS (mixed prose+quote) ===")
        shown = 0
        for j in unique_jobs:
            if len(j["segments"]) >= 2:
                print(f"  [{j['clip_id']}] ({j['scene_id']}) sig={j['spec_sig']}")
                for spk, _ctrl, txt in j["segments"]:
                    print(f"     -> {spk}: {txt}")
                shown += 1
                if shown >= 8:
                    break
        print(f"\n=== TO_SYNTH SCENE BREAKDOWN ===")
        from collections import Counter
        c = Counter(j["scene_id"].split("_")[0] + "_" + (j["scene_id"].split("_")[1] if "_" in j["scene_id"] else "") for j in to_synth)
        for k, v in c.most_common(20):
            print(f"  {k}: {v}")
        return

    if not args.manifest_only and shard_idx >= 0:
        to_synth = [j for i, j in enumerate(to_synth) if (i % num_shards) == shard_idx]
        print(f"Shard {shard_idx}/{num_shards} assigned {len(to_synth)} clips.", flush=True)
    to_synth_ids = {j["clip_id"] for j in to_synth}

    model = None
    sr = 48000
    prompt_cache_map: dict = {}

    if not args.manifest_only and to_synth:
        import numpy as np
        import torch
        if not hasattr(torch.jit, "script"):
            def _jit_script_shim(obj=None, *a, **k):
                return obj if obj is not None else (lambda fn: fn)
            torch.jit.script = _jit_script_shim
        from voxcpm import VoxCPM
        torch.set_num_threads(max(1, args.threads))
        t_load = time.perf_counter()
        try:
            model = VoxCPM.from_pretrained(REPO_ID, load_denoiser=False, optimize=False, device="cpu", local_files_only=True)
        except Exception:
            model = VoxCPM.from_pretrained(REPO_ID, load_denoiser=False, optimize=False, device="cpu", local_files_only=False)
        sr = int(model.tts_model.sample_rate)
        print(f"VoxCPM2 loaded in {time.perf_counter() - t_load:.2f}s (sr={sr}, threads={args.threads}), synthesizing {len(to_synth)} clips...", flush=True)
    else:
        print("Manifest-only or nothing to synthesize.", flush=True)

    import numpy as np
    import soundfile as sf
    gap = np.zeros(int(sr * 0.28), dtype=np.float32)

    clips_meta: dict[str, dict] = dict(prev_clips) if args.manifest_only else {}

    for idx, j in enumerate(unique_jobs):
        cid = j["clip_id"]
        sig = j["spec_sig"]
        ogg_p = OUT_DIR / f"{cid}.ogg"

        if cid not in to_synth_ids:
            # Reuse existing clip (possibly stored under another clip_id with identical spec_sig!)
            src_cid = cid
            if not (ogg_p.is_file() and ogg_p.stat().st_size > 2048) and sig in reusable_by_sig:
                src_cid = reusable_by_sig[sig]
                src_ogg = OUT_DIR / f"{src_cid}.ogg"
                if src_ogg.is_file() and not args.manifest_only:
                    shutil.copy2(src_ogg, ogg_p)
                elif src_ogg.is_file() and args.manifest_only and not ogg_p.is_file():
                    shutil.copy2(src_ogg, ogg_p)
            if ogg_p.is_file() and ogg_p.stat().st_size > 2048:
                prev_m = prev_clips.get(src_cid) or prev_clips.get(cid)
                if isinstance(prev_m, dict) and (is_legacy_reusable(j, prev_clips, prev_text_md5, OUT_DIR / f"{src_cid}.ogg") or prev_m.get("spec_sig") == sig):
                    meta_copy = dict(prev_m)
                    meta_copy["spec_sig"] = sig
                    meta_copy["scene_id"] = j["scene_id"]
                    clips_meta[cid] = meta_copy
                    reusable_by_sig[sig] = cid
            continue

        if args.manifest_only:
            continue

        assert model is not None
        t0 = time.perf_counter()
        chunks: list[np.ndarray] = []
        f0_notes: list[float] = []
        for s_i, (spk, ctrl, spoken) in enumerate(j["segments"]):
            if chunks:
                chunks.append(gap)
            seg_arr, seg_f0 = synth_segment(model, prompt_cache_map, spk, ctrl, spoken, sr, 1000 + idx * 7 + s_i * 3, no_resume=args.no_resume, timesteps=max(1, args.timesteps), calm_female=args.calm_female_f0)
            chunks.append(seg_arr)
            if seg_f0 > 0.0:
                f0_notes.append(round(seg_f0, 1))
        full_arr = np.concatenate(chunks)
        dur, rms, kb = encode_vorbis_ogg(full_arr, sr, ogg_p)
        synth_sec = time.perf_counter() - t0
        rtf = synth_sec / max(dur, 0.01)
        f0_val = max(f0_notes) if f0_notes else 0.0
        spk_label = "+".join(s[0] for s in j["segments"])
        print(
            f"[{idx+1:3d}/{len(unique_jobs)}] {cid:28s} | {spk_label:22s} | dur={dur:5.2f}s | synth={synth_sec:5.1f}s (RTF {rtf:.2f}) | {kb:5.1f}KB"
            + (f" | F0={f0_val:.1f}Hz" if f0_val else ""),
            flush=True,
        )
        clips_meta[cid] = {
            "speaker": spk_label,
            "scene_id": j["scene_id"],
            "duration": round(dur, 2),
            "kb": round(kb, 1),
            "f0_hz": f0_val,
            "spec_sig": sig,
        }
        reusable_by_sig[sig] = cid

        # Persist sidecar spec_sig under CACHE_DIR so .local/voices/ stays clean and runs are 100% resumable
        (SIG_DIR / f"{cid}.sig").write_text(sig, encoding="utf-8")

    if shard_idx >= 0:
        print(f"\n=== SHARD {shard_idx}/{num_shards} DONE: synthesized {len(to_synth)} clips (manifest write skipped) ===", flush=True)
        return

    # Refresh manifest entries from .sig sidecars under SIG_DIR
    final_clips: dict[str, dict] = {}
    for j in unique_jobs:
        cid = j["clip_id"]
        sig = j["spec_sig"]
        ogg_p = OUT_DIR / f"{cid}.ogg"
        sig_p = SIG_DIR / f"{cid}.sig"
        if not (ogg_p.is_file() and ogg_p.stat().st_size > 2048):
            continue
        side_ok = sig_p.is_file() and sig_p.read_text(encoding="utf-8").strip() == sig
        if cid in clips_meta and clips_meta[cid].get("spec_sig") == sig:
            final_clips[cid] = clips_meta[cid]
        elif side_ok or is_legacy_reusable(j, prev_clips, prev_text_md5, ogg_p):
            info = sf.info(str(ogg_p))
            final_clips[cid] = {
                "speaker": "+".join(s[0] for s in j["segments"]),
                "scene_id": j["scene_id"],
                "duration": round(float(info.duration), 2),
                "kb": round(ogg_p.stat().st_size / 1024.0, 1),
                "f0_hz": float((prev_clips.get(cid) or {}).get("f0_hz", 0.0)),
                "spec_sig": sig,
            }

    # Copy explicit aliases (e.g., if two distinct explicit clip_ids share identical spec_sig)
    for alias_j, prim_cid in explicit_copies:
        acid = alias_j["clip_id"]
        if prim_cid in final_clips:
            src_ogg = OUT_DIR / f"{prim_cid}.ogg"
            dst_ogg = OUT_DIR / f"{acid}.ogg"
            if src_ogg.is_file() and (not dst_ogg.is_file() or dst_ogg.stat().st_size != src_ogg.stat().st_size):
                shutil.copy2(src_ogg, dst_ogg)
            meta_a = dict(final_clips[prim_cid])
            meta_a["scene_id"] = alias_j["scene_id"]
            final_clips[acid] = meta_a

    # Build text_md5 map only pointing to clips present in final_clips
    text_md5_map: dict[str, str] = {}
    for hk, cid in text_aliases:
        if cid in final_clips:
            text_md5_map[hk] = cid

    manifest = {
        "version": f"v3-radiodrama-{args.tier}",
        "codec": "libvorbis",
        "sample_rate": sr,
        "updated_at": time.strftime("%Y-%m-%d %H:%M:%S"),
        "clip_count": len(final_clips),
        "text_md5_count": len(text_md5_map),
        "text_md5": text_md5_map,
        "clips": final_clips,
    }
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
    total_kb = sum(float(v.get("kb", 0.0)) for v in final_clips.values())
    total_dur = sum(float(v.get("duration", 0.0)) for v in final_clips.values())
    print(f"\n=== VOICE PACK ({args.tier}) DONE: {len(final_clips)} clips, {len(text_md5_map)} text keys, {total_dur:.1f}s audio, {total_kb/1024.0:.2f} MB -> {manifest_path} ===", flush=True)


if __name__ == "__main__":
    main()
