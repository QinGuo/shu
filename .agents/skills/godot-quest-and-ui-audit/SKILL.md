---
name: godot-quest-and-ui-audit
description: >-
  Rapidly audit all mainlines, side quests, asset/portrait references,
  Web-bundled font glyph coverage, multi-resolution cross-container UI layout
  issues (OOB, overlap, squash, clip, FPS badge collision), orphan-node/RID leaks,
  and non-blocking DISPLAY=:0 OpenGL contact sheets in Godot 4 projects. Use
  whenever the user asks to verify all routes/quests, hunt UI issues across
  resolutions (4K/16:9, desktop, mobile landscape), check Web missing glyphs,
  or diagnose Godot exit leaks before shipping or exporting to Web.
---

# Godot Quest & UI Audit (`godot-quest-and-ui-audit`)

Single-pass `< 35s` automated verification workflow for Godot 4 narrative/RPG/tactical games that replaces slow manual clicking and catches real bugs hidden from ordinary unit tests (broken backdrops, missing Web font glyphs, cross-container button overlaps, mobile landscape vertical overflow, and `CanvasItem` RID / `ObjectDB` leaks).

## Four-Layer Architecture

1. **MOD 1 — Exhaustive Narrative, Quest & Data Closure (`< 1s`)**
   - Load every external JSON chapter/quest/scene file and internal story dictionary under representative flag matrices (`origins × breakouts`, promise/harm/dark routes, ending verdicts).
   - Assert every `backdrop`, `cg_path`, `foreground` (handling both `String` and `{texture: ...}` Dictionary schemas), speaker portrait (`npc_id + expr`), `next_action`, shop item, treasure scene reference, and battle board builder resolves cleanly with zero empty text, zero `<null>`/`Object#`/`%s`/`%d` format leaks, and zero forbidden immersion-breaking tags (e.g. `MBTI` codes).
2. **MOD 2 — Full-Repo Web-Bundled `FontFile` Glyph Scanner (`< 0.5s`)**
   - Walk every `.gd` and `.json` file (excluding tests and comments/logs) and extract every unique codepoint `>= 32` (`< 0x1F000`).
   - Check coverage strictly against the project's **Web-bundled `FontFile`s** (`wf.has_char(cp)`), **never** OS `SystemFont` fallback! Report first `file:line` for each missing symbol so it can be replaced with a bundled glyph without bloating `.pck` budgets.
3. **MOD 3 — Multi-Resolution Cross-Container UI & Orphan-Leak Auditor (`~20–30s`)**
   - Instantiate the root scene **once**, and iterate target viewports (e.g. `1600×900` 4K 16:9 logical frame, `1440×900` 16:10 desktop, `844×390` compact mobile landscape).
   - For heavy sub-hosts (e.g. large city packs), instantiate **each host once** and resize across all target viewports while open instead of reloading 3×.
   - Check every visible surface for:
     - **`OOB`**: unclipped `BaseButton` or non-decorative `Label` extending past viewport bounds.
     - **`BTN_OVERLAP` (cross-container)**: pairwise intersection of **effective clipped visible rects** across ALL active visible buttons on the surface (scoping inside the topmost modal scrim when a modal/confirm panel is open, and skipping full-screen dismiss catchers / flat invisible hotspots).
     - **`FPS_OVERLAP`**: diagnostic overlays (such as `LiveFpsHudBadge`) checked against active interactive buttons while toggled ON.
     - **`TEXT_SQUASH`**: autowrapped labels squeezed into vertical 1-char columns (`width < 24 && height > 68`).
     - **`TEXT_CLIP`**: `clip_text` / overrun buttons whose `get_string_size` exceeds rendered width.
     - **`TINY_BTN` / `BAD_TEXT`**: buttons `< 24×20` or visible debug/format tokens.
     - **`ORPHAN_LEAK`**: compare `Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)` before/after opening & closing surfaces; when > 0, trace exact stray node names with `Node.print_orphan_nodes()`.
4. **MOD 4 — Non-Blocking OpenGL Contact Sheet & Chrome WebGL2 Pre-Flight**
   - Capture live `DISPLAY=:0` hardware OpenGL screenshots using **`RenderingServer.force_draw(true)`** (never `await RenderingServer.frame_post_draw`, which hangs when X11 DPMS is asleep or screen is locked!).
   - Stitch PNGs into paginated JPEG contact sheets via [scripts/stitch_contact_sheet.py](./scripts/stitch_contact_sheet.py) and visually inspect **every page** via `read_file` for contrast, clipping, badge overlap, and aesthetic defects:
     ```bash
     python3 ./scripts/stitch_contact_sheet.py <shots_dir> <out_prefix> --cols 4 --thumb-w 560 --per-page 12
     ```
   - Verify Web export in headless `/usr/bin/google-chrome` via CDP with `Emulation.setDeviceMetricsOverride` (`1600×900`): confirm `JS_EXCEPTIONS=0`, `CONSOLE_ERRORS=0`, `SHADER_ERRORS=0`, and `gzip` transfer headers.

## Execution Workflow

1. Run the headless audit first (in `shu`: `res://tests/verify_all_quests_and_ui_audit.gd`):
   ```bash
   /usr/local/bin/godot --headless --path . --script res://tests/verify_all_quests_and_ui_audit.gd
   ```
2. Capture `DISPLAY=:0` OpenGL frames and stitch contact sheets:
   ```bash
   DISPLAY=:0 /usr/local/bin/godot --path . --windowed --resolution 1600x900 \
     --script res://tests/verify_all_quests_and_ui_audit.gd -- --capture-dir <shots_dir>
   python3 ./scripts/stitch_contact_sheet.py <shots_dir> <out_prefix>
   ```
3. Visually inspect every `contact_sheet_*.jpg` page.
4. Fix all real quest/data/glyph/layout/leak issues; for any `Leaked instance` / `RIDs of type` warning at exit, isolate the function using `Performance.OBJECT_ORPHAN_NODE_COUNT` and call `Node.print_orphan_nodes()` to name the exact stray node.
5. Re-run until **`FAILURES=0`, `WARNINGS=0`, and zero exit leaks** (`0` `CanvasItem` RID / `ObjectDB` leaks).
6. For Web-facing changes, rebuild both HD-LAN and compact Web exports and verify `HTTP 200`, `Content-Encoding: gzip`, fresh `Last-Modified`, and `0` WebGL2 shader/console errors.

See [references/godot-ui-and-webgl-pitfalls.md](./references/godot-ui-and-webgl-pitfalls.md) for proven Godot 4 / WebGL2 failure patterns and surgical fixes.
