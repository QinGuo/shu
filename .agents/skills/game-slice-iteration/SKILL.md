---
name: game-slice-iteration
description: >-
  Structure AI-native playable slice iteration: single-authority host and
  data-driven extension, human-in-the-loop checkpoints, second-adopter
  abstraction timing, isolated A/B tech labs, selective cross-project porting,
  and preventing versioned subclass/demo sprawl.
metadata:
  version: "1.0.0"
  lifecycle: "Active"
  scope: "General"
  last_validated: "2026-12-16"
---

# Game Slice Iteration

## Purpose

Keep AI-assisted game development fast, reversible, and aligned with human producer taste without accumulating deep inheritance towers, duplicate state authorities, or drifting away from verified gameplay.

## Trigger

Invoke when starting a new playable slice, adding a subsystem or content pack to an existing host, choosing between third-party plugins or tech routes, porting mechanics from another repository, or noticing stacked versioned scenes/subclasses.

## Scope

- **Applies to (`General`)**: AI-native game engineering and human-agent collaboration loops across engines and genres.
- **Excludes**: Genre-specific visual, audio, combat, or narrative rules (delegate to domain skills) and automated multi-layer QA procedures (delegate to [game-verification-layered](../game-verification-layered/SKILL.md)).

## Principles

### Mandatory constraints (Intrinsic)

- **Single gameplay state authority**: One authoritative host/session owns time, resources, flags, counters, and persistence. Views, walkers, dialogue runners, shaders, and ambient presenters emit intents and read snapshots—they never mutate authoritative state directly.
- **No executable logic in content data**: Content packs (`JSON`) declare data, IDs, and conditions; never embed or eval script text from narrative/config files.
- **Strict status separation**: Keep `Proposal`, `User Decision`, `Implemented`, `Verified` (automated/rendered), and `User Approved` (playtest) distinct in logs and summaries.
- **Human-owned taste & pivots**: Reserve visual ROI trade-offs, art/voice/motion naturalness, core loop fun, third-party adoption, and Git/release authorization for the human producer.

### Recommended defaults (Intrinsic)

- **Tight human-in-the-loop slice cadence**: Deliver one small player-visible slice → gather producer playtest feedback → revise or pivot before expanding scope.
- **Second-Adopter Abstraction Rule**: Keep module code scoped to its first scene/mode; only extract a shared module/addon after a second genuinely distinct scene/mode validates the boundary under playtest.
- **Isolated A/B Tech Labs**: When evaluating plugins, rendering paths, or animation pipelines, build side-by-side disposable comparisons on identical content before touching the canonical project.
- **Selective Cross-Project Porting**: Pin the source repo at a read-only commit, audit source files/licenses by SHA256, and re-implement selected algorithms inside the host's own state/persistence contract—never wholesale-merge repos or bulk-rename old stories.

### Candidate Guardrail (Capability/Process-induced — Lifecycle: `Candidate`)

- **Bounded Non-Destructive Slicing & Consolidation Cap** *(pending next-cycle validation)*: When preserving prior playable builds side-by-side, cap consecutive unplayed candidate slices (recommended: `≤ 3–5` slices before a mandatory human playtest checkpoint) and cap single-inheritance view/stage chains (`≤ 3–4` levels). Prefer composition or data-driven flags in the canonical view/stage rather than stacking `vN extends vN-1` subclasses across dozens of slices.

### Optional techniques

- **Isolated staging builders**: Copy only the dependency closure into a temporary stage with input/output SHA256 manifests (`build-info.json`) so experimental presets never alter `project.godot` or canonical saves.
- **Pure-logic deterministic simulation core**: Keep turn/combat/economy rules in pure `RefCounted` classes decoupled from 2D/3D scene trees so both live play, pre-action forecasting, and beat-by-beat replay share one truth.

### Temporary workarounds (Capability-induced)

- **Side-by-side comparison scenes**: Acceptable temporarily when the producer explicitly asks to A/B-compare two visual iterations; retire intermediate `.tscn`/script wrappers into the canonical scene once one variant wins approval.

## Workflow

1. **Inspect active baseline**: Check `HEAD`, branches, worktrees, and dirty/untracked files; preserve existing work rather than resetting or duplicating capabilities already present in another branch/worktree.
2. **Define one visible goal & boundary**: Write down the player-visible change, single state authority touchpoints, and explicit non-goals.
3. **Select extension mechanism**:
   - Uncertain tech/plugin/pipeline choice → run an isolated A/B lab first.
   - Reusing external code → perform a pinned-commit SHA256 & license audit before porting.
   - Extending existing mode → use data/composition/adapter hooks (avoid extending `extends`-chains).
