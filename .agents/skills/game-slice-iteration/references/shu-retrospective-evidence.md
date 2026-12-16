# Shu Retrospective Evidence — Slice Iteration & Architecture

This record summarizes observed quantitative and qualitative evidence from `shu` (`ee55743` through `13fb647`, Oct–Dec 2026).

## 1. Tight Human-in-the-Loop vs. Open-Loop Expansion

| Phase | Cadence & human feedback | Architectural outcome | Verification status |
| --- | --- | --- | --- |
| **Oct 4–24 (`ee55743` → `34051e4`)** | 1–2 slices per human playtest (`D015`–`D058`, P0, P1a). Fast course corrections caught Lighting v1 low ROI (`D028`), weak clouds, flat SVG cat (`D038`), squashed incense burner (`D050`), wrong petting cursor (`D052`), floating desk, dusk seam (`D057`), and voice tone (`v1–v3`). | Clean module extraction via Second-Adopter Rule (`EnvironmentPresenter` + `AmbientLifePresenter` validated on Back Mountain → Tingyu Corridor → Courtyard → Tea Pavilion). Single-authority `EngineSession` built and verified across P0/P1a/P1b. | Automated checks + native + Chrome + explicit producer playtest approvals recorded per milestone. |
| **Nov 26 – Dec 2 (`7c992c5` → `13fb647`)** | `264` consecutive `实施候选` entries generated in `docs/DECISIONS.md` without intermediate human playtests (`55` entries in `docs/DEVELOPMENT.md` ending with `玩家试玩待验证`). | **Non-destructive additive subclassing sprawl**: `addons/cultivation_mode/` grew to `115` files with a **depth-51** `*_mode_view.gd` inheritance chain (`duel_rematch_mode_view.gd` → ... → `mode_view.gd`); `scripts/formation_skirmish/` grew to `75` files with a **depth-18** `*_stage.gd` inheritance chain; `scenes/demos/` accumulated `289` scene files; `games/` grew to `263` files. | Extensive automated checks (`49` suites / `3,683` checks, `6,950` oracle outcomes, Chrome/native checks), **zero human playtest approvals** recorded for the `264` candidates. |

### Key Takeaway

Non-destructive additive subclassing (`vN extends vN-1`) preserves every historical demo safely when an agent is working autonomously, **but** without a periodic human checkpoint and consolidation rule, it compounds into extreme inheritance chains (`51` levels deep) that are fragile to refactor and hard for humans or agents to navigate.

## 2. Isolated A/B Lab Evidence

- **Animation Options Lab (`ANIMATION_OPTIONS_LAB.md`)**: Compared Godot 2D `Skeleton2D`, Blender 30 fps frames, and Blender glTF 3D on identical `motion.json` curves. Human initially picked Route A (2D bones), discovered back-turn & anatomy limits on playtest, pivoted via zero-cost CMU greybox (`SWORD_MOCAP_STUDY.md`), then settled on fixed 3D model offline RGBA frames (`Route B`) for cultivation sword practice and real-time 3D oblique stages for hex combat (`2026-11-30`).
- **Dialogue Tools Lab (`DIALOGUE_TOOLS_LAB.md`)**: Evaluated Dialogue Manager `v4.1.0` vs. Dialogic `2.0-alpha-20` in an isolated stage under `third_party/` (`.gdignore`). Exposed Dialogic native exit `signal 11`, `ObjectDB` leaks, Web UID warnings, and Godot 4.7.2 parallel TTF import crash `#111039` **before** polluting `project.godot` or formal `EngineSession`.

## 3. Selective Cross-Project Adaptation (`CHENGPING_P1B_SOURCE_AUDIT.md`)

- Read-only pinned commit (`a4a6c1cc1ed9ab4ad7d49291bc8b8d7222c9f6c6`) audit of `Chengping` with per-file SHA256 and license separation (`GODOT-VIEWPORT-LICENSE.txt` MIT scope kept separate from proprietary GDScript).
- Adapted only navigation/walker algorithms (`town_navigation.gd`, `town_walker.gd`, HD2D viewport unprojection) into `Shu`'s `EngineSession` + `walks_contract.gd` contract, catching and fixing 5 px thin-wall tunneling and >420 FPS pixel-rounding stall before merging.
