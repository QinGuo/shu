extends "res://tests/cultivation_engine_duel_formation_test.gd"

const WoodRun := preload("res://scripts/formation_skirmish/wooden_formation_session.gd")
const WOOD := SparringSession.FORMATION_START
const SWEEP_FORM := "swift_swallow_sweep"
const SWEEP_PRACTICE := "swift_swallow"
const REVIEW_LINES := "res://trunk/wooden-mentor-review.json"


func _run() -> void:
	var loaded := PartnerLoader.new().load_pack(PartnerLoader.PARTNER_MANIFEST)
	check(loaded.ok, "load the shared chapter without changing the encounter files")
	if loaded.ok:
		_chapter(loaded.pack)
	print("CULTIVATION_ENGINE_WOODEN_FORMATION: %d checks, %d failures" % [checks, failures])
	quit(int(failures > 0))


func _chapter(pack: Dictionary) -> void:
	var earlier := _run_on_terrace(pack)
	var run := WoodRun.new()
	run.enable_formation_cover = true
	run.swordbook_training = earlier.swordbook_training if earlier != null else null
	if earlier == null or not run.configure(pack).ok or not run.restore(earlier.snapshot()).ok:
		check(false, "reach the actual back mountain")
		return
	var before_duel := run.snapshot()
	_rejected(run, run.select_action(WOOD), before_duel, "entering before the original first win")
	_rejected(run, run.open_formation_from_duel(before_duel.run_id, before_duel.revision), before_duel, "shortcut before the first win")
	_rejected(run, run.select_action(SparringSession.FORMATION_PASS), before_duel, "direct reward")
	if not earlier.select_action(DUEL_ACTION, FIRST).ok:
		check(false, "open the actual previous edition's duel")
		return
	_play_out(earlier.duel_formation)
	if earlier.finish_sparring(earlier.state.run_id, FIRST).get("action_id") != SparringSession.DUEL_PASS:
		check(false, "first win in previous edition")
		return
	_try_duel_handoff(run, earlier.snapshot())
	if not earlier.acknowledge_result().ok:
		check(false, "acknowledge the original first-win report")
		return
	var checkpoint := earlier.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/wooden-hex-%d" % OS.get_process_id()
	check(store.save_session(earlier).ok and store.load_session(run).ok and run.snapshot() == checkpoint,
		"the real old first-win file opens the formation")
	check(run.available_actions().any(func(action: Dictionary) -> bool:
		return action.id == WOOD and action.enabled and "8 拍" in action.description),
		"the action advertises the automatic match length")
	if not _try_untrained(run):
		return
	_try_sweep_lesson(run, earlier)
	_try_sweep_retry(run, store)
	if not _train_sword(run, SWEEP_PRACTICE, 1):
		check(false, "learn the real multi-target technique")
		return
	if not _try_sweep(run):
		return
	var won := run.snapshot()
	check(store.save_session(run).ok and store.load_session(earlier).ok and earlier.snapshot() == won,
		"the previous build reads the eight-point win and the actual opening notes")
	if not (run.acknowledge_result().ok and run.select_action("return_to_corridor").ok and run.acknowledge_result().ok):
		check(false, "return to the usual corridor after winning")
		return
	check(run.select_action(Debrief.OPEN_DEBRIEF).ok, "the real win opens the original question")
	var follow_up := run.choose("study_team")
	check(follow_up.get("action_id") == Debrief.TEAM and follow_up.get("delta", {}).get("stats", {}).get("understanding") == 3
		and run.continue_event().ok and run.continue_event().ok and run.acknowledge_result().ok,
		"the issued result reaches the original paid team lesson")
	check(run.restore(checkpoint).ok, "safe pre-event checkpoint can still be restored")
	_try_routes(run)
	_try_mentor_review(run, earlier, store, checkpoint, won)
	_try_opening_targets(run)
	_try_cover_order(run)
	_try_staggered_layout(run)
	_try_rehearsal_plan(run)
	_try_dummy_reach(run)
	_try_mobile_rehearsal(run)
	_try_aimed_charge(run)


