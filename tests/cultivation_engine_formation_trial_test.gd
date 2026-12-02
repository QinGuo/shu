extends "res://tests/cultivation_engine_swordbook_test.gd"

const FORMATION_MANIFEST := "res://games/shu_formation_trial/game.json"
const ENTRY := SparringSession.FORMATION_START


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(FORMATION_MANIFEST)
	var predecessor := LoaderScript.new().load_pack(RECEIPTS_MANIFEST)
	check(loaded.ok and predecessor.ok, "both formation and previous campaign packs load")
	if loaded.ok and predecessor.ok:
		var current := SparringSession.new()
		current.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
		var previous := SparringSession.new()
		if current.configure(loaded.pack).ok and previous.configure(predecessor.pack).ok:
			_check_formation(current, previous)
		else:
			check(false, "both sessions configure their actual encounters")
	print("CULTIVATION_ENGINE_FORMATION_TRIAL_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _check_formation(current: SparringSession, previous: SparringSession) -> void:
	if not _reach_mountain(current) or not _reach_mountain(previous):
		check(false, "both sessions reach the mountain through mentor dialogue")
		return
	var locked := current.snapshot()
	_rejected(current, current.select_action(ENTRY), locked, "the formation requires a prior duel win")
	_rejected(current, current.select_action(SparringSession.FORMATION_PASS), locked, "the reward cannot be selected as an activity")
	if not _win_duel(previous):
		check(false, "win the prerequisite in the previous edition")
		return
	var checkpoint := previous.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/formation-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(store.save_session(previous).ok and store.load_session(current).ok, "continue from the latest campaign")
	var imported := checkpoint.duplicate(true)
	imported.flags.formation_cleared = false
	check(current.snapshot() == imported, "continuation adds only the new formation flag")
	check(store.save_session(current).ok and store.load_session(previous).ok and previous.snapshot() == checkpoint,
		"new-edition saves leave the predecessor exact")
	var restored := store.load_session(current)
	for id: String in [previous.pack.id, current.pack.id]:
		var directory := store.base_dir.path_join(id)
		DirAccess.remove_absolute(directory.path_join("checkpoint_0.json"))
		DirAccess.remove_absolute(directory)
	DirAccess.remove_absolute(store.base_dir)
	check(restored.ok and current.snapshot() == imported, "reload the new standalone checkpoint")
	imported = current.snapshot()
	if not current.select_action(ENTRY, "timeout").ok:
		check(false, "start the formation after the duel")
		return
	var battle := current.battle
	check(battle.round_limit() == 4 and battle.state.objective.is_empty() and battle.state.units.size() == 5
		and current.state.slot == imported.slot and not current.can_save(), "opening the five-unit challenge is free and unfinished")
	for index in 4:
		check(battle.end_round().ok, "advance the idle formation round %d" % index)
	check(battle.state.phase == "lost" and battle.state.outcome == "timeout", "surviving alone does not clear the challenge")
	var timed_out := current.finish_sparring(imported.run_id, "timeout")
	check(timed_out.ok and timed_out.delta.slots == 1 and timed_out.delta.stats.is_empty()
		and not current.state.flags.formation_cleared, "a timeout spends one hour and awards no cultivation")
	if not current.acknowledge_result().ok or not current.select_action(ENTRY, "basics").ok:
		check(false, "a timeout leaves the board replayable")
		return
	battle = current.battle
	check(SWEEP not in battle.unit("jiang").skills, "the basic route starts without the unlearned sweep")
	if not _break_gate(battle):
		return
	check(battle.move_unit("tinglan", [5, 4]).ok and battle.use_skill("tinglan", "strike", [5, 3]).ok
		and battle.end_round().ok, "the companion takes the south passage and clears the first dummy")
	check(battle.move_unit("jiang", [4, 2]).ok and battle.use_skill("jiang", "strike", [5, 2]).ok
		and battle.move_unit("tinglan", [5, 3]).ok and battle.use_skill("tinglan", "strike", [5, 2]).ok
		and battle.end_round().ok, "both disciples clear the center")
	check(battle.move_unit("jiang", [4, 1]).ok and battle.use_skill("jiang", "strike", [5, 1]).ok
		and battle.state.phase == "won" and battle.state.round == 3, "the base sword and the south route win in round three")
	var reward := current.finish_sparring(imported.run_id, "basics")
	var won := current.snapshot()
	check(reward.ok and reward.delta.slots == 1 and reward.delta.stats.cultivation == 8
		and won.flags.formation_cleared and won.counts.get(SparringSession.FORMATION_PASS) == 1,
		"the first win settles once with eight cultivation")
	check(current.finish_sparring(imported.run_id, "basics").duplicate and current.snapshot() == won,
		"settlement replay cannot award a second reward")
	var forged := won.duplicate(true)
	forged.flags.formation_cleared = false
	var bad := current.restore(JSON.parse_string(JSON.stringify(forged)))
	check(not bad.ok and bad.reason.contains("后山破阵") and current.snapshot() == won,
		"the formation-specific check rejects an inconsistent victory flag")
	check(current.acknowledge_result().ok, "acknowledge the formation reward")
	_rejected(current, current.select_action(ENTRY), current.snapshot(), "starting another formation after the win")
	restored = current.restore(imported)
	if not restored.ok:
		check(false, "restore the pre-formation checkpoint: " + restored.reason)
		return
	if not _practice(current, "swift_swallow"):
		check(false, "learn the sweep from the regular activity: " + current.last_error)
		return
	var entered := current.select_action(ENTRY, "sweep")
	if not entered.ok:
		check(false, "reenter with the trained move: " + entered.reason)
		return
	_check_sweep_route(current.battle)


func _reach_mountain(session: SparringSession) -> bool:
	if not session.select_action("talk_mentor").ok:
		return false
	for _line in 4:
		if not session.continue_event().ok:
			return false
	if not session.choose("return_to_practice").ok:
		return false
	for _line in 3:
		if not session.continue_event().ok:
			return false
	return session.acknowledge_result().ok and session.select_action("go_to_mountain").ok and session.acknowledge_result().ok


func _win_duel(session: SparringSession) -> bool:
	if not session.select_action(SparringSession.DUEL_START, "duel").ok:
		return false
	var battle := session.battle
	return battle.move_unit("jiang", [4, 1]).ok and battle.use_skill("jiang", "strike", [4, 2]).ok \
		and battle.end_round().ok and battle.move_unit("jiang", [3, 2]).ok and battle.use_skill("jiang", "strike", [4, 2]).ok \
		and session.finish_sparring(session.state.run_id, "duel").ok and session.acknowledge_result().ok


func _break_gate(battle: SparringSession.Rules) -> bool:
	var reachable := battle.reachable("jiang")
	check([3, 2] not in reachable and [4, 2] not in reachable, "the living gate blocks the center approach")
	if not battle.move_unit("jiang", [2, 2]).ok:
		check(false, "reach the cell beside the gate")
		return false
	var before := battle.snapshot()
	var preview := battle.forecast_round("jiang", "strike", [3, 2])
	check(preview.ok and preview.action_events.any(func(event: Dictionary) -> bool:
		return event.type == "barricade_damage" and event.amount == 6 and event.hp_after == 0
	) and battle.snapshot() == before, "forecasting the opening preserves the living gate")
	var strike := battle.use_skill("jiang", "strike", [3, 2])
	check(strike.ok and battle.state.barricades[0].hp == 0, "the applied strike opens the central route")
	return strike.ok


func _check_sweep_route(battle: SparringSession.Rules) -> void:
	if not _break_gate(battle) or not battle.end_round().ok or not battle.move_unit("jiang", [4, 2]).ok:
		check(false, "use the route opened by the gate")
		return
	var preview := battle.preview("jiang", SWEEP, [5, 2])
	check(preview.ok and preview.targets.size() == 3 and preview.total_damage == 12,
		"the real encounter presents three sweep targets at once")
	check(battle.use_skill("jiang", SWEEP, [5, 2]).ok
		and battle.unit("north_dummy").hp == 2 and battle.unit("center_dummy").hp == 6 and battle.unit("south_dummy").hp == 2,
		"the three displayed targets each take four damage")
	check(battle.move_unit("tinglan", [5, 4]).ok and battle.use_skill("tinglan", "strike", [5, 3]).ok
		and battle.end_round().ok, "the companion follows the sweep up from the south")
	check(battle.use_skill("jiang", SWEEP, [5, 2]).ok and battle.move_unit("tinglan", [5, 3]).ok
		and battle.use_skill("tinglan", "strike", [5, 2]).ok and battle.state.phase == "won"
		and battle.state.round == 3, "the learned attack gives a second winning route within the cap")
