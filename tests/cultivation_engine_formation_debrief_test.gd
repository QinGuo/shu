extends "res://tests/cultivation_engine_formation_trial_test.gd"

const Debrief := preload("res://addons/cultivation_mode/formation_debrief_session.gd")
const DEBRIEF_MANIFEST := "res://games/shu_formation_debrief/game.json"


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(DEBRIEF_MANIFEST)
	var earlier := LoaderScript.new().load_pack(FORMATION_MANIFEST)
	check(loaded.ok and earlier.ok, "both the new pack and formation predecessor load")
	if loaded.ok and earlier.ok:
		var session := Debrief.new()
		var previous := SparringSession.new()
		if session.configure(loaded.pack).ok and previous.configure(earlier.pack).ok:
			_check_debrief(session, previous)
		else:
			check(false, "the ordinary predecessor and successor configure")
	print("CULTIVATION_ENGINE_FORMATION_DEBRIEF_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _check_debrief(session: Debrief, previous: SparringSession) -> void:
	var fresh := session.snapshot()
	check(not _offers_debrief(session), "the first-day corridor does not offer feedback for an unplayed trial")
	_rejected(session, session.select_action(Debrief.OPEN_DEBRIEF), fresh, "opening before a formation win")
	_rejected(session, session.select_action(Debrief.BLADE), fresh, "claiming the reward from the ordinary menu")
	if not _reach_mountain(previous) or not _win_duel(previous) or not _win_formation(previous):
		check(false, "win the original duel and formation in the predecessor")
		return
	var before := previous.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/debrief-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(store.save_session(previous).ok and store.load_session(session).ok, "import an actual prior win")
	var inherited := before.duplicate(true)
	inherited.flags.formation_debrief_done = false
	check(session.snapshot() == inherited, "the only migrated field is the new review flag")
	check(session.select_action("return_to_corridor").ok and session.acknowledge_result().ok
		and _offers_debrief(session), "returning to the corridor opens the new conversation")
	if not store.save_session(session).ok:
		check(false, "initialize an independent new-edition checkpoint")
		return
	var ready := session.snapshot()
	if not _defer(session):
		return
	check(_offers_debrief(session) and session.select_action("go_to_town").ok and session.acknowledge_result().ok
		and _has_open_delivery(session), "postponing allows the real town arrival before closing")
	if not store.load_session(session).ok:
		check(false, "restore the morning corridor checkpoint")
		return
	for branch: Dictionary in [
		{"option": "study_blade", "action": Debrief.BLADE, "stat": "sword", "gain": 6, "reply": "脚还得能走"},
		{"option": "study_team", "action": Debrief.TEAM, "stat": "understanding", "gain": 3, "reply": "中路的那一步"},
	]:
		if not store.load_session(session).ok or not _check_debrief_choice(session, ready, branch):
			break
	var saved := session.snapshot()
	check(store.save_session(session).ok and store.load_session(session).ok and session.snapshot() == saved,
		"reload the exact new-edition receipt and route")
	check(store.load_session(previous).ok and previous.snapshot() == before, "the previous checkpoint stays exact")
	check(session.start_new().ok and not session.state.flags.formation_debrief_done and not _offers_debrief(session),
		"a fresh run resets the conversation and leaves it locked")
	for id: String in [previous.pack.id, session.pack.id]:
		var directory := store.base_dir.path_join(id)
		for index in 2:
			DirAccess.remove_absolute(directory.path_join("checkpoint_%d.json" % index))
		DirAccess.remove_absolute(directory)
	DirAccess.remove_absolute(store.base_dir)


func _offers_debrief(session: Debrief) -> bool:
	return session.available_actions().any(func(action: Dictionary) -> bool: return action.id == Debrief.OPEN_DEBRIEF and action.enabled)


func _win_formation(session: SparringSession) -> bool:
	if not session.select_action(ENTRY, "formation-win").ok:
		return false
	var board := session.battle
	return _break_gate(board) \
		and board.move_unit("tinglan", [5, 4]).ok and board.use_skill("tinglan", "strike", [5, 3]).ok and board.end_round().ok \
		and board.move_unit("jiang", [4, 2]).ok and board.use_skill("jiang", "strike", [5, 2]).ok \
		and board.move_unit("tinglan", [5, 3]).ok and board.use_skill("tinglan", "strike", [5, 2]).ok and board.end_round().ok \
		and board.move_unit("jiang", [4, 1]).ok and board.use_skill("jiang", "strike", [5, 1]).ok \
		and session.finish_sparring(session.state.run_id, "formation-win").ok and session.acknowledge_result().ok


func _defer(session: Debrief) -> bool:
	var before := session.snapshot()
	if not session.select_action(Debrief.OPEN_DEBRIEF).ok:
		check(false, "open the actual choice without charging")
		return false
	check(session.state.slot == before.slot and session.state.stats == before.stats and not session.can_save(),
		"an unfinished conversation spends neither time nor stats and allows no checkpoint")
	var deferred := session.choose("debrief_later")
	check(deferred.ok and deferred.delta.slots == 0 and deferred.delta.stats.is_empty(),
		"postponing is a genuine free choice")
	return session.continue_event().ok and session.acknowledge_result().ok and session.state.stats == before.stats


func _check_debrief_choice(session: Debrief, ready: Dictionary, branch: Dictionary) -> bool:
	if not session.select_action(Debrief.OPEN_DEBRIEF).ok:
		check(false, "return to the prior offer for " + branch.option)
		return false
	var view := session.event_view()
	var option: Dictionary = view.options.filter(func(entry: Dictionary) -> bool: return entry.id == branch.option).front()
	check(option.enabled and option.forecast.duration == 1 and option.forecast.stats == {branch.stat: branch.gain}
		and option.forecast.time.slot == ready.slot + 1, "the visible forecast uses the actual effect")
	var op := "review-" + str(branch.option)
	var result := session.choose(branch.option, op)
	check(result.ok and result.action_id == branch.action and result.delta.stats == option.forecast.stats
		and result.delta.slots == option.forecast.duration and result.after.slot == option.forecast.time.slot,
		"the discussion settles at the exact previewed time and gain")
	var chosen := session.snapshot()
	check(chosen.flags.formation_debrief_done and chosen.stats.energy == ready.stats.energy
		and str(session.event_view().text).contains(branch.reply), "the selected mentor reply matches its actual reward")
	check(session.choose(branch.option, op).duplicate and session.snapshot() == chosen, "repeating the operation is harmless")
	if not session.continue_event().ok or not session.continue_event().ok:
		check(false, "return from the authored response")
		return false
	var completed := session.snapshot()
	var forged := completed.duplicate(true)
	forged.flags.formation_debrief_done = false
	var rejected := session.restore(JSON.parse_string(JSON.stringify(forged)))
	check(not rejected.ok and rejected.reason.contains("阵后问剑") and session.snapshot() == completed,
		"the saved one-time flag must match the selected receipt")
	check(session.acknowledge_result().ok and not _offers_debrief(session), "the other paid branch cannot be obtained in this run")
	_rejected(session, session.select_action(Debrief.OPEN_DEBRIEF), session.snapshot(), "reopening once the discussion is done")
	check(session.select_action("go_to_town").ok and session.acknowledge_result().ok and not _has_open_delivery(session),
		"reviewing first really misses the first-day delivery")
	return true


func _has_open_delivery(session: Debrief) -> bool:
	var ward := WalksContract.new()
	var interaction := ward.interaction(session.pack, "su_ahe")
	return ward.action_for(session.pack, session.state, interaction) == interaction.event_window.action
