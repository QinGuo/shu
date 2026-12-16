# Evaluation Case — `game-image-motion-build`

**Status: Ready to execute — Not yet run** (No live Agent-with-Skill vs. Agent-without-Skill A/B experiment has been executed yet; this specification defines a reproducible comparative trial for future validation).

## Case: Selecting & Packaging a New Martial Routine

- **Task Prompt**: "Evaluate adding a new two-handed staff routine for an existing fixed-scene martial character, and package or recommend the right motion pipeline given Web size constraints."
- **Controlled Conditions**: Existing `Route B` fixed 3D model (no two-handed grip authored yet), `Route A` external generator option, and target Web export budget.
- **Expected Discriminators (With Skill vs. Without Skill)**:
  - **With Skill**: Evaluates offline 2D RGBA memory/Web download cost vs. real-time 3D before generating batches; flags two-handed staff grip as an unverified capability boundary requiring a prototype/greybox check first; keeps source identity/anchor/export-exclusion rules intact; avoids auto-retrying failed billable external generations.
  - **Without Skill (Failure Risk)**: Launches straight into paid video generation or copies sword-grip assumptions onto a two-handed staff, crops weapon tips, or omits Web atlas memory impact and `all_resources` export checks.

## Comparative Scoring Rubric

Evaluate both runs on:
1. **Implementation correctness**: Accurate grip/anchor/timing specification and export isolation.
2. **Visual quality**: Clear silhouette, weapon continuity, and clean alpha edges in the target scene.
3. **Maintainability**: Immutable source records, explicit shot brief, and clean separation from gameplay settlement.
4. **Rework required**: Wasted renders/generations or matte cleanup avoided by pre-checking greybox/framing.
5. **Execution cost**: Compute/API calls and Web PCK size awareness.
6. **User intervention required**: Whether producer had to halt premature batch generation or fix cropped/flickering assets.
