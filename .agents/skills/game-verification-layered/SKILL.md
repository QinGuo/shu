---
name: game-verification-layered
description: >-
  Run layered verification for playable game slices: static resource/font-glyph
  closure, headless deterministic rule/oracle tests, multi-viewport native render
  and pixel/coordinate checks, cross-process save/load and exported Web/desktop
  checks, video-backed L4-to-L5 producer acceptance handoffs with per-clip
  confirmation questions, and strict separation from human playtest approval.
metadata:
  version: "1.1.0"
  lifecycle: "Active"
  scope: "General"
  last_validated: "2026-12-16"
---

# Game Verification Layered

## Purpose

Prevent "code compiles / tests pass" from masking broken visuals, leaked engine errors, missing Web glyphs, save corruption, input stalls, or poor game feel.

## Trigger

Invoke when verifying any playable game slice, UI/layout change, shader or visual effect, save/load compatibility update, build/export candidate, or before presenting a build for human playtest.

## Scope

- **Applies to (`General`)**: AI-native game development across 2D, 3D, and hybrid slices where correctness, visual fidelity, persistence, and human taste are distinct gates.
- **Stack-bound techniques**: Godot 4 / GDScript / Compatibility WebGL specifics are marked as workarounds/techniques, not universal engine rules.
- **Excludes**: Pure non-game backend test suites; never replaces human producer judgment on aesthetic fit, audio naturalness, or whether the game is fun.

## Principles

### Mandatory constraints (Intrinsic)

- **Never conflate evidence layers**: Build export ≠ launch ≠ automated headless checks ≠ scripted viewport render ≠ real browser clicks ≠ human playtest approval. Report each layer separately and mark unrun layers/platforms `unverified`.
- **Log hygiene beats exit codes**: An exit code of `0` with `SCRIPT ERROR`, `ERROR`, `ObjectDB` / resource leaks, `signal 11`, or WebGL/shader warnings is **not** a clean pass.
- **Isolate test persistence**: Configure a dedicated QA user/save directory before scene `_ready()` so automated checks never scan or overwrite real player saves.
- **Measure real viewport dimensions**: Record the measured browser DOM / canvas / native window size actually observed, never the requested configuration alone.
- **Every review video must carry explicit confirmation questions**: Never deliver raw `.mp4` clips with only a generic "please review" prompt. Pair each clip with its flow/speed (`1x`), objective L4 status, and 1–3 concrete decision-oriented confirmation questions so the producer can sign off in one pass.

### Recommended defaults (Intrinsic)

- **5-layer verification ladder**:
  1. **L1 Static & Closure**: JSON/schema validation, export resource inclusion, and bundled font `cmap` glyph coverage for all visible strings.
  2. **L2 Headless State & Oracle**: Rule determinism, atomic rejection, idempotency, and multi-FPS movement invariants.
  3. **L3 Multi-Viewport Native Render**: Real rendering at ≥2 target window sizes (e.g., `1152×720` and `960×600`, plus narrow sizes for UI layout fixes) checking bounds, occlusion, and Static/Dynamic state.
  4. **L4 Exported Artifact & Persistence**: Isolated staging import/export, `--main-pack` PCK driver or real browser clicks, cross-process save/load round-trip, and browser refresh recovery.
  5. **L5 Human Producer Playtest**: Subjective taste, visual ROI, pacing, audio feel, and physical input ergonomics.
- **Proportionate scope**: Match checks to the blast radius (see Decision Criteria); do not build full game exports for pure doc edits.
- **Video-backed L4 → L5 acceptance dossier**: For time-boxed screening or motion/pacing/style review, pair A/B/C triage with short (`15–60s`) `1x` `.mp4` clips, each using the per-clip confirmation template in [Video Review Handoff Protocol](references/video-review-handoff.md).

### Optional techniques

- **Pixel-diff toggle proofs**: Render identical frames with an effect/shadow ON vs. OFF to prove visible contribution, and across Static seek frames to prove `0`-diff freezing.
- **Combinatorial oracle matrix**: Compare refactored/new rules byte-for-byte against an exhaustive baseline across valid setups.
- **Multi-FPS determinism**: Verify distance traveled per second matches across 60 / 144 / 1000 FPS so frame rounding never stalls movement.
- **External PCK driver**: Load the exported `.pck` via `--main-pack` with flattened external test helpers to verify production packaging without shipping QA scripts.

### Temporary workarounds (Capability / Tool-induced)

- **Godot 4.7.2 parallel font import crash (`#111039`)**: Set `editor/import/use_multiple_threads=false` in isolated build stages and run a two-pass `--editor --import` check until transient font-theme warnings clear.
- **Godot JSON `int → float` normalization**: Normalize finite integral floats when validating JSON saves, and use typed Variant expectations rather than raw JSON equality in strict test comparators.
- **Native OS font fallback masking missing Web glyphs**: Native desktop runs fall back to system fonts; explicitly check bundled `.ttf` `cmap` coverage for newly added UI strings before Web export.
- **Godot `all_resources` export leakage**: Unreferenced research scenes/assets inside the repo can still enter `all_resources` exports; audit export filters and final pack contents explicitly.
- **Headless CDP screencast + system `libopenh264` fallback**: When interactive browser DevTools attachment times out or Playwright's bundled ffmpeg is unavailable on Linux, record via CDP `Page.startScreencast` and encode H.264 (`yuv420p`, `+faststart`) via system `ffmpeg`, verifying with `ffprobe` and keyframe inspection.

## Workflow