func _try_duel_handoff(run: WoodRun, receipt: Dictionary) -> void:
	if not run.restore(receipt).ok:
		check(false, "restore the actual first-win report from an earlier session")
		return
	check(run.formation_offer_from_duel() == {"duration": 1, "growth": 8} and run.snapshot() == receipt,
		"the first-win report reads the challenge cost and reward without mutation")
	_rejected(run, run.open_formation_from_duel(receipt.run_id, receipt.revision - 1), receipt, "stale first-win report")
	if not run.open_formation_from_duel(receipt.run_id, receipt.revision).ok:
		check(false, "open the formal courtyard from the first-win report")
		return
	var first := run.battle_operation
	check(run.state.sequence == receipt.sequence and run.state.slot == receipt.slot and not run.can_save(),
		"setting up defers time and progress to the normal settlement")
	if not run.return_to_duel_result(receipt.run_id, first).ok:
		check(false, "close the untouched formation and return to its report")
		return
	var restored := run.snapshot()
	var expected := receipt.duplicate(true)
	expected.revision = restored.revision
	check(restored == expected and restored.revision > receipt.revision and run.can_save(),
		"return restores the same safe receipt with a new revision")
	if not run.open_formation_from_duel(restored.run_id, restored.revision).ok:
		check(false, "restart from the authorized report")
		return
	var second := run.battle_operation
	check(first != second, "reopening allocates a fresh callback identity")
	_rejected(run, run.return_to_duel_result(receipt.run_id, first), run.snapshot(), "obsolete close from the prior board")
	run.duel_formation.advance()
	_rejected(run, run.return_to_duel_result(receipt.run_id, second), run.snapshot(), "return after first beat")
	_play_out(run.duel_formation)
	var result := run.finish_sparring(receipt.run_id, second)
	check(result.get("action_id") == SparringSession.FORMATION_CLOSE and result.delta.slots == 1
		and run.state.sequence == receipt.sequence + 1 and run.state.stats.sword == receipt.stats.sword
		and not run.opened_formation_from_duel and run.formation_offer_from_duel().is_empty(),
		"playing the encounter settles one ordinary formation result and preserves the sword reward")


func _try_untrained(run: WoodRun) -> bool:
	if not run.select_action(WOOD, "wooden-first").ok:
		check(false, "open the original formation from its normal action")
		return false
	var board := run.duel_formation as WoodRun.WoodenFormation
	var active := run.snapshot()
	check(board != null and run.battle == null and board.gate.hp == 6 and board.deploy_count == 2
		and board.is_south_route(1) and not board.choose_form(SWEEP_FORM),
		"five real fighters, a closed gate and no unlearned sweep")
	check(not board.cover_available and not board.choose_cover(true),
		"the formal board cannot order cover before the companion lesson")
	_rejected(run, run.finish_sparring(active.run_id, "wooden-first"), active, "closing an unfinished battle")
	check(not run.can_save() and not board.deploy(0, Vector2i(3, 2)), "keep occupied gate and live battle outside save")
	board.advance()
	check(not board.set_south_route(1, false), "route selection locks when play starts")
	_play_out(board)
	var close := run.finish_sparring(active.run_id, "wooden-first")
	check(board.outcome == "败" and board.broken_by == "砚秋" and "听岚" in board.south_crossings
		and close.get("action_id") == SparringSession.FORMATION_CLOSE and close.get("delta", {}).get("slots") == 1
		and not run.state.flags.formation_cleared, "the untrained default pays once and leaves the formation open")
	return run.acknowledge_result().ok


func _try_sweep_lesson(run: WoodRun, earlier: DuelRun) -> void:
	var before := run.snapshot()
	run.sweep_remedy_line = str(JSON.parse_string(FileAccess.get_file_as_string("res://trunk/wooden-learning-note.json")).sweep)
	if not run.select_action(WOOD, "lesson-withdrawal").ok:
		check(false, "open the standard board before withdrawing")
		return
	run.duel_formation.advance()
	run.duel_formation.abandon()
	var withdrawal := run.finish_sparring(before.run_id, "lesson-withdrawal")
	check(withdrawal.ok and not run.offers_sweep_review(withdrawal),
		"voluntary withdrawal after play cannot invent a recommendation")
	if not run.restore(before).ok or not run.select_action(WOOD, "lesson-loss").ok:
		check(false, "open the standard board before a real loss")
		return
	var board := run.duel_formation as WoodRun.WoodenFormation
	var opening := board.opening_plan()
	board.opening_forecast()
	_play_out(board)
	var failed := board.settlement()
	var remedy := board.sweep_remedy()
	check(board.outcome == "败" and board._opening_at_start == opening and remedy.targets == 3
		and remedy.remaining == board._remaining(1) and board.settlement() == failed,
		"the lesson uses the unchanged opening, and its successful sweep does not affect the real loss")
	var receipt := run.finish_sparring(before.run_id, "lesson-loss")
	var after := run.snapshot()
	check(run.offers_sweep_review(receipt) and receipt.delta.slots == 1
		and after.stats.cultivation == before.stats.cultivation and after.counts.get(SWEEP_PRACTICE, 0) == 0,
		"the loss still pays exactly once and the hint does not grant the technique")
	check(earlier.restore(after).ok and earlier.snapshot() == after,
		"the earlier chapter reader can load the advice as ordinary receipt text")
	check(run.restore(after).ok and run.offers_sweep_review(run.snapshot().last_result),
		"a restored result offers the same optional page")
	check(run.restore(before).ok and not run.offers_sweep_review(run.snapshot().last_result),
		"loading an earlier checkpoint does not leak a recommendation")
	run.sweep_remedy_line = ""


