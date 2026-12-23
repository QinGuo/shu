# Godot 4 Quest, UI, Leak & WebGL2 Audit Pitfalls

Proven failure patterns discovered and fixed during `shu` full-game verification:

## 1. Web Missing Glyphs Masked by OS Fallback
- **Symptom**: Symbols like `▾` (U+25BE), `☾` (U+263E), `⚔` (U+2694) look fine on desktop Linux/macOS because Godot falls back to `SystemFont`, but turn into `□` boxes in Web exports.
- **Fix**: Scan every `.gd` and `.json` file against the Web-bundled `FontFile`s only (`wf.has_char(cp)`). Replace stray symbols with already-bundled equivalents (`·`, `◆`, `★`, `▶`) to avoid inflating `.pck` budgets with font rebuilds.

## 2. `TextureRect.new()` Allocated Before Null-Checking Texture
- **Symptom**: Exit prints `WARNING: 2 RIDs of type "CanvasItem" were leaked` / `4 ObjectDB instances were leaked` even when tests exit `0`.
- **Root cause**: Creating a node (`var av := TextureRect.new()`) before checking `if tex != null: add_child(av)` silently leaks the node whenever `tex == null` (e.g., generic enemies without portraits).
- **Fix**: Always resolve the texture/data **first**, and only call `Node.new()` inside the `if tex != null:` branch. Locate existing leaks in seconds via `Performance.OBJECT_ORPHAN_NODE_COUNT` deltas + `Node.print_orphan_nodes()`.

## 3. Compact Mobile Landscape Height Overflow (`844×390` → `1558×720`)
- **Symptom**: Overlays tuned for `1440×900` look fine on desktop, yet clip buttons/hints off the bottom at `720px` logical height (e.g. `build` overlay bottom feedback label at `y=725`, `ten_stages_gallery` rows 13–14 past `y=720`).
- **Fix**:
  - Wrap multi-row catalogs/grids in a `ScrollContainer` (`horizontal_scroll_mode = DISABLED`).
  - Gate tall vertical margins and chart `custom_minimum_size.y` on `vp.y < 780.0`.
  - Check responsive breakpoint thresholds against `1440×900` too (e.g., `vp.x < 960` failed to drop a centered micro-hint bar below top-right HUD buttons at `1440×900`).

## 4. Dynamic Map/World Nameplates Colliding Across Containers
- **Symptom**: Sibling-only overlap checks miss collisions between separate layers (`ParkBeastPill_*` vs `ParkPill_*`, `MainQuestBar` vs city map pins, `SongMapQuickEnterCard` vs dense cluster pins, diagnostic `LiveFpsHudBadge` vs top/bottom corner buttons).
- **Fix**:
  - Audit **cross-container pairwise button intersections** using effective clipped visible rects (intersected with every `ScrollContainer`/`clip_contents` ancestor).
  - Run a lightweight collision push-up / candidate-selection solver when anchoring floating badges near map pins or moving NPCs.
  - Anchor floating pills by full button width (`scr_x ± width * 0.5`) when gating off-screen visibility so edge pills never half-clip.

## 5. `DISPLAY=:0` Screenshot Hangs on `await RenderingServer.frame_post_draw`
- **Symptom**: Headless/locked X11 sessions stall forever on `await RenderingServer.frame_post_draw` when generating screenshots.
- **Fix**: Call `RenderingServer.force_draw(true); await process_frame; RenderingServer.force_draw(true); var img := root.get_texture().get_image()` with `root.mode = Window.MODE_WINDOWED`.

## 6. GDScript / Godot 4 Gotchas in Audit Scripts
- `Rect2` has no `.round()` method — format with `"(%.0f,%.0f %.0fx%.0f)"`.
- `var x := JSON.parse_string(...)` triggers `Warning treated as error` — annotate explicitly (`var x: Variant = ...`).
- `scenes.json` fields like `foreground` may be either a `String` path or a `Dictionary` (`{"texture": "..."}`); normalize before `ResourceLoader.exists()`.
- When testing an overlay that switches `_view_mode = "game"`, remember to remount the release title screen before re-checking `"title"` on subsequent resolutions.
- Always click real close buttons (`CloseOnboardingBtn`) rather than calling `queue_free()` on cached child modals owned by a parent view.
