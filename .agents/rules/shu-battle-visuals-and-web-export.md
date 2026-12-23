---
trigger: model_decision
description: "Shu battle clarity, living battle plates, 4K asset upscaling, painted-plate shadows, and Web export budget/preview checklist. Apply when editing Shu combat/roam visuals, shaders, shadows, upscaling art, or exporting Web previews."
---

# Shu Battle Visuals & Web Export Checklist

## Standee Clarity & Lighting
- Keep supersampled `SubViewport` rendering and coordinate mapping helpers intact so battle standees remain crisp.
- Maintain aligned `COMBAT_STANDEE_HEIGHT_SCALE` (`0.94`) and camera tilt; preserve atlas-safe RGSS and face clarity in `scripts/chapter1/hd2d_standee.gdshader`.
- Keep Bloom restrained in `scripts/chapter1/hd2d_battle_director.gd` and `scripts/chapter1/courtyard_human_stage.gd`, and keep `env_tint` / `wet_boost` balanced in `scripts/chapter1/wuxia_scenic_battle_stage.gd`.

## Living Battle Plates & Foreground Depth
- Tune per-stage atmospheric/shader parameters via `STAGE_LIVING_PLATE_PROFILES` in `scripts/chapter1/wuxia_scenic_battle_stage.gd` (water/lantern/canopy/CAS/arena_focus/spell ground lighting).
- Keep `scripts/chapter1/foreground_depth_occluder.gdshader` foliage sway and lighting synchronized with stage tinting, and keep `_CenturyParkBattleWeatherDraw` dual-depth rain/snow/mist/light shafts legible without washing out actors.

## Battle Plate Standards
- All 14 `assets/art/battle_plates/*.webp` are now `2560×1440` RGB WebP (story CGs also `2560×1440`).
- Any plate replacement must preserve camera, ground plane and occluder geometry (correlation `r >= 0.995`, low MAD vs backup), run `godot --headless --path . --import`, inspect live `DISPLAY=:0` screenshots, and pass `tests/chapter1_full_e2e_test.gd` with 0 failures.
- All `assets/art/stroll_scenes/*.webp` backdrops (including `stroll_teahouse_rain.webp`) must remain 100% uninhabited empty plates with zero baked-in figures or stray text so foreground character standees never clash with realistic background strangers.

## 4K Asset Upscaling Lessons
- Before upscaling, back up originals to `.local/upscale_4k/orig/` and grep `tests/` and `tools/` for hardcoded texture sizes (e.g. `century_park_bg` 3200×1280, `song_dynasty_grand_map` width 2560 checks in the E2E test; `generate_pwa_and_itch_visuals` in `tools/build_chapter1_web.py` resizes title layers back to 1920×1080).
- NEVER upscale shader data images: exclude `*mask*`, `*-water.png`, `*-occlusion.png`, and any small low-color PNG (check unique-color count / file size); upscaling them spreads colors and bloats size ~10×.
- For RGBA assets, judge quality with alpha-masked RGB correlation plus `r_alpha`; raw RGB correlation is misleading because transparent pixels change color.
- Local tool: `.local/tools/realesrgan/realesrgan-ncnn-vulkan`. `realesrgan-x4plus-anime -s 4` for busts/UI/character atlases; `realesr-animevideov3-x2 -s 2` is ~5× faster and good enough (r ≥ 0.98) for 1.5× city backgrounds.
- Character battle/roam sprite atlases: 19 sheets under `assets/art/chapter1_cast/` (4 single-frame sprites + 15 padded-grid sheets with `PAD=16` transparent moat, `border_px=0`) are now 2× via `tools/upscale_character_atlases_2x.py` (`--verify-only` checks all 19 sheets in < 2s). All slicers (`hd2d_standee_fighter.gd`, `wuxia_character_motion.gd`, `century_park_stage.gd`, `tea_walk_stage.gd`, `chengdu_actor.gd`, `painted_town_walker.gd`) scale authored 1× regions via `authored_atlas_scale(tex)` so desktop/`--hd-lan` (2×) and compact itch.io `size_limit` (1×) stay aligned. Full retrospective in `docs/PRODUCTION_EXPERIENCE_PLAYBOOK.md` Section 七.
- Bailian (`bailian image edit --model qwen-image-3.0-pro`): run sequentially with ~10 s spacing (parallel calls hit 429). A "no text" prompt strips text baked into the art (e.g. `cg_story_heroines_duo`); check CGs that contain text and keep the original as a fallback.