func _try_sweep_retry(run: WoodRun, store: RefCounted) -> void:
	var before := run.snapshot()
	run.resume_sweep_formation = true
	run.sweep_remedy_line = str(JSON.parse_string(FileAccess.get_file_as_string("res://trunk/wooden-learning-note.json")).sweep)
	if not run.select_action(WOOD, "retry-lesson-loss").ok:
		check(false, "open the real courtyard")
		return
	var board := run.duel_formation as WoodRun.WoodenFormation
	check(board.deploy(0, Vector2i(1, 0)) and board.deploy(1, Vector2i(2, 2))
		and board.choose_opening_target("center_dummy"), "use different starting positions and a real opening target")
	var opening := board.opening_plan()
	_play_out(board)
	var loss := run.finish_sparring(before.run_id, "retry-lesson-loss")
	check(board.outcome == "败" and run.offers_sweep_review(loss)
		and loss[WoodRun.SWEEP_OPENING].cells == [[1, 0], [2, 2]], "only the actual opening is attached to the defeated fight")
	var lost := run.snapshot()
	var bad := lost.duplicate(true)
	var invalid: Dictionary = bad.last_result
	invalid[WoodRun.SWEEP_OPENING].cells[0] = [4294967297, 0]
	bad.journal[bad.journal.size() - 1] = invalid
	bad.receipts["retry-lesson-loss"].result = invalid
	check(not run.restore(bad).ok and run.snapshot() == lost, "invalid saved coordinates cannot become an ordinary deployment")
	check(store.save_session(run).ok and store.load_session(run).ok and run.snapshot() == lost,
		"the real safe checkpoint round-trips with its loss and plan")
	check(run.sweep_retry_plan().is_empty() and run.acknowledge_result().ok, "the loss alone does not provide the sweep")
	if not run.select_action(SWEEP_PRACTICE, "retry-lesson-sweep").ok:
		check(false, "learn the normal sword at its normal cost")
		return
	var pending := run.pending_presentation()
	if not run.finish_presentation(pending.run_id, pending.operation_id).ok:
		check(false, "finish the original sword practice presentation")
		return
	var learned := run.snapshot()
	check(run.sweep_retry_plan() == opening and run.snapshot() == learned
		and learned.last_result.delta.slots == 1 and learned.last_result.delta.stats.energy == -22,
		"the ordinary training receipt recovers the same recorded plan")
	_rejected(run, run.open_formation_from_sweep(learned.run_id, learned.revision - 1), learned, "an obsolete training receipt")
	if not run.open_formation_from_sweep(learned.run_id, learned.revision).ok:
		check(false, "prepare the actual rematch")
		return
	board = run.duel_formation
	check(board.opening_plan() == opening.merged({"form": SWEEP_FORM}, true) and run.state.slot == learned.slot,
		"battle preparation reuses the same plan with the new form and no time charge")
	check(run.return_to_formation_result(learned.run_id, run.battle_operation).ok
		and run.snapshot() == learned.merged({"revision": run.state.revision}, true), "leave before combat to restore the entire training receipt")
	if not run.open_formation_from_sweep(learned.run_id, run.state.revision).ok:
		check(false, "the returned training receipt can reopen the board")
		return
	board = run.duel_formation
	board.advance()
	_rejected(run, run.return_to_formation_result(learned.run_id, run.battle_operation), run.snapshot(), "retreating freely after the first turn")
	_play_out(board)
	var win := run.finish_sparring(learned.run_id, run.battle_operation)
	check(board.outcome == "胜" and board.sweep_targets.size() == 3 and win.action_id == SparringSession.FORMATION_PASS
		and win.delta.slots == 1 and win.delta.stats.cultivation == 8, "the same board wins and pays only the original result")
	check(run.restore(before).ok and run.sweep_retry_plan().is_empty(), "an earlier save contains no replay from the newer run")
	run.resume_sweep_formation = false
	run.sweep_remedy_line = ""


