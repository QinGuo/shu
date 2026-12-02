extends "res://tests/cultivation_engine_tray_mark_test.gd"

const PartnerLoader := preload("res://addons/cultivation_mode/partner_opening_pack_loader.gd")
const Partner := preload("res://addons/cultivation_mode/partner_opening_session.gd")


func _run() -> void:
	var previous := MarkLoader.new().load_pack(MarkLoader.TRAY_MARK_MANIFEST)
	var current := PartnerLoader.new().load_pack(PartnerLoader.PARTNER_MANIFEST)
	check(previous.ok and current.ok, "both playable editions load")
	if previous.ok and current.ok:
		_check_pair(previous.pack, current.pack, true)
		_check_pair(previous.pack, current.pack, false)
	else:
		print(current.get("errors", []))
	print("CULTIVATION_ENGINE_PARTNER_OPENING_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _check_pair(previous: Dictionary, current: Dictionary, rooted: bool) -> void:
	var old := Mark.new()
	old.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	var run := Partner.new()
	run.swordbook_training = old.swordbook_training
	if not (old.configure(previous).ok and run.configure(current).ok and _reach_mountain(run)):
		check(false, "reach the actual mountain in the new edition")
		return
	var before := run.snapshot()
	_rejected(run, run.select_action(Partner.PARTNER_OPEN), before, "the opening stays closed without real preparation")
	if not _old_morning(old, rooted):
		check(false, "the old run reaches a genuine morning stance")
		return
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/partner-opening-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var earlier := old.snapshot()
	if not (store.save_session(old).ok and store.describe(run.pack).available and store.load_session(run).ok):
		check(false, "the old run is a real import source")
		return
	var expected := earlier.duplicate(true)
	expected.flags.partner_opening_done = false
	check(run.snapshot() == expected, "every existing receipt survives with one empty new milestone")
	_rejected(run, run.select_action(Partner.PARTNER_OPEN), expected, "morning training alone does not trigger a partner offer")
	var drill := "drill_swap" if rooted else "drill_cover"
	if not (run.select_action("open_companion_drills").ok and run.choose(drill).ok
			and run.continue_event().ok and run.acknowledge_result().ok):
		check(false, "complete either of the original partner drills")
		return
	var ready := run.snapshot()
	if not run.select_action(Partner.PARTNER_OPEN).ok:
		check(false, "the actual prior drill opens the dialogue")
		return
	var offer := run.event_view()
	check(("你在这里站得住" if rooted else "出去那一步你比我快") in offer.text and offer.options[0].forecast.duration == 1
		and offer.options[0].forecast.stats.energy == -8 and not run.can_save(), "the speaker and exact lesson terms reflect the real history")
	check(run.choose("partner_opening_later").ok and run.continue_event().ok and run.acknowledge_result().ok
		and run.state.stats == ready.stats and run.state.slot == ready.slot, "postponing preserves time, energy and availability")
	if not (run.select_action(Partner.PARTNER_OPEN).ok and run.choose("practice_partner_opening", "pair").ok
			and run.choose("practice_partner_opening", "pair").get("duplicate", false)
			and run.continue_event().ok and run.acknowledge_result().ok):
		check(false, "accept and replay the same transaction")
		return
	var trained := run.snapshot()
	check(trained.flags.partner_opening_done and trained.counts[Partner.PARTNER_LEARN] == 1
		and trained.slot == ready.slot + 1 and trained.stats.energy == ready.stats.energy - 8
		and not run.select_action(Partner.PARTNER_OPEN).ok, "the new lesson charges once at its displayed price")
	check(store.save_session(run).ok and store.load_session(run).ok and run.snapshot() == trained
		and store.load_session(old).ok and old.snapshot() == earlier, "saving the pair leaves the v51 checkpoint intact")
	var forged := trained.duplicate(true)
	forged.flags.partner_opening_done = false
	_rejected(run, run.restore(forged), trained, "a save cannot contradict the learned partner lesson")
	_verify_stances(run, rooted)


func _old_morning(run: Mark, rooted: bool) -> bool:
	if not (_reach_mountain(run) and run.select_action("return_to_corridor").ok
			and run.acknowledge_result().ok and _visit_late(run, false)):
		return false
	if int(run.state.day) < run.lesson_day():
		if not (run.rest_to_dawn(run.state.run_id, run.state.revision).ok and run.acknowledge_result().ok):
			return false
	return (run.select_action(Lesson.OPEN_LESSON).ok and run.choose("choose_root" if rooted else "choose_stride").ok
		and run.continue_event().ok and run.acknowledge_result().ok and run.select_action("go_to_mountain").ok
		and run.acknowledge_result().ok)


func _verify_stances(run: Partner, rooted: bool) -> void:
	if not run.select_action(SparringSession.START).ok:
		check(false, "begin the actual two-person trial")
		return
	var board := run.battle
	check(board.unit("jiang").guarded == rooted and board.unit("tinglan").guarded == not rooted
		and ([1, 2] in board.reachable("tinglan")) == rooted and ([0, 1] in board.reachable("jiang")) == not rooted,
		"only the expected person can take the extra step and the other has the first-round guard")
	check(board.remaining_move_range("tinglan") == (4 if rooted else 3)
		and board.remaining_move_range("jiang") == (3 if rooted else 4), "the displayed range uses the same rules as the reachable cells")
	if not rooted:
		check(board.move_unit("jiang", [0, 1]).ok and board.move_unit("tinglan", [3, 2]).ok
			and int(board.forecast_round().damage.get("tinglan", 0)) == 3
			and int(board.forecast_round().guard_absorbed.get("tinglan", 0)) == 3,
			"the forecast records both the hit and the true guard reduction")
	check(board.end_round().ok and board.state.round == 2 and not board.unit("tinglan").guarded
		and not board.unit("jiang").guarded and [1, 2] not in board.reachable("tinglan")
		and (rooted or board.unit("tinglan").hp == 11), "the first hit and the expiration use the ordinary battle engine")
	var formation := SparringSession.Rules.new()
	var duel := SparringSession.Rules.new()
	check(formation.configure(run._battle_party_definition(SparringSession.FORMATION_START)).ok
		and formation.unit("tinglan").guarded == not rooted
		and int(formation.unit("tinglan").get("opening_steps", 0)) == int(rooted),
		"the two-person formation carries the lesson")
	check(duel.configure(run._battle_party_definition(SparringSession.DUEL_START)).ok
		and not duel.unit("jiang").guarded and not duel.unit("jiang").has("opening_steps"),
		"the individual duel keeps its original first round")