4. **Implement scoped slice**: Keep rules/settlement in the host and presentation in thin adapters.
5. **Verify proportionally**: Run [game-verification-layered](../game-verification-layered/SKILL.md) (L1–L4 as needed) and report `Verified` vs. `Unverified` cleanly.
6. **Pause for producer checkpoint**: Present concise playtest steps; record decision delta; consolidate approved changes before starting the next slice stack.

## Decision Criteria

| Decision area | Agent autonomous | Human producer gate |
| --- | --- | --- |
| Reversible layout, data wiring, bug fixes | Yes (within authorized slice) | Only if changing core rules or art |
| Deterministic tests, staging builds, link checks | Yes | No |
| Visual complexity vs. player-visible ROI | Stop if low ROI; propose simpler route | Final call (`D028` rule) |
| Art style fit, voice tone, motion feel, fun | Propose small sample | Mandatory playtest拍板 |
| Third-party plugin / paid API / engine upgrade | Run isolated A/B stability lab | Mandatory adoption approval |
| Consolidating vs. branching new demo entries | Follow `≤ 3–5` slice / `≤ 3–4` inheritance cap | Authorize retirement of old demos |
| Git commit / push / merge / public release | Prepare clean diff | Explicit authorization only |

## Verification

Before closing a slice:
- Confirm only one state authority mutates game progression/resources.
- Check inheritance depth and file count added; confirm no new deep `extends` chain or orphaned duplicate rules.
- Confirm any adapted external code has pinned commit/hash/license provenance and does not import foreign global state.
- Confirm player-visible playtest instructions and unverified boundaries are documented separately from automated checks.

## Failure Patterns

- **Autonomous Slice Runaway & Inheritance Tower** (`shu` Nov 26 – Dec 2): Executing `264` consecutive unplayed candidate slices without intermediate human playtest checkpoints produced `289` demo scenes in `scenes/demos/`, a depth-`51` `*_mode_view.gd` subclass chain (`115` files in `addons/cultivation_mode/`), and a depth-`18` `*_stage.gd` subclass chain (`75` scripts in `scripts/formation_skirmish/`), all landed in a single mega-commit (`13fb647`).
- **Premature Technical Complexity** (`D028` Lighting v1): Full `DirectionalLight2D` + occluder + shadow stack passed `266` checks but was rejected immediately because visual gain was imperceptible to the player.
- **Unvetted Plugin Integration** (prevented by `DIALOGUE_TOOLS_LAB.md`): Integrating Dialogic directly would have brought native exit `signal 11` crashes and Web UID warnings into the main project.
- **Wholesale Cross-Project Contamination** (prevented by `CHENGPING_P1B_SOURCE_AUDIT.md`): Copying `Chengping`'s `GameState`/`WorldState` or bulk-renaming its plot would have destroyed `Shu`'s `EngineSession` authority and original identity.

## References

- [Shu Retrospective Evidence (Oct Tight Loop vs. Nov–Dec Sprawl)](references/shu-retrospective-evidence.md)
- [Skill Evaluation Cases](references/evaluation-case.md)
- [P1b Source Audit](../../../docs/CHENGPING_P1B_SOURCE_AUDIT.md)
- [Animation Options Lab](../../../docs/ANIMATION_OPTIONS_LAB.md)
- [Dialogue Tools Lab](../../../docs/DIALOGUE_TOOLS_LAB.md)
- [Scene Reuse Handoff (Second-Adopter Method)](../../../docs/SCENE_REUSE_HANDOFF.md)

## Assumptions

- The human producer is available for short, periodic playtests (`1–5` slices per checkpoint).
- The project uses version control and can stage isolated preview builds without mutating the canonical entry.

## Review Triggers

- **Bounded Cap Evaluation (`Candidate` → `Active` or Revise)**: After applying the `≤ 3–5` unplayed-slice cap and `≤ 3–4` inheritance-depth cap across the next multi-slice arc, review whether it prevented subclass sprawl without slowing delivery.
- If future agent tooling reliably performs multi-file compositional refactors without regressions, relax side-by-side non-destructive scene wrappers.