func _try_sweep(run: WoodRun) -> bool:
	var before := run.snapshot()
	if not run.select_action(WOOD, "wooden-sweep").ok:
		check(false, "retry after practice")
		return false
	var board := run.duel_formation as WoodRun.WoodenFormation
	check(board.choose_form(SWEEP_FORM) and board.units[0].cell == Vector2i(1, 2)
		and board.units[1].cell == Vector2i(2, 4), "play the learned opening from the same placements")
	var formation_before := board.settlement()
	var center := board.opening_forecast()
	var routes := board.preview_entry_routes()
	board.set_south_route(0, true)
	var south := board.opening_forecast()
	var both_south := board.preview_entry_routes()
	board.set_south_route(0, false)
	check(center.size() == 2 and south.size() == 2 and center != south
		and board.opening_forecast() == center and board.settlement() == formation_before and board.gate.hp == 6,
		"opening forecasts follow the selected route and leave the gate and fighters untouched")
	check(routes.size() == 2 and routes[0].landmark == "gate" and routes[1].landmark == "south"
		and both_south[0].landmark != "gate" and both_south != routes and board.preview_entry_routes() == routes,
		"entry preview identifies both landmarks and follows changed orders")
	var waves: Array[int] = []
	var observed: Array[Array] = [[], []]
	for _beat in board.beat_limit:
		if not board.outcome.is_empty():
			break
		var actions := board.advance()
		if _beat < board.ROUTE_PREVIEW_BEATS:
			for action: Dictionary in actions:
				if action.index < board.deploy_count:
					observed[action.index].append(action)
		if _beat < center.size():
			check(center[_beat].actions == actions, "the wood formation's planned moves match the actual opening beat")
		var strikes := actions.filter(func(event: Dictionary) -> bool: return event.type == "hit" and event.index == 0)
		if strikes.is_empty() or not strikes[0].has("sweep_cells"):
			continue
		var affected := strikes.map(func(event: Dictionary) -> Vector2i: return event.to)
		waves.append(affected.size())
		check(strikes[0].sweep_cells == affected and strikes[0].form == "斜影剑"
			and strikes.slice(1).all(func(event: Dictionary) -> bool: return event.sweep_followup and not event.has("form")),
			"one sweep carries all and only the actual hit cells")
	check(waves == [3, 3], "both authored sweeps report the three wood figures still present at their instant of impact")
	check(routes[0].steps == observed[0].slice(0, routes[0].steps.size())
		and routes[1].steps == observed[1].slice(0, routes[1].steps.size())
		and board.preview_entry_routes().is_empty(), "the preview's two sequences are actual early actions and expire when play starts")
	var receipt := run.finish_sparring(before.run_id, "wooden-sweep")
	check(board.outcome == "胜" and board.sweep_strikes == 2 and board.sweep_targets.size() == 3 and board.sweep_damage == 20,
		"the actual sweep and repeat turn the identical deployment into a win")
	check(receipt.get("action_id") == SparringSession.FORMATION_PASS and receipt.get("delta", {}).get("slots") == 1
		and receipt.get("delta", {}).get("stats", {}).get("cultivation") == 8 and run.state.flags.formation_cleared
		and receipt.get("message", "").contains("扫中 3 具木人"),
		"only the original result grants the reward and records real targets")
	var settled := run.snapshot()
	check(run.finish_sparring(before.run_id, "wooden-sweep").get("duplicate", false) and run.snapshot() == settled,
		"repeated settlement does not append another result")
	return receipt.get("ok", false)


func _try_routes(run: WoodRun) -> void:
	var ready := run.snapshot()
	if not run.select_action(WOOD, "wooden-other").ok:
		check(false, "open a fresh board from the old checkpoint")
		return
	var board := run.duel_formation as WoodRun.WoodenFormation
	var original := board.opening_plan()
	var middle := board.preview_opening_trace()
	var south := board.preview_opening_trace(true)
	check(board.opening_plan() == original and board.tick == 0 and middle.hit != south.hit,
		"comparing alternative paths keeps the actual formation and exposes different openings")
	check(board.set_south_route(0, true) and board.set_south_route(1, true), "explicitly send both disciples south")
	check(board.preview_opening_trace() == south and board.preview_opening_trace(true) == middle,
		"adopting the alternate path swaps only the active designation, not the comparison")
	_play_out(board)
	check(board.opening_hit == south.hit and board.preview_opening_trace(true).is_empty(),
		"the actual opening matches the chosen path, and an active or settled formation offers no new preview")
	check(board.gate.hp == 6 and board.broken_by.is_empty() and board.south_crossings.size() == 2,
		"the southern order can actually avoid an uncleared gate")
	check(run.finish_sparring(ready.run_id, "wooden-other").ok and run.restore(ready).ok
		and run.select_action(WOOD, "wooden-basic").ok, "settle the other route and reopen from a safe file")
	var basic := run.duel_formation as WoodRun.WoodenFormation
	check(basic.deploy(0, Vector2i(2, 2)), "stand beside the central gate while Tinglan circles")
	_play_out(basic)
	check(basic.outcome == "胜" and basic.sweep_strikes == 0 and basic.broken_by == "砚秋"
		and "听岚" in basic.south_crossings, "good placement and route timing also win with standard sword moves")
	check(run.finish_sparring(ready.run_id, "wooden-basic").get("action_id") == SparringSession.FORMATION_PASS
		and run.acknowledge_result().ok, "basic victory settles normally")
	var cleared := run.snapshot()
	_rejected(run, run.select_action(WOOD), cleared, "repeat after the first credited formation win")


