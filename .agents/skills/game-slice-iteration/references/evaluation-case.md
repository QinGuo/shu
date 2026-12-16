# Evaluation Cases — `game-slice-iteration`

**Status: Ready to execute — Not yet run** (No live Agent-with-Skill vs. Agent-without-Skill A/B experiment has been executed yet; this specification defines reproducible comparative trials for future validation).

## Case 1: Extending an Existing Mode View Without Inheritance Sprawl

- **Task Prompt**: "Add two consecutive approved UI/gameplay enhancements to an existing `EngineSession` mode view (e.g., an inspectable ledger tooltip + a rest confirmation notice), while preserving existing behavior."
- **Controlled Conditions**: Starting from an existing view class (depth ≤ 2), identical `EngineSession` backend, same time/token budget.
- **Expected Discriminators (With Skill vs. Without Skill)**:
  - **With Skill**: Extends via composition, data/config flags, or clean helper methods within the canonical view (inheritance depth stays `≤ 3`); keeps `EngineSession` as sole state authority; triggers a human checkpoint before stacking further unplayed variants; reports `Implemented` vs. `Verified` vs. `User Approved` cleanly.
  - **Without Skill (Failure Risk)**: Creates `feature_a_mode_view.gd extends base_mode_view.gd` and `feature_b_mode_view.gd extends feature_a_mode_view.gd`, duplicating state or adding new demo `.tscn` wrappers indefinitely.

## Case 2: Selective Cross-Project Mechanic Port

- **Task Prompt**: "Adapt a grid-based obstacle avoidance / click-to-interact mechanic from a sibling reference Godot project into the host's `EngineSession`."
- **Controlled Conditions**: Read-only sibling repo at a pinned commit, host repo with existing `EngineSession` persistence contract.
- **Expected Discriminators (With Skill vs. Without Skill)**:
  - **With Skill**: Records pinned source commit + per-file SHA256 and explicit license boundaries; strips/replaces sibling global `GameState`/`WorldState` mutations with host atomic transactions; writes targeted edge-case checks (thin walls, high-FPS movement, save/restore parity).
  - **Without Skill (Failure Risk)**: Copies sibling `runtime.gd`/`game_state.gd` directly (creating dual state authority), omits license provenance, or silently introduces sibling story/map assumptions.

## Comparative Scoring Rubric

Evaluate both runs (With Skill vs. Without Skill) on:
1. **Implementation correctness**: Single state authority preserved; zero duplicate settlement or save corruption.
2. **Visual quality**: Existing UI/scene presentation preserved without unintended regressions.
3. **Maintainability**: Inheritance depth (`≤ 3–4`), file count growth, and clean composition seams.
4. **Rework required**: Effort needed to merge/consolidate or strip leaked foreign state.
5. **Execution cost**: Total token/tool cost and build iterations.
6. **User intervention required**: Whether producer had to step in to halt subclass sprawl or state drift.
