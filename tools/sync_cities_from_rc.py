#!/usr/bin/env python3
"""Sync missing clean 2D Chengdu & Hangzhou city runtime files from RC worktree."""

import json
import re
import shutil
from pathlib import Path

RC = Path("/home/x1-lite/games/shu/.local/worktrees/shu-release-candidate")
CUR = Path("/home/x1-lite/Work/agy/games/shu")

RES_RE = re.compile(r"res://([A-Za-z0-9_./\-]+)")
TEXT_EXTS = {".gd", ".tscn", ".tres", ".json", ".gdshader", ".gdshaderinc"}

SEEDS = [
    "addons/cultivation_mode/shu_release_city_view.gd",
    "addons/cultivation_mode/shu_chengdu_sound.gd",
    "addons/cultivation_mode/shu_opera_stage.gd",
    "addons/cultivation_mode/shu_warm_paper.gdshader",
    "addons/cultivation_mode/shu_hangzhou_mode_view.gd",
    "games/shu_release_catalog.json",
    "games/shu_hangzhou_catalog.json",
    "assets/fonts/ShuFirstJourneySerif.ttf",
    "assets/fonts/ShuChengduDistrictSerif.ttf",
    "assets/fonts/ShuChengduFirstStreetSerif.ttf",
    "assets/fonts/ShuChengduHUDSerif.ttf",
    "assets/fonts/ShuChengduSerif.ttf",
    "assets/fonts/ShuChengduSouthgateSerif.ttf",
    "assets/fonts/ShuHangzhouSerif.ttf",
    "assets/fonts/ShuHupaoSerif.ttf",
    "assets/fonts/ShuJiuxiSerif.ttf",
    "assets/fonts/source-chengdu-district.json",
    "assets/fonts/source-chengdu-first-street.json",
    "assets/fonts/source-chengdu-hud.json",
    "assets/fonts/source-chengdu-southgate.json",
    "assets/fonts/source-first-journey.json",
    "assets/fonts/source-hangzhou.json",
    "assets/fonts/source-hupao.json",
    "assets/fonts/source-jiuxi.json",
]

DYNAMIC_DIRS = [
    "games/shu_release",
    "games/shu_hangzhou",
    "assets/art/chengdu_first_street_walk",
    "assets/art/luo_cat_crouch",
]

EXCLUDED_EXACT = {
    "addons/cultivation_mode/chengdu_walker.gd",
    "addons/cultivation_mode/chengdu_stage.gd",
}


def is_excluded(rel: str) -> bool:
    if rel in EXCLUDED_EXACT:
        return True
    if rel.startswith("games/shu_mountain_ambush/"):
        return True
    if rel.startswith("addons/cultivation_mode/ambush_"):
        return True
    return False


def collect_closure() -> list[str]:
    found: set[str] = set()
    queue: list[str] = []

    def enqueue(rel: str) -> None:
        rel = rel.lstrip("/")
        if not rel or rel in found or ".." in rel or is_excluded(rel):
            return
        if (RC / rel).is_file():
            found.add(rel)
            queue.append(rel)

    for s in SEEDS:
        enqueue(s)

    for d in DYNAMIC_DIRS:
        dp = RC / d
        if dp.is_dir():
            for f in dp.rglob("*"):
                if f.is_file() and f.suffix not in {".import", ".uid", ".md"}:
                    enqueue(f.relative_to(RC).as_posix())

    def walk_json(obj, parent: str) -> None:
        if isinstance(obj, dict):
            for v in obj.values():
                walk_json(v, parent)
        elif isinstance(obj, list):
            for v in obj:
                walk_json(v, parent)
        elif isinstance(obj, str):
            if obj.startswith("res://"):
                enqueue(obj.removeprefix("res://"))
            elif any(
                obj.endswith(ext)
                for ext in (".json", ".png", ".webp", ".svg", ".wav", ".ogg", ".glb", ".ttf", ".otf")
            ):
                enqueue(f"{parent}/{obj}" if parent and parent != "." else obj)

    while queue:
        rel = queue.pop()
        p = RC / rel
        if p.suffix.lower() not in TEXT_EXTS:
            continue
        txt = p.read_text(encoding="utf-8", errors="ignore")
        for m in RES_RE.findall(txt):
            enqueue(m.rstrip(".,;:'\")}]"))
        if p.suffix.lower() == ".json":
            try:
                data = json.loads(txt)
            except Exception:
                data = None
            if data is not None:
                walk_json(data, Path(rel).parent.as_posix())

    return sorted(found)


def main() -> None:
    if not RC.is_dir():
        raise SystemExit(f"Missing RC directory: {RC}")
    closure = collect_closure()
    copied = 0
    skipped_existing = 0

    for rel in closure:
        src = RC / rel
        dst = CUR / rel
        if dst.exists():
            skipped_existing += 1
            continue
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        copied += 1

    # Sanitize chengdu_mode_view.gd so legacy 3D chengdu_walker.gd / chengdu_stage.gd are never preloaded
    cmv_path = CUR / "addons/cultivation_mode/chengdu_mode_view.gd"
    if cmv_path.is_file():
        cmv_txt = cmv_path.read_text(encoding="utf-8")
        cmv_txt = cmv_txt.replace(
            'const ChengduWalker = preload("res://addons/cultivation_mode/chengdu_walker.gd")\n',
            "",
        )
        cmv_txt = cmv_txt.replace("_town_walker = ChengduWalker.new()", "_town_walker = Control.new()")
        cmv_path.write_text(cmv_txt, encoding="utf-8")

    # Remove unused ambush reference from copied shu_release/game.json
    rel_game = CUR / "games/shu_release/game.json"
    if rel_game.is_file():
        data = json.loads(rel_game.read_text(encoding="utf-8"))
        if "ambush" in data:
            data.pop("ambush", None)
            rel_game.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print(
        f"Sync complete: closure={len(closure)}, copied={copied}, preserved_existing={skipped_existing}"
    )


if __name__ == "__main__":
    main()
