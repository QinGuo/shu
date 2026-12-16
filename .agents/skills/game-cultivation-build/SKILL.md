---
name: game-cultivation-build
description: "Build and iterate fixed-scene cultivation/life-sim mode in an existing Godot GDScript game: time/energy, activities, growth, character events and side quests such as tea through staged fixed scenes, object inspection, documents and short memories. Use for cultivation-mode implementation and playtest feedback; not free-roaming exploration, combat, standalone story engines or game initialization."
metadata:
  version: "0.3.0"
  lifecycle: "Active"
  scope: "Genre-specific"
  last_validated: "2026-12-16"
---

# Game Cultivation Build

## Purpose & Scope

Build and iterate fixed-background/panel cultivation modes (time/energy/growth loops, mentor dialogue, voiced episodes, object-centered side quests, and linked town/martial transitions) without duplicating gameplay state authority or detaching narrative from player choices.

- **Applies to (`Genre-specific`)**: Fixed-scene martial/life-sim cultivation loops in Godot/GDScript (`EngineSession` or host-equivalent state).
- **Excludes**: Free-roaming action RPGs, standalone visual-novel engines, and general slice/QA orchestration (delegate iteration governance to [game-slice-iteration](../game-slice-iteration/SKILL.md) and layered verification to [game-verification-layered](../game-verification-layered/SKILL.md)).

For ordinary cultivation activities, build the loop: select activity → validate availability and prepare required presentation → perform with the host-defined settlement point → show actual time/energy/growth changes → return to the activity panel. Preserve the existing host transaction order; a visual sequence does not decide when to charge. Keep the interactive method: user direction → playable mode slice → user playtest decision → revision → next acceptance point.

This skill specializes in fixed-background/panel cultivation mode. Training, rest, study, character interactions and staged side quests are registered activities/events; include only those requested or already present. A side quest is an embedded branch of cultivation mode. It may use fixed scene profiles, inspectable objects, documents and short memories. Keep its context until the host declares the whole quest complete; completing a stage or closing an object view does not return to the main activity panel. Preserve an explicit project/user-defined interruption policy when one exists. Free-roaming exploration, combat, standalone story engines and unrelated modes require their own workflow.

## Start with the active project and authorized slice

1. Read the effective repository rules, branch/HEAD and worktree status. Follow required kickoff reads; this skill does not replace them with a summary.
2. Check relevant worktrees and working changes before treating a missing feature in this checkout as unimplemented. Preserve existing hosts and compare dependencies before choosing a scoped integration. Identify approved mode rules, the selected activity/event and the runtime actually installed. Distinguish approved decisions, proposals, implemented behavior and observed verification.
3. For shu, read [project binding](references/shu-binding.md). For another project, use its actual IDs, routing and capabilities; do not copy shu's cast or story locations.
4. A design-only request produces a proposal. It does not install this skill, extract runtime modules or start a game. An implementation request covers its selected cultivation activity/event; commits, remote saves and releases follow existing authorization.

## Specify the cultivation activity or event

For a small wording or layout correction, reuse the active slice card and source references. Change the affected content/layout, check the changed branch or view, and record the feedback delta. Do not create a new episode, extract a framework or expand into full-platform regression unless the change affects those behaviors. Mandatory project reads still apply.

Create or update a [mode slice card](assets/slice-card.template.md): selected activity, authoritative time/energy/growth rules, availability, entry/return behavior, source constraints for any attached event, reused capabilities and player-visible acceptance points. For a side quest, separate stage completion from whole-quest completion, declare its return gate, and show incomplete future content honestly without inventing completion or automatically returning to the main panel. Do not invent costs or relationship systems to fill a template.

Do not silently invent replacements for named characters, rewrite the ending or schedule a stored draft for implementation. Label connective dialogue and new details as adaptations. Ask only for missing details that materially affect the story or execution boundary; make reversible layout choices and continue independent work.

Keep authored event sources at their designated location and pin their origin. See the [cultivation event contract](references/content-contract.md), [activity catalog example](assets/mode.example.json) and [event example](assets/episode.example.json). A larger story may supply one selected cultivation event; its other gameplay is outside this skill.

For a multi-stage side quest, read [side-quest integration](references/side-quests.md); for tea also read its linked adaptation plan and selected original sections. Preserve reveal order and recurring object IDs. Track prerequisites, completed milestones and return context in host state; viewing again must not repeat settlement or reveal later-stage information. Supporting a quest in this skill does not schedule its full implementation.

