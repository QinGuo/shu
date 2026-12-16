# Video-Backed Producer Acceptance Protocol (L4 → L5 Handoff)

## Purpose & Trigger

Use this protocol when handing off a playable build for human producer sign-off (L5) under limited review time, or whenever pacing, combat readability, animation feel, camera framing, or cross-scene visual harmony cannot be judged reliably from static screenshots alone.

## Consolidated A / B / C Triage Dossier

Group screening findings into three non-overlapping buckets so the producer can approve fixes, make product calls, and judge subjective feel in a single pass:

- **A — Objective Blockers**: Verified packaging, hygiene, leak, crash, or layout-clipping defects with concrete fix proposals for bulk sign-off.
- **B — Product & Scope Decisions**: Non-bug scope, naming, visibility, or style-consistency calls that require explicit producer choice before changing code or content.
- **C — Video-Backed Subjective Clips**: Short real-speed (`1x`) gameplay recordings covering areas where correctness passes L4 checks but timing, readability, or taste remain uncertain.

## Mandatory Per-Clip Confirmation Block (Template)

Every delivered `.mp4` clip **MUST** have its own structured confirmation block immediately alongside its link—never a bare list of files or a single catch-all question at the end of a dossier:

```markdown
### Clip <N>: <Scene / Flow Title>
- **Video**: [clip_name.mp4](file:///.../clip_name.mp4) (`<duration>s`, `<width>x<height>`, `1x` speed)
- **Flow covered**: <One sentence naming the exact path and actions executed.>
- **Already verified (L4)**: <Objective automated facts: 0 console/WebGL errors, 0 failed requests, settlement reached, save/reload persistence, etc.>
- **Questions for confirmation**:
  1. **[<Dimension: 节奏 / 可读性 / 美术统一 / 信息密度>]** <Concrete observation anchored to a moment in this clip> — **<Choice A / Choice B (with recommended default if applicable)>**?
  2. ...
```

## Clip Capture & Verification Rules

1. **Split by player journey (`15–60s` per clip)**: Keep each clip focused on one coherent loop or encounter instead of a multi-minute monolith.
2. **Capture at `1x` speed for feel & readability**: Do not speed up clips (`2x`/`4x`) when asking the producer to verify motion timing, hit clarity, or dialogue/UI rhythm.
3. **Verify playback integrity and real framing**: Run `ffprobe` on every final `.mp4` (valid H.264 `yuv420p` stream, non-zero duration) AND visually inspect at least one extracted keyframe `.png` via image reading to prove the intended scene/action was actually captured (catching missed clicks, slow loads, or stalled menus before handoff).
4. **Deliver to an accessible artifact directory**: Copy verified `.mp4` clips and keyframe `.png`s into the conversation's artifact directory so clickable `file://` links work directly for the producer.
5. **Preserve L4 → L5 boundaries**: Explicitly list unverified platforms, hardware, and senses (e.g., virtual `auto_null` audio, untested Windows GPUs, external platform iframes) outside the claims of the video handoff.

## Tool-Induced Workaround: Linux Headless Browser Recording

*Temporary workaround (observed in `shu` M1 Web screening, `2026-12-16`; re-evaluate when interactive browser DevTools recording or Playwright's bundled ffmpeg stabilizes).*

When interactive Chrome DevTools MCP attachment times out or Playwright's bundled ffmpeg binary is missing on Linux:
1. Drive the exported Web build in headless Chrome with Playwright and record frames via CDP `Page.startScreencast`.
2. Encode PNG frames via a timestamp-weighted `ffmpeg` concat demuxer using system `libopenh264` (`-pix_fmt yuv420p -movflags +faststart`).
3. Verify the resulting `.mp4` with `ffprobe` and inspect keyframe captures before including it in the dossier.
