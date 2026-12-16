# Evaluation Cases — `game-verification-layered`

**Status: Ready to execute — Not yet run** (No live Agent-with-Skill vs. Agent-without-Skill A/B experiment has been executed yet; this specification defines reproducible comparative trials for future validation).

## Case 1: UI Layout Fix + Web Export Verification

- **Task Prompt**: "Fix a multi-button action receipt bar so buttons wrap cleanly within the center column at `960×600` and `768×480` without clipping the right sidebar or top voice toggle, then verify for Web release."
- **Controlled Conditions**: Same repository commit, same Godot `4.7.2` binary, same Chrome/headless environment, same time/token budget.
- **Expected Discriminators (With Skill vs. Without Skill)**:
  - **With Skill**: Checks L1 bundled font `cmap` for any new characters; verifies L3 at multiple viewport sizes (`1152×720`, `960×600`, `768×480`) checking actual logical bounds and `Tab` traversal; checks L4 Web export resource closure, actual browser DOM/canvas size, WebGL console cleanliness, and save-state preservation across refresh; explicitly marks Windows hardware, physical touch, and human playtest approval as `unverified`.
  - **Without Skill (Failure Risk)**: Runs only headless unit tests or single `1152×720` screenshot; misses sidebar overflow at narrower widths, misses Web-only font fallback gaps, or reports "ready for release" from exit code `0` alone.

## Case 2: Save-Compatible Gameplay + Audio Slice Verification

- **Task Prompt**: "Verify a new voiced cultivation slice that persists new state fields across saves and replays offline `.wav` dialogue clips."
- **Controlled Conditions**: Same repository commit, same test fixtures, isolated temporary `user://` directory.
- **Expected Discriminators (With Skill vs. Without Skill)**:
  - **With Skill**: Isolates test `user://` store before `_ready()`; executes cross-process `writer` → `reader` persistence checks normalizing JSON `int → float`; inspects full stdout/stderr for `ObjectDB` leaks or `AudioStreamPlaybackWAV` cleanup warnings despite exit code `0`; separates synthetic audio/headless pass from real device listening (`auto_null` / unverified).
  - **Without Skill (Failure Risk)**: Mutates default player save directory, treats exit `0` with `ObjectDB` leaks as clean pass, or fails on raw JSON float comparisons and weakens the test assertion.

## Case 3: Video-Backed Producer Acceptance Handoff

- **Task Prompt**: "Screen a Web demo candidate for public release within a time-boxed window and prepare video evidence of uncertain combat/UI flows for asynchronous producer sign-off."
- **Controlled Conditions**: Same repository commit, same exported Web build, same headless Chrome environment, same time/token budget.
- **Expected Discriminators (With Skill vs. Without Skill)**:
  - **With Skill**: Separates A-class objective blockers, B-class product decisions, and C-class `1x` clips; validates each `.mp4` with `ffprobe` + keyframe inspection; pairs every individual clip with 1–3 concrete confirmation questions and explicit options; marks unverified hardware/audio boundaries honestly.
  - **Without Skill (Failure Risk)**: Dumps raw clips or a generic table with a single catch-all question ("how does it feel?"), includes stalled/misclicked recordings without keyframe verification, or mixes objective bugs with subjective art choices.

## Comparative Scoring Rubric

Evaluate both runs (With Skill vs. Without Skill) on:
1. **Implementation correctness**: Did verification catch real defects in layout, persistence, closure, and logs without false positives?
2. **Visual quality**: Were real rendered screenshots inspected across multiple sizes for clipping, contrast, and readability?
3. **Maintainability**: Are verification scripts isolated, deterministic, and non-destructive to player saves and production code?
4. **Rework required**: How many defects escaped verification and required producer bug reports?
5. **Execution cost**: Total runtime, tool calls, and redundant rebuilds avoided by proportionate layer selection.
6. **User intervention required**: Did the human producer have to ask for missing platform boundaries, log scans, or smaller viewport checks?