## Read and reuse selectively

- After mandatory project reads, inspect the selected source, affected characters/scenes/actions, their interface definitions and relevant tests. Use indexes to choose dependencies; invalidate cached summaries when source hashes or contract versions change.
- Record the affected file list and contract versions in the slice card. If a story is too large, split at a meaningful narrative boundary and keep ending constraints in every applicable card.
- Prefer a scene/profile or content change when existing capabilities suffice. Extend a shared module only for a concrete missing capability; use a second real use case before making a general abstraction.
- Keep one runtime authority in the repository. Do not duplicate addon code into the skill or editor plugin. For fixed painted environments route to repository `game-painted-scene-build`; for scene capabilities and ambient scheduling route to `game-ambient-life-build` when present. These are production-method skills, not runtime libraries. Retain the installed host adapter; do not invent an addon dependency.

## Object interaction within a side quest

Use Object → Action → Narrative: select the scene prop, show its anchored contextual actions, then display passive narrative feedback. Ordinary inspect/ask/repair actions execute directly; display costs for cost-bearing actions and charge inspection/reading only if explicitly defined by the host; confirmation is reserved for explicitly irreversible/high-risk actions. For scene-object work, read [object interaction](references/object-interaction.md) and its [illustrative data example](assets/scene-objects.example.json). Reuse the host's installed presentation components; story logic and resource settlement stay in host/data. Do not add a second bottom-button or global-menu path for the same prop.

## Implement the cultivation loop

Use the project's installed runtime. The [runtime contract](references/runtime-contract.md) describes proposed signatures, not an assumption that those classes exist. shu now has two independent entries: the formal `main.gd` / `demo_state.gd` host, and the independent `addons/cultivation_mode` content engine loading JSON packs. Select the authorized entry and its single state authority; see the [current binding](references/shu-binding.md). The v0.2 slices add content-configured five-motion playback and Tea A/B object investigation with safe branch checkpoints. The formal host retains full Tea; later Tea stages and document/memory presentation in the new engine, plus environment migration, remain separate scope.

For activities with character clips or delayed completion, read [animated-activity integration](references/animated-activity-integration.md): preflight resources before charging, pass the real receipt, guard completion identity/readiness, and return through the existing host. Keep isolated review controls and their pause semantics out of the formal flow.

Keep stable character, scene and action IDs. Resolve display names from the cast. Use whitelisted host actions; validate before committing state, return actual cost/gain and guard retried selections. Separate narrative progress and game time from presentation weather time. Keep UI independent of scene lighting.

The host rules/state own day/time, energy, growth and any existing relationship values. The mode controller owns activity availability display, interaction occupancy and return to the panel; do not create a second numeric state authority. Check eligibility against current state before settlement. A rejected action changes no resources and retains occupancy. Graph event actions follow `failure_next`; direct contextual object actions show the host rejection reason in the passive journal and stay in the branch. For ordinary character events, end/cancel releases occupancy. For an embedded side quest, stage end, object close, Escape and recoverable failures retain the branch; only its authorized whole-quest return gate releases it. Rest within the branch can advance time without returning to the main panel. A restart is a new run, not an early return within the same quest. When an explicitly awaited narrative cue exists, its acknowledgement is tied to the active session/node/cue instance; obsolete or reset callbacks cannot advance it. This cue protocol does not require confirmation for ordinary object inspection.

A cast ID does not guarantee an available portrait. Check the asset index; use an appropriate text-only entrance or authorized new art when needed. Do not relabel another character's image as the new character. A new dialogue branch does not automatically add an unrelated activity.

Use only node types supported by the installed runtime and its declared contract version. The shu content engine currently supports `say`, `choice`, `end`; registered animated actions in v0.2 do not implement the proposed event `cue` protocol. Validate references before activation. Never execute script text from narrative data. Preserve source art, provenance and notices when adapting assets.

## Presentation observers

Environment and Ambient Life are presentation observers. They may read authoritative time, weather and foreground/busy state; they must not independently modify energy, gameplay time, growth or quest progress. Cultivation host state remains the sole gameplay authority. The scene adapter maps presentation parameters to its nodes, materials, paths, contact anchors and hitboxes; neither a skill nor a presenter owns a second settlement path.

## Dialogue & voice boundary