func _try_mentor_review(run: WoodRun, earlier: DuelRun, store: RelayStore, ready: Dictionary, older_win: Dictionary) -> void:
	run.wooden_mentor_lines = JSON.parse_string(FileAccess.get_file_as_string(REVIEW_LINES))
	if not (run.restore(older_win).ok and _open_review(run)):
		check(false, "open the review from the genuine untimed win")
		return
	var observed := run.event_view()
	var original: Dictionary = run.pack.events[Debrief.DEBRIEF].nodes.question.duplicate(true)
	check("砚秋破开松木栅。听岚从南路入阵。" in observed.text and not "第 " in observed.text
		and observed.options[0].forecast.stats.sword == 6 and observed.options[1].forecast.stats.understanding == 3,
		"untimed victories keep their real directions and the original choice forecasts")
	var deferred := run.choose("debrief_later")
	check(deferred.ok and deferred.before == deferred.after and run.continue_event().ok and run.acknowledge_result().ok
		and not run.state.flags.formation_debrief_done and run.select_action(Debrief.OPEN_DEBRIEF).ok
		and run.event_view().text == observed.text, "deferring costs no time and can re-open the same report")
	var study := run.choose("study_blade", "review-sweep")
	check(study.ok and study.delta.slots == 1 and study.delta.stats.sword == 6
		and "斜影剑出手 2 次，扫中 3 具木人" in run.event_view().text and "下回横扫" in run.event_view().text,
		"the original sword lesson discusses what actually hit, even on the older save")
	var studied := run.snapshot()
	check(run.choose("study_blade", "review-sweep").get("duplicate", false) and run.snapshot() == studied
		and run.pack.events[Debrief.DEBRIEF].nodes.question == original,
		"repeating the request never pays twice and resolving dialogue leaves the pack intact")
	if not (run.restore(ready).ok and run.select_action(WOOD, "review-loss").ok):
		check(false, "open a real loss before the alternate victory")
		return
	_play_out(run.duel_formation)
	var loss := run.finish_sparring(run.state.run_id, "review-loss")
	check(loss.get("action_id") == SparringSession.FORMATION_CLOSE and not "第 2 拍，砚秋" in loss.get("message", ""),
		"the expanded report is limited to the official victory")
	if not (run.acknowledge_result().ok and run.select_action(WOOD, "review-reversed").ok):
		check(false, "retry after losing with a different actual deployment")
		return
	var board := run.duel_formation as WoodRun.WoodenFormation
	check(board.set_south_route(0, true) and board.set_south_route(1, false)
		and board.deploy(0, Vector2i(2, 2)) and board.deploy(1, Vector2i(2, 0)), "exchange the actual roles of both disciples")
	_play_out(board)
	var report := run.finish_sparring(run.state.run_id, "review-reversed")
	var route := "第 2 拍，听岚破开松木栅。第 3 拍，砚秋从南路入阵。"
	check(report.get("action_id") == SparringSession.FORMATION_PASS and route in report.get("message", "")
		and board.gate_broken_beat == 2 and board.south_crossing_beats.get("砚秋") == 3,
		"the successful rematch records the reversed routes and the actual event beats")
	var recorded := run.snapshot()
	check(store.save_session(run).ok and store.load_session(earlier).ok and earlier.snapshot() == recorded
		and store.load_session(run).ok and run.snapshot() == recorded,
		"new report is saved exactly and accepted by the earlier edition")
	if not _open_review(run):
		check(false, "carry the restored win back to the mentor")
		return
	check(route in run.event_view().text and not "砚秋破开松木栅" in run.event_view().text,
		"opening question uses the successful match even after an earlier loss")
	var team := run.choose("study_team")
	check(team.ok and team.delta.slots == 1 and team.delta.stats.understanding == 3
		and "是听岚破栅，你走南路" in run.event_view().text,
		"the paid team lesson addresses the roles exactly as they were played")
	check(run.continue_event().ok and run.continue_event().ok and run.acknowledge_result().ok
		and not run.select_action(Debrief.OPEN_DEBRIEF).ok, "the completed original lesson remains one-time")


func _open_review(run: WoodRun) -> bool:
	return run.acknowledge_result().ok and run.select_action("return_to_corridor").ok \
		and run.acknowledge_result().ok and run.select_action(Debrief.OPEN_DEBRIEF).ok