## Painted-Plate Shadow System
- Per-stage sun is defined in `STAGE_STANDEE_LIGHTING` (`sun_dir_cam`, `shadow_len`, `shadow_opacity`, `shadow_mul_tint`, `penumbra_softness`, `sun_elev_deg`, `sun_side_contrast`, `rim_dir_x`) in `scripts/chapter1/wuxia_scenic_battle_stage.gd`; `_apply_stage_shadow_and_standee_profile()` also aims the 3D `DirectionalLight3D`. Time-of-day changes length/opacity/softness but keeps the azimuth.
- Shadows must darken the underlying plate (sample the plate through the clip-space UV, then multiply by `pow(tint, 2.2)`), never draw a flat grey overlay.
- Calibrate by measuring the luminance ratio of a fighter's cast shadow against a painted shadow in the same plate (target ≈ 0.62–0.66), using `.local/clarity_check/verify_shadows.gd` screenshots plus crops.
- Standee and 2D park shadows auto-detect transparent padding under the feet (`_compute_boot_pad_frac` / `_compute_boot_pad`) so shadows touch the soles.
- Barricade props get `BarricadeGroundShadow` (analytic per-style shadow) in `scripts/chapter1/courtyard_human_stage.gd`; do not re-add flat `PlaneMesh` shadow boxes.
- 2D roam shadows live in the shared `scripts/chapter1/roam_silhouette_shadow.gd` (`blend_mul` silhouette + sole AO; `sync_silhouette` / `sync_silhouette_region`). Century Park `_ParkEllipseShadow`, tea street `_EllipseShadow` and district residents (`shu_qiantang_resident_sprite.gd`) all extend/use it. Keep the `sun_offset` / `set_sun_cast` API (E2E checks `sun_offset.x` sign per zone).
- City player/companion (`addons/cultivation_mode/chengdu_actor.gd`) use a world-projected silhouette driven by `stage.sun` (read `sun.basis`, not `global_basis`, because it runs before the node enters the tree). Keep city shadows short (`g * 0.55`, ≤ 0.40 per unit height; residents ≤ 0.45 h) so they never climb painted walls/facades.
- New shaders are GPU-heavy (12-tap Vogel disk); check Web FPS on Mac mini after shadow changes. `WuxiaSettingsStore` exposes 3 graphics quality tiers (`high`: 12 taps / `2.0x` battle SubViewport cap, `balanced`: 6 taps / `1.35x`, `lite`: 4 taps / `1.0x`) and the `[F3]` `LiveFpsHudBadge` toggle.

## Verification Cadence
- Fast smoke gate (~6s wall-clock, single `scenes/chapter1.tscn` instance): `time /usr/local/bin/godot --headless --path . --script res://tests/fast_smoke_test.gd` (currently 79 checks, 0 failures in < 30s).
- Exhaustive `< 35s` quest, Web font-glyph, multi-resolution cross-container UI & orphan-leak auditor (see `godot-quest-and-ui-audit` skill): `/usr/local/bin/godot --headless --path . --script res://tests/verify_all_quests_and_ui_audit.gd` (currently 4077 checks, 0 failures, 0 warnings across `1600×900`, `1440×900`, `844×390`).
- `tests/chapter1_full_e2e_test.gd` takes ~7 min headless with almost no stdout; wait for `CHAPTER1_FULL_E2E: N checks, 0 failures` (currently 1639).
- Quick visual checks: `.local/clarity_check/verify_clarity.gd`, `verify_shadows.gd`, `verify_park_shadows.gd`, `verify_roam_shadows.gd` (tea / Chengdu / Hangzhou; run with `DISPLAY=:0`). When the physical monitor on `:0` is DPMS-idle, use `RenderingServer.force_draw(true)` (never `await RenderingServer.frame_post_draw`, which blocks indefinitely on X11 vsync) for non-blocking hardware OpenGL screenshot captures.

## Web Export Budget & Preview Verification
- Rounded typography: run `uv run --with fonttools python3 tools/rebuild_rounded_fonts.py` (`ChillRoundGothic_Medium.otf`, SIL OFL 1.1, `hinting=1`, `subpixel_positioning=1`). Keep `ShuCultivationEngineSerif.ttf` scoped to `source-cultivation-engine.json` (~1,116 glyphs) while `ShuChapter1Serif.otf` holds the full ~2,823-glyph union so compact `index.pck` stays ≤ 36.00 MB. `WuxiaSettingsStore.FONT_SCALE_PRESETS` exposes `compact` (960p) / `comfort` (900p default) / `large` (810p).
- Compact build: `python3 tools/build_chapter1_web.py --quiet` → `index.pck` must stay ≤ 36.00 MB and `hangzhou.pck` ≤ 68.50 MB. Compact-only quality/size limits live in the `write_lossy_webp_import` block; `--hd-lan` overrides them.
- HD-LAN build for Mac mini 4K: `python3 tools/build_chapter1_web.py --quiet --hd-lan --output .local/build/chapter1-web-hd`, served by `tools/serve_preview.py --host 0.0.0.0 --port 18825 --directory .local/build/chapter1-web-hd/web`.
- Verify `HTTP 200`, `Content-Encoding: gzip` on `index.pck`, and fresh `Last-Modified` before sharing LAN/Tailscale URLs.
- External streaming voice clips under `.local/voices/` -> `web/voices/` must be encoded as **Ogg Vorbis (`libvorbis -q:a 3`, never `libopus`)** for Godot 4.7 `AudioStreamOggVorbis.load_from_buffer()`, keeping `index.pck` audio bloat at `0 KB` and excluding `/voices/` and `/tts_demo/` from `sw.js` CacheStorage.
