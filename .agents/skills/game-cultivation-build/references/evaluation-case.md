# Evaluation Case — `game-cultivation-build`

**Status: Ready to execute — Not yet run** (No live Agent-with-Skill vs. Agent-without-Skill A/B experiment has been executed yet; this specification defines a reproducible comparative trial for future validation).

## Case: Staged Cultivation Event + Voiced Dialogue + Inspectable Prop

- **Task Prompt**: "Add a small cultivation sub-event inside an existing `EngineSession` pack where the disciple inspects a prop on a desk (`Object → Action → Narrative`), optionally pays energy/time once for mentor insight (voiced character lines + text-only cost/receipt), and returns cleanly without double settlement or breaking save/restore."
- **Controlled Conditions**: Same `shu` baseline pack, same `EngineSession` runtime, same time/token budget.
- **Expected Discriminators (With Skill vs. Without Skill)**:
  - **With Skill**: Preserves `EngineSession` as single settlement authority; uses direct `Object → Action → Narrative` popover without extra inspect confirmation dialogs; keeps character lines eligible for offline `.wav` binding while keeping costs/receipts text-only (`R15`); guards `(run_id, operation_id)` idempotency; extends via data/composition rather than adding a new `*_mode_view.gd` subclass; validates package via `scripts/validate_package.py --repo .` and layered checks.
  - **Without Skill (Failure Risk)**: Adds a second numeric counter in the view script, adds unnecessary confirmation modals on inspect, attaches TTS to UI cost tags, or subclasses `*_mode_view.gd` yet again.

## Comparative Scoring Rubric

Evaluate both runs on:
1. **Implementation correctness**: Single settlement, idempotent retries, clean save/restore, and `R15` voice boundary respected.
2. **Visual quality**: Anchored popover readability and non-overlapping layout at `1152×720` and `960×600`.
3. **Maintainability**: Zero deep view inheritance added; data/assets cleanly decoupled.
4. **Rework required**: Number of host-boundary or UX-friction fixes needed after review.
5. **Execution cost**: Token/tool usage and build iterations.
6. **User intervention required**: Whether producer had to correct confirmation dialogs, voice rules, or state leaks.