func _try_opening_targets(run: WoodRun) -> void:
	var board := run.make_wooden_rehearsal(run.pack)
	if board == null or not board.choose_form(SWEEP_FORM):
		check(false, "open the real training board with the already available sweep")
		return
	var standard := board._copy_opening() as WoodRun.WoodenFormation
	var start := board.settlement()
	check(not board.choose_opening_target("pine_gate") and not board.choose_opening_target("tinglan")
		and not board.choose_opening_target("unknown") and board.opening_target.is_empty(),
		"orders only accept living enemy dummies or the automatic choice")
	var automatic_hit := standard.preview_opening_hit()
	check(board.choose_opening_target("north_dummy") and board.opening_target_unit().short_name == "北阵木人",
		"the entered order resolves to the exact unit in the current arena")
	var ordered_hit := board.preview_opening_hit()
	var automatic_trace := standard.preview_opening_trace()
	var ordered_trace := board.preview_opening_trace()
	var received: Dictionary = ordered_trace.first_received
	check(automatic_trace.first_received == received and received.beat == 4
		and received.from == Vector2i(5, 2) and received.to == Vector2i(4, 2)
		and received.damage == 5 and board.units[received.index].id == "center_dummy",
		"both approaches forecast the same first incoming strike and its exact two cells")
	check(automatic_trace.actions.size() == 5 and ordered_trace.actions.size() == 6
		and automatic_trace.actions[4].from == Vector2i(4, 2)
		and ordered_trace.actions[4].type == "move" and ordered_trace.actions[4].to == Vector2i(4, 1)
		and ordered_trace.actions[5].from == Vector2i(4, 1) and ordered_trace.actions[5].to == Vector2i(5, 1)
		and ordered_trace.actions[1].target == ordered_trace.gate_index,
		"the north order adds a step between breaking the gate and striking the chosen dummy")
	check(automatic_trace.damage_before == 5 and ordered_trace.damage_before == 14,
		"the damage forecast counts only hits resolved before the first dummy strike")
	var replay := board._copy_opening() as WoodRun.WoodenFormation
	check(automatic_hit.id == "center_dummy" and automatic_hit.beat == 5 and ordered_hit.id == "north_dummy"
		and ordered_hit.beat == 6 and board.settlement() == start and board.opening_hit.is_empty()
		and replay.opening_target == "north_dummy" and replay.preview_opening_hit() == ordered_hit,
		"forecast follows the selected target while leaving the live arrangement intact")
	check(board.advance()[0] == ordered_trace.actions[0] and board.preview_opening_trace().is_empty(),
		"advancing plays the forecast first move and removes the deployment trace")
	check(not board.choose_opening_target("") and board.opening_target == "north_dummy", "opening orders lock during live play")
	_play_out(board)
	_play_out(standard)
	check(board.opening_hit == ordered_hit and standard.opening_hit == automatic_hit and board.gate_broken_beat == 2
		and standard.gate_broken_beat == 2 and board.outcome == "败" and standard.outcome == "胜",
		"only the retargeted opening changes the actual matchup while the same gate approach plays first")
	check(replay.choose_opening_target("") and replay.preview_opening_hit() == automatic_hit,
		"clearing the opening order restores the original automatic forecast")
	var indirection := run.make_wooden_rehearsal(run.pack)
	check(indirection.deploy(0, Vector2i(2, 2)) and indirection.choose_opening_target("north_dummy")
		and indirection.preview_opening_hit().is_empty(), "forecast records that a doomed approach never reaches its target")
	var retreat_trace := indirection.preview_opening_trace()
	check(retreat_trace.hit.is_empty() and retreat_trace.damage_before == indirection.units[0].hp
		and retreat_trace.first_received.beat == 2 and retreat_trace.first_received.to == Vector2i(3, 2),
		"an approach without a strike shows incoming damage through the retreat")
	_play_out(indirection)
	check(indirection.gate_broken_beat == 1 and indirection.opening_hit.is_empty() and indirection.outcome == "败",
		"breaking open the gate does not count as the opening hit on a wooden figure")


func _try_cover_order(run: WoodRun) -> void:
	var board := run.make_wooden_rehearsal(run.pack)
	var baseline := board._copy_opening() as WoodRun.WoodenFormation
	var start := board.settlement()
	check(board.cover_available and not board.cover_order and board.choose_cover(true),
		"free rehearsal can try the companion role and still opens with the standard split")
	var trace := board.preview_opening_trace()
	var covered: Dictionary = trace.covered
	check(not trace.cover_steps.is_empty() and covered.beat == 3 and covered.damage == 2
		and covered.cover.amount == 3 and board.distance(covered.cover.cell, covered.to) == 1
		and board.cover_beat == 0 and board.settlement() == start,
		"the preview follows adjacent positions and forecasts the actual reduction without committing it")
	var hits: Array[Dictionary] = []
	var locked := true
	while board.outcome.is_empty():
		for event: Dictionary in board.advance():
			if event.has("cover"):
				var recorded := event.duplicate()
				recorded["beat"] = board.tick
				hits.append(recorded)
		locked = locked and not board.choose_cover(false)
	check(locked, "the pre-battle role is locked through the match")
	_play_out(baseline)
	check(hits == [covered] and board.cover_amount == 3 and board.opening_hit == trace.hit
		and board.outcome == "和" and baseline.outcome == "败",
		"one adjacent cover event changes the real result with no other deployment changes")
	check(board.south_crossings.has("听岚"), "the companion resumes her original lane after cover")

	var quick := run.make_wooden_rehearsal(run.pack)
	check(quick.choose_cover(true) and quick.deploy(1, Vector2i(0, 4)) and quick.deploy(0, Vector2i(2, 2)),
		"prepare a distant companion for a faster approach")
	var early := quick.preview_opening_trace()
	_play_out(quick)
	check(early.covered.is_empty() and early.hit.beat == 4 and quick.cover_amount == 0,
		"cover can miss the opening when the companion cannot reach it in time")


