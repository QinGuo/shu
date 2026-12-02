extends "res://tests/cultivation_engine_read_intent_test.gd"

const Training := preload("res://addons/cultivation_mode/sword_training_session.gd")


func _run() -> void:
	var loaded := TagLoader.new().load_pack(TagLoader.RIVER_MANIFEST)
	check(loaded.ok, "load the shared chapter")
	if loaded.ok:
		_test_training(loaded.pack)
	print("CULTIVATION_ENGINE_SWORD_TRAINING_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_training(pack: Dictionary) -> void:
	var previous := Intent.new()
	previous.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	var run := Training.new()
	run.swordbook_training = previous.swordbook_training
	if not (previous.configure(pack).ok and run.configure(pack).ok and _reach_mountain(previous)):
		check(false, "reach the actual back mountain")
		return
	var first_day := previous.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/sword-training-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not (_practice_once(previous, "returning_tide") and _practice_once(previous, "returning_tide")
			and store.save_session(previous).ok and store.load_session(run).ok):
		check(false, "carry two actual practices across editions")
		return
	check(run.snapshot() == previous.snapshot() and run.learned_form_count() == 1,
		"the existing save arrives with exact practice counts and receipts")
	var old_member: Dictionary = run._battle_party_definition(SparringSession.START).units[0]
	check("push" in old_member.skills and not old_member.has("familiar_forms"), "two practices know the move without the perk")
	_test_familiar(run, previous, store)
	if not (previous.restore(first_day).ok and run.restore(first_day).ok):
		check(false, "return to the original training opportunity")
		return
	_test_varied(run, previous)


func _practice_once(run: SparringSession, id: String) -> bool:
	if not run.select_action(id).ok:
		return false
	var pending := run.pending_presentation()
	return run.finish_presentation(pending.run_id, pending.operation_id).ok and run.acknowledge_result().ok


func _test_familiar(run: Training, previous: Intent, store: RelayStore) -> void:
	if not (_practice_once(run, "returning_tide") and run.state.counts.returning_tide == 3
			and run.select_action(SparringSession.START).ok):
		check(false, "train the third real practice and enter the normal trial")
		return
	var board := run.battle
	check(board.unit("jiang").familiar_forms == ["push"] and not board.unit("jiang").has("varied_forms")
		and not board.unit("tinglan").has("familiar_forms"), "only the trained form and actor gain the extra step")
	check(board.move_unit("jiang", [3, 2]).ok, "use normal movement first")
	var before := board.snapshot()
	var forecast := board.forecast_round("jiang", "push", [4, 2])
	check(forecast.ok and forecast.action_events.any(func(event): return event.type == "familiar_step")
		and not board.use_skill("jiang", "push", [0, 0]).ok and board.snapshot() == before,
		"simulating and rejecting a cast spend neither the perk nor the turn")
	var cast := board.use_skill("jiang", "push", [4, 2])
	check(cast.ok and cast.events == forecast.action_events and board.unit("jiang").acted,
		"the extra step is earned by a genuine hit with no additional strike")
	check(not [2, 3] in board.reachable("jiang") and not board.move_unit("jiang", [2, 3]).ok
		and board.move_unit("jiang", [3, 3]).ok and not board.move_unit("jiang", [2, 3]).ok,
		"the follow-up permits one adjacent move and no repeat")
	check(board.end_round().ok and board.unit("jiang").get("familiar_used", false)
		and not board.unit("jiang").has("familiar_step") and board.end_round().ok, "the round removes the range restriction but retains the charge")
	var result := run.finish_sparring(run.state.run_id, run.battle_operation)
	check(result.ok and "熟招收剑" in result.message and result.delta.slots == 1,
		"the actual outcome includes the perk and the normal trial cost")
	check(store.save_session(run).ok and store.load_session(previous).ok and previous.snapshot() == run.snapshot(),
		"the previous edition can read the real new receipt and exact state")


func _test_varied(run: Training, previous: Intent) -> void:
	var forms := ["pine_wind", "listening_rain", "returning_tide", "rising_peak", "swift_swallow"]
	for id: String in forms.slice(0, 4):
		if not _practice_once(previous, id):
			check(false, "train four distinct forms with the existing actions")
			return
	if not (previous.rest_to_dawn(previous.state.run_id, previous.state.revision).ok and previous.acknowledge_result().ok
			and run.restore(previous.snapshot()).ok and run.learned_form_count() == 4 and _practice_once(run, forms[4])):
		check(false, "rest and learn the fifth form with the normal energy and clock")
		return
	if not (run.learned_form_count() == 5 and previous.restore(run.snapshot()).ok
			and run.select_action(SparringSession.START).ok and previous.select_action(SparringSession.START).ok):
		check(false, "open equal trained snapshots in both editions")
		return
	var board := run.battle
	var old := previous.battle
	check(board.unit("jiang").varied_forms.size() == 5 and not board.unit("jiang").has("familiar_forms"),
		"five once-practiced swords give only the mixed-form benefit")
	for rules in [board, old]:
		if not (rules.move_unit("jiang", [3, 2]).ok and rules.use_skill("jiang", PINE, [4, 2]).ok and rules.end_round().ok):
			check(false, "use the first learned form in round one of the actual trial")
			return
	var before := board.snapshot()
	var with_guard := board.forecast_round("jiang", "pierce", [4, 2])
	var without_guard := old.forecast_round("jiang", "pierce", [4, 2])
	check(with_guard.ok and with_guard.action_events.any(func(event): return event.get("source") == "varied_forms")
		and board.snapshot() == before and without_guard.ok and with_guard.objective_hp == without_guard.objective_hp,
		"switching to a second learned form shows a real self-guard in preview")
	if not (board.use_skill("jiang", "pierce", [4, 2]).ok and old.use_skill("jiang", "pierce", [4, 2]).ok):
		print("Trial round two ", before.units.map(func(unit): return [unit.id, unit.pos, unit.hp]))
		check(false, "change forms at the same place in both editions")
		return
	check(board.unit("jiang").guarded and not old.unit("jiang").guarded and board.unit("jiang").varied_used,
		"only the mixed-form benefit grants actual guard on the second action")
	check(board.end_round().ok and old.end_round().ok and board.unit("jiang").hp > old.unit("jiang").hp,
		"the same enemy attack costs less real health")
	var result := run.finish_sparring(run.state.run_id, run.battle_operation)
	check(result.ok and "贯通换式" in result.message, "the settled trial names the move that paid off")