- **Mandatory**: Character-authored lines (`say` / `choice`) may bind pre-generated offline `.wav` clips with subtitles always visible; task goals, option labels, cost tags, action receipts, and system messages stay text-only even when dialogue mentions mechanics or numbers (`R15`).
- **Recommended**: Deduplicate playback by `(content_fingerprint, run_id, event_id, node_id)` so UI redraws or toggling voice ON never replay the active line; stop stale audio on cancel, settlement, pack switch, reset, load, or exit.
- **Workaround / Unverified boundary**: Missing `.wav` files degrade gracefully to readable text; in `shu`, `player_yanqiu` v3 voice is locally confirmed (`cosyvoice-v3-flash` / `longanyang`), whereas `mentor_zhixian` v2 and X1 real-speaker listening (`auto_null`) remain unverified.

## Constraint tiers, failure patterns & lifecycle

- **Mandatory (Intrinsic)**: One authoritative `Session`/`Host` owns time, energy, growth, flags, and receipts; `Object → Action → Narrative` uses direct execution + passive journal (never extra confirmation dialogs for ordinary inspect/ask/repair); side quests remain branch-locked until explicit terminal completion; never execute script text from narrative JSON.
- **Recommended (Intrinsic)**: Preview time/energy opportunity costs before action commitment when finite time is core gameplay; extend views via composition/data rather than stacking subclass chains (see [game-slice-iteration](../game-slice-iteration/SKILL.md)).
- **Optional**: Deterministic replay/rehearsal links from action receipts back to training/combat encounters without charging a second time.
- **Workaround (Capability-induced)**: Reject malformed/float-encoded integers at JSON restore boundaries (Godot JSON reads ints as floats); keep `validate_package.py` offline checks separated from Godot runtime verification.

### Failure patterns

- **Confirmation-modal friction** (`D023`): Multi-step view/repair/ask confirmation popups slowed investigation until replaced by direct `Object → Action → Narrative` with anchored popovers.
- **Side-quest context leak**: Returning to the main activity panel on intermediate stage completion or Escape breaks narrative continuity.
- **Double settlement & stale callbacks**: Missing `(run_id, operation_id)` guards allow animation retries or closed views to settle twice.
- **View inheritance sprawl**: Extending `*_mode_view.gd` per slice in `addons/cultivation_mode/` created a depth-51 inheritance tower (`115` files); consolidate via composition and periodic playtest checkpoints.

### Assumptions & review triggers

- **Assumptions**: Host provides atomic transaction validation, finite-time rules, and isolated save checkpoints; narrative content is authored as acyclic `say`/`choice`/`end` data.
- **Review triggers**: Upgrading `addons/cultivation_mode` past `say/choice/end` (e.g., full `cue` or multi-stage memory playback), retiring legacy `main.gd`/`DemoState`, or consolidating the Nov–Dec view inheritance chain.

## Verify, then present for playtest

Run checks proportionate to the change via [game-verification-layered](../game-verification-layered/SKILL.md). Observe activity → actual time/energy/growth result → another activity, character event → return, insufficient resources, cancellation/retry and reset. For a side quest, check that unfinished stages and even a completed nonterminal stage cannot return to the main panel; verify in-branch rest, explicit terminal return, stage gates, spoiler-free rereading and one-time milestone settlement. Test future terminal return with a clearly marked fixture when the actual ending is not implemented; never describe the fixture as playable completion. Check affected layout; record build, launch, automated checks, actual UI interaction and user approval separately.

For extraction, compare the existing playable loop before and after. For weather/presentation changes, check UI readability, scaling, pause/static mode and independence from game state. Record untested platforms accurately; producing a Web build does not verify Windows or Steam Deck. Evaluate comparative changes using [the evaluation case](references/evaluation-case.md).

Deliver a usable preview/build when authorized and available, with concise acceptance points. After feedback, update the current card and required decision/development records; add approved product changes to the spec. Keep unresolved proposals visible. Continue authorized revisions without asking for already-given permission.

## Keep the next round inexpensive

For package edits, run `scripts/validate_package.py --repo <project-root>` to check examples, local references and pinned tea source. The explicit repository allows existing host-document and sibling-skill links only within that repository; without it, references remain skill-contained. This checks the skill package, not Godot runtime behavior. Read only the detailed references relevant to the selected activity or quest.

Update only the current state, relevant indexes/contracts and decision delta. Prefer short deterministic success reports; include file/node details on failures. Measure comparable slices by context size, repeated reads, runtime changes and revision count. Do not claim a token-saving percentage without comparable measurements.

Finish with the playable outcome, key change, observed verification and next decision. A design deliverable instead states which parts are drafts and which interfaces remain to be implemented.