func _try_staggered_layout(run: WoodRun) -> void:
	var standard := run.make_wooden_rehearsal(run.pack)
	var staggered := run.make_wooden_rehearsal(run.pack, "staggered")
	if standard == null or staggered == null:
		check(false, "load both rehearsal formations")
		return
	var original := standard.units.duplicate(true)
	original[3].cell = Vector2i(6, 0)
	original[4].cell = Vector2i(4, 3)
	check(standard.rehearsal_layout == "standard" and staggered.rehearsal_layout == "staggered" and staggered.units == original,
		"the data-driven variant changes the two flank positions, with the same rules and durability")
	check(standard.choose_form(SWEEP_FORM) and staggered.choose_form(SWEEP_FORM),
		"both formations borrow the same sword forms")
	var alternate := staggered._copy_opening() as WoodRun.WoodenFormation
	var standard_hit: Dictionary = standard.preview_opening_trace().actions.back()
	var staggered_hit: Dictionary = staggered.preview_opening_trace().actions.back()
	check(standard_hit.sweep_cells.size() == 3 and staggered_hit.sweep_cells == [Vector2i(5, 2)]
		and alternate.rehearsal_layout == "staggered" and alternate.units == staggered.units,
		"the preview and replay clone keep the selected enemy positions and actual sweep cells")
	check(alternate.choose_form("pierce"), "prepare the thrust with the same allied deployment")
	_play_out(standard)
	_play_out(staggered)
	_play_out(alternate)
	check(standard.outcome == "胜" and standard.tick == 7 and staggered.outcome == "和" and staggered.tick == 8
		and standard.sweep_targets.size() == 3 and staggered.sweep_targets.size() == 1,
		"the same opening wins the original formation and expires in the staggered formation")
	check(alternate.outcome == "胜" and alternate.tick == 8 and alternate.opening_hit.beat == 4
		and alternate.units[0].hp == 3 and alternate.units[1].hp == 5,
		"the same deployment wins the staggered formation with a two-hex thrust")


func _try_rehearsal_plan(run: WoodRun) -> void:
	var rehearsal := run.make_wooden_rehearsal(run.pack, "staggered")
	var formal := WoodRun.WoodenFormation.new()
	if rehearsal == null or not formal.configure(run._encounters[WOOD].definition).ok:
		check(false, "open the formal and rehearsal boards for the plan")
		return
	check(rehearsal.deploy(0, Vector2i(2, 2)) and rehearsal.set_south_route(1, false)
		and rehearsal.choose_form(SWEEP_FORM) and rehearsal.choose_cover(true)
		and rehearsal.choose_opening_target("north_dummy"), "compose a plan with the borrowed sweep and cover")
	var plan := rehearsal.opening_plan()
	var bad := plan.duplicate(true)
	bad.cells[0] = Vector2i(3, 2)
	var before := formal.opening_plan()
	check(not formal.apply_opening_plan(bad) and not formal.apply_opening_plan({})
		and formal.opening_plan() == before, "a bad saved position changes no opening order or unit")
	check(formal.apply_opening_plan(plan) and formal.opening_plan().cells == plan.cells
		and formal.opening_plan().routes == plan.routes and formal.opening_target == plan.target,
		"the formal board can take the allied formation and target")
	check(formal.chosen == "strike" and not formal.cover_order and formal.rehearsal_layout == "standard"
		and formal.units[3].cell == Vector2i(5, 1) and rehearsal.opening_plan() == plan,
		"unlearned actions resolve to basic options without copying the practice dummies or altering the record")
	var prepared := rehearsal._copy_opening() as WoodRun.WoodenFormation
	check(prepared.apply_opening_plan(plan) and prepared.opening_plan() == plan,
		"the same plan uses the advanced options when they're available")
	formal.advance()
	check(not formal.apply_opening_plan(plan), "no fresh plan can replace a live formation")


func _try_dummy_reach(run: WoodRun) -> void:
	var board := run.make_wooden_rehearsal(run.pack)
	var before := board.settlement()
	var center := board.preview_dummy_reach("center_dummy")
	check(center.reachable.has(Vector2i(4, 2)) and center.blocked[Vector2i(3, 2)].name == "松木栅"
		and center.blocked[Vector2i(6, 0)].cell == Vector2i(5, 1)
		and center.blocked[Vector2i(6, 0)].name == "北阵木人",
		"the center dummy's actual ray distinguishes the near target, the gate and the occupied midpoint")
	var staggered := run.make_wooden_rehearsal(run.pack, "staggered")
	var south := staggered.preview_dummy_reach("south_dummy")
	check(south.origin == Vector2i(4, 3) and south.blocked[Vector2i(2, 3)].cell == Vector2i(3, 3)
		and south.blocked[Vector2i(2, 3)].name == "矮墙" and south.reachable.has(Vector2i(4, 4))
		and not south.reachable.has(Vector2i(3, 4)) and not south.blocked.has(Vector2i(3, 4)),
		"the staggered southern sweep reaches one lane, hits the wall on another, and skips a bent two-hex line")
	check(board.preview_dummy_reach("jiang").is_empty() and board.preview_dummy_reach("pine_gate").is_empty()
		and board.settlement() == before, "inspecting dummies does not change deployment or choose a target")
	board.advance()
	check(board.preview_dummy_reach("center_dummy").is_empty(), "the deployment-only map does not outlive the first beat")


