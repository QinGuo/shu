# Evaluation Case — `game-art`

**Status: Ready to execute — Not yet run** (No live Agent-with-Skill vs. Agent-without-Skill A/B experiment has been executed yet; this specification defines a reproducible comparative trial for future validation).

## Case: Reference-Driven Character Pose Variants in a Live Scene

- **Task Prompt**: "Generate two new indoor emotional pose variants (blink and attentive listening) for an existing 2D character sprite so they align pixel-for-pixel with the desk anchor and existing watercolor style."
- **Controlled Conditions**: Existing `1086×1448` RGBA character sprite + live scene background, configured `art/config.json` and provenance manifest, offline dry-run or authorized single-sample scope.
- **Expected Discriminators (With Skill vs. Without Skill)**:
  - **With Skill**: Inspects the live scene and existing character sprite first; follows reference-to-production routing with exact prompt files and `art_manifest.py` / `qwen_image.py` serial provenance; detects RGB-only / baked-checkerboard / shift issues in generated output and uses local polygon delta compositing over the original RGBA to preserve anchor & silhouette; verifies inside the actual scene rather than on a checkerboard.
  - **Without Skill (Failure Risk)**: Replaces the original RGBA sprite with a shifted or checkerboard-contaminated RGB output, breaks desk/anchor alignment, skips provenance/SHA256 logging, or retries billable API calls automatically on uncertainty.

## Comparative Scoring Rubric

Evaluate both runs on:
1. **Implementation correctness**: Alpha integrity, pixel-locked anchors, and complete `art/manifest.jsonl` provenance.
2. **Visual quality**: In-scene style, value, edge quality, and zero checkerboard/halo artifacts.
3. **Maintainability**: Reproducible prompt files, repo-relative paths, and untouched original source records.
4. **Rework required**: Extra cleanup rounds needed due to shifted anchors or uncalibrated batches.
5. **Execution cost**: Minimal billable calls (small sample validated before batch).
6. **User intervention required**: Whether producer had to reject checkerboard artifacts or mismatched styles.