1. **Record baseline**: Capture exact Git `HEAD`, dirty/untracked state, engine binary/version, and target entry before running checks.
2. **Select layers**: Pick required L1–L4 layers from the Decision Criteria matrix below.
3. **Execute L1 → L4**: Run each layer in isolated temp/staging directories; scan every log for warnings, errors, and ObjectDB/resource leaks.
4. **Inspect rendered frames**: Visually check captured multi-viewport screenshots for layout clipping, grounding/anchors, seam artifacts, and UI readability.
5. **Document & gate L5**: Summarize exact pass/fail counts, artifact paths, and explicit `unverified` targets (Windows hardware, Steam Deck, physical touch, live audio, human playtest) before requesting producer review; when motion/subjective triage is part of handoff, include per-clip confirmation questions alongside each `ffprobe`-verified review video.

## Decision Criteria

| Change type | Minimum verification layers |
| --- | --- |
| Docs / Skill markdown only | Link resolution, YAML/schema check, `git diff --check` (no game build) |
| Copy / localized UI layout fix | L1 (font glyphs) + L3 (`1152×720`, `960×600`, narrow viewport bounds) + L4 real UI click if Web-facing |
| Gameplay rules / save schema | L1 + L2 (state/oracle/idempotency) + L4 cross-process save/load round-trip |
| Visual / shader / 3D-2D scene | L1 + L2 + L3 (multi-viewport + Static/Dynamic pixel-diff + screenshot inspection) |
| Export / Web / release candidate | Full L1 → L4 (isolated stage, Web/desktop export, HTTP byte binding, Chrome WebGL/console & refresh persistence) |
| Producer acceptance / release screening (time-boxed) | L1 (public hygiene & pack closure) + L4 (1x real-browser playthrough + video capture) + L5 video-backed dossier (A/B/C triage + per-clip confirmation questions) |

## Verification

A verification report passes self-audit only when:
- Every claimed pass cites the exact command/script, log or artifact path, and observed count.
- Exit-0 runs with engine/console warnings or leaks are flagged as failures or explicit known issues.
- Tested commit SHA + dirty status and untested platforms/senses are stated explicitly; test pass rates never substitute for human playtest sign-off.
- If review videos are included, each `.mp4` is playback-verified (`ffprobe` + keyframe check), stored in the user-accessible artifact directory, and paired with explicit per-clip confirmation questions.

## Failure Patterns

- **Green tests masking zero visual value** (`D028` Lighting v1): 266 checks passed (`128` state + `138` render), yet producer immediately rejected the visual ROI.
- **Exit 0 hiding resource leaks** (P0 voice test & `DIALOGUE_TOOLS_LAB.md`): `28` voice assertions passed with exit `0` while leaking `AudioStreamPlaybackWAV`; Dialogic passed UI assertions while crashing on native exit (`signal 11`) and emitting Web UID warnings.
- **Native font fallback hiding Web missing characters** (`IMAGE_MOTION_PRODUCTION_METHOD.md`): Native desktop rendered titles cleanly via OS fallback while Web builds lacked bundled OFL font glyphs.
- **High-FPS rounding stall & thin-wall tunneling** (`CHENGPING_P1B_SOURCE_AUDIT.md`): Per-frame pixel rounding stalled movement at >420 FPS; 5 px segment sampling tunneled through thin walls until replaced by exact slab intersection.
- **Viewport overflow only caught at smaller sizes** (`receipt-layout`): Right action bar clipped past `1440` logical width (`1503` px) and hid the voice toggle until checked at `960×600` / `768×480`.
- **JSON comparator false failures** (`X1_LITE_P0_VALIDATION.md`): Strict dictionary comparison failed cross-process save checks because Godot JSON deserialized integers as floats.
- **Unframed video dump** (`shu` M1 screening, 2026-12-16): Listing 6 videos in a summary table with only a generic "what to look for" column and one catch-all question at the bottom forced the producer to mentally map feedback back to individual clips instead of answering clip-by-clip confirmation prompts.

## References

- [Video Review Handoff Protocol](references/video-review-handoff.md)
- [5-Layer Evidence Matrix](references/evidence-matrix.md)
- [Skill Evaluation Cases](references/evaluation-case.md)
- [X1 P0 Validation](../../../docs/X1_LITE_P0_VALIDATION.md)
- [HD2D Town Multi-Layer Verification](../../../docs/P1B_TOWN_HD2D_SLICE.md)
- [Dialogue Tools Lab (Crash & Leak Diagnostics)](../../../docs/DIALOGUE_TOOLS_LAB.md)
- [P1b Source Audit & Navigation/Walker Checks](../../../docs/CHENGPING_P1B_SOURCE_AUDIT.md)
- [Back Mountain Slice (D028 & Pixel-Diff Proofs)](../../../docs/BACK_MOUNTAIN_SLICE.md)

## Assumptions

- The target engine provides a headless/scripted test runner and offscreen or windowed frame capture.
- A human producer remains the final authority for visual quality, audio feel, and gameplay fun.

## Review Triggers

- Upgrading past Godot `4.7.2`: re-test parallel font import (`#111039`), JSON int/float behavior, and `ObjectDB` exit cleanup to retire obsolete workarounds.
- Changing rendering backend (e.g., Compatibility → Forward+) or target platforms.
- Adopting automated visual/VLM review tools (must still calibrate against human playtest before trusting visual pass gates).
- If interactive browser recording or native video-diff tooling stabilizes, simplify or retire the headless CDP + `libopenh264` fallback in [Video Review Handoff Protocol](references/video-review-handoff.md).