func _try_mobile_rehearsal(run: WoodRun) -> void:
	var approach := run.make_wooden_rehearsal(run.pack, "mobile")
	var standard := run.make_wooden_rehearsal(run.pack)
	if approach == null or standard == null:
		check(false, "open a mobile rehearsal from its distinct enemy profile")
		return
	var pawn: Dictionary = approach.units[4]
	var reach := approach.preview_dummy_reach("south_dummy")
	check(approach.rehearsal_layout == "mobile" and pawn.cell == standard.units[4].cell and pawn.hp == 10
		and reach.advances and reach.reach == 1 and reach.attack == "近身冲击",
		"the moving opponent has a distinct close-range profile on the same starting layout")
	var forecast := approach.opening_forecast()
	var first := approach.advance()
	var second := approach.advance()
	var move := {"type": "move", "index": 4, "from": Vector2i(5, 3), "to": Vector2i(5, 4), "target": 1}
	check(forecast[0].actions == first and forecast[1].actions == second and move in first,
		"the forecast clone makes the real first move toward Tinglan")
	var strike := second.filter(func(event: Dictionary) -> bool: return event.index == 4)
	check(strike.size() == 1 and strike[0].type == "hit"
		and strike[0].from == move.to and strike[0].to == Vector2i(4, 4) and strike[0].damage == 4,
		"the mobile enemy moves first and strikes only on the ensuing beat")
	check(not standard.advance().any(func(event: Dictionary) -> bool: return event.type == "move" and event.index == 4),
		"the original wooden formation still holds its ground")
	var adjusted := run.make_wooden_rehearsal(run.pack, "mobile")
	check(adjusted.deploy(0, Vector2i(0, 4)) and adjusted.deploy(1, Vector2i(2, 1))
		and adjusted.set_south_route(1, false), "set a central interception with the basic blade")
	var feint := adjusted.advance().filter(func(event: Dictionary) -> bool: return event.index == 4)
	_play_out(adjusted)
	check(feint.size() == 1 and feint[0].to == Vector2i(4, 3) and adjusted.outcome == "胜",
		"changing allied positions and routes draws the striker toward the center and can win")


func _try_aimed_charge(run: WoodRun) -> void:
	var before := run.snapshot()
	run.windup_mobile_charge = true
	var board := run.make_wooden_rehearsal(run.pack, "mobile")
	var safe := run.make_wooden_rehearsal(run.pack, "mobile")
	var counter := run.make_wooden_rehearsal(run.pack, "mobile")
	run.windup_mobile_charge = false
	var forecast := board.opening_forecast()
	check(forecast.size() == 4 and board.tick == 0 and not board.units[4].has("charge_cell"),
		"four forecast beats are run on a detached copy")
	board.advance()
	var armed := _charge_event(board.advance())
	check(armed.get("charge") == "prepare" and armed.to == Vector2i(4, 4)
		and board.units[4].charge_cell == armed.to and not armed.has("damage"),
		"the second beat locks the contact cell without dealing damage")
	var landed := board.advance()
	var strike := _charge_event(landed)
	check(landed == forecast[2].actions and strike.get("charge") == "release"
		and strike.to == armed.to and strike.target == 1 and strike.damage == 4 and not board.units[4].has("charge_cell"),
		"the third beat hits the locked cell once, matching its projected release")
	safe.deploy(0, Vector2i(2, 1))
	safe.deploy(1, Vector2i(2, 3))
	safe.choose_cover(true)
	forecast = safe.opening_forecast()
	safe.advance()
	safe.advance()
	armed = _charge_event(safe.advance())
	var dodged := safe.advance()
	var miss := _charge_event(dodged)
	check(dodged == forecast[3].actions and miss.get("charge") == "miss"
		and miss.to == armed.to and safe.unit_at(miss.to) < 0 and not miss.has("damage")
		and armed.target == 1 and safe.units[1].hp == 4 and safe.units[1].cell == Vector2i(2, 3)
		and dodged.any(func(action: Dictionary) -> bool:
			return action.get("cover_step", false) and action.index == 1 and action.from == miss.to),
		"a living Tinglan steps out to cover Jiang before the forecasted charge misses")
	counter.deploy(0, Vector2i(1, 3))
	counter.deploy(1, Vector2i(0, 0))
	counter.choose_form("push")
	forecast = counter.opening_forecast()
	counter.advance()
	counter.advance()
	armed = _charge_event(counter.advance())
	var blocked := counter.advance()
	var canceled := _charge_event(blocked)
	check(blocked == forecast[3].actions and canceled.get("charge") == "cancel" and canceled.to == armed.to
		and blocked.any(func(action: Dictionary) -> bool: return action.get("push", {}).get("steps", 0) > 0),
		"an actual displacement by the returning tide cancels a pending charge")
	check(run.snapshot() == before, "all charged encounters remain detached from the chapter")


func _charge_event(actions: Array[Dictionary]) -> Dictionary:
	for action: Dictionary in actions:
		if action.has("charge"):
			return action
	return {}
