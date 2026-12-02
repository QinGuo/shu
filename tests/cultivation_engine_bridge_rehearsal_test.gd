extends "res://tests/cultivation_engine_bridge_reflection_test.gd"


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(REFLECTION_MANIFEST)
	check(loaded.ok, "the existing reflection pack loads unchanged")
	if loaded.ok:
		town = loaded.pack
		_test_rehearsal()
		_test_upcoming_rehearsal()
		_test_two_crossings()
	print("CULTIVATION_ENGINE_BRIDGE_REHEARSAL_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_rehearsal() -> void:
	var session := _reflection_session()
	check(session.make_bridge_rehearsal() == null, "a new run has no crossing to rehearse")
	if not _train(session, ["drill_cover"]) or not _enter_first_crossing(session, "rehearsal-source"):
		check(false, "play a trained party through the first real crossing")
		return
	var original := session.battle
	var full_board := original.snapshot()
	check(session.make_bridge_rehearsal() == null, "the actual crossing blocks opening a practice board")
	check(original.move_unit("jiang", [3, 2]).ok and original.end_round().ok and original.end_round().ok
		and session.finish_sparring(session.state.run_id, "rehearsal-source").ok and session.acknowledge_result().ok,
		"block the bridge and complete the original receipt")
	_leave_town(session)
	check(session.make_bridge_rehearsal() == null, "the practice waits for the report at the corridor")
	check(session.select_action(SparringSession.REPORT_PASS).ok, "the regular bridge report results")
	var before := session.snapshot()
	var beside := session.make_bridge_rehearsal()
	if beside == null:
		check(false, "opening after the report builds an independent rehearsal")
		return
	check(beside.state.objective == full_board.objective and beside.state.units == full_board.units
		and beside.round_limit() == 1 and session.battle == null and session.snapshot() == before,
		"the same layout and actually learned skills are copied without starting a formal battle")
	check(beside.move_unit("jiang", [1, 3]).ok and beside.move_unit("tinglan", [2, 3]).ok
		and beside.use_skill("tinglan", "cover", [2, 2]).ok and beside.end_round().ok
		and beside.state.objective.hp == 9 and beside.state.phase == "won", "practice beside the basket for one round")
	var blocking := session.make_bridge_rehearsal()
	check(blocking.state.objective.hp == 12 and blocking.state.units == full_board.units
		and blocking.move_unit("jiang", [3, 2]).ok and blocking.end_round().ok and blocking.state.objective.hp == 12,
		"a fresh rehearsal restores every piece and demonstrates an alternative defense")
	check(session.snapshot() == before, "both trials leave time, energy and combat receipts unchanged")
	check(session.acknowledge_result().ok and session.select_action(Home.OPENINGS[0]).ok
		and session.make_bridge_rehearsal() == null, "opening a dialogue suspends access to rehearsal")
	check(session.choose("journey_later").ok and session.continue_event().ok and session.acknowledge_result().ok,
		"closing the dialogue returns to the original actions")
	check(_train_after_report(session) and "swap" in session.make_bridge_rehearsal().unit("tinglan").skills,
		"ordinary practice adds the lesson to future boards only after the real settlement")
	check(session.start_new().ok and session.make_bridge_rehearsal() == null, "starting a new run closes access")


func _train_after_report(session: Reflection) -> bool:
	return (session.select_action("go_to_mountain").ok and session.acknowledge_result().ok
		and session.select_action("open_companion_drills").ok and session.choose("drill_swap").ok
		and session.continue_event().ok and session.acknowledge_result().ok
		and session.select_action("return_to_corridor").ok and session.acknowledge_result().ok)


func _test_upcoming_rehearsal() -> void:
	var session := _reflection_session()
	_first_crossing(session)
	_leave_town(session)
	check(session.make_bridge_rehearsal(SparringSession.RELAY_START) == null, "the upcoming board waits for a real report")
	if not session.select_action(SparringSession.REPORT_CLOSE).ok:
		check(false, "report a real retreat")
		return
	var before := session.snapshot()
	check(session.relay_status(int(before.day)) == "wait_day"
		and session.bridge_rehearsal_options() == [SparringSession.ESCORT_START, SparringSession.RELAY_START],
		"both actual layouts are available on the planning day")
	var original := session.make_bridge_rehearsal(SparringSession.ESCORT_START)
	var relay := session.make_bridge_rehearsal(SparringSession.RELAY_START)
	if original == null or relay == null:
		check(false, "both original configurations are valid")
		return
	check(original.state.objective.hp == 12 and relay.state.objective.hp == 8
		and original.unit("tinglan").pos == [3, 4] and relay.unit("tinglan").pos == [3, 3],
		"the rehearsal uses both actual starting positions and capacities")
	check(relay.move_unit("tinglan", [4, 3]).ok and relay.use_skill("tinglan", "interrupt", [4, 2]).ok
		and relay.end_round().ok and relay.state.objective.hp == 8 and relay.round_limit() == 1
		and session.snapshot() == before and session.battle == null, "the second arrangement is playable without committing formal progress")


func _verify_memory(session: Reflection, route: int, facts: Array) -> bool:
	var board := session.make_bridge_rehearsal()
	check(route == 1 and board != null and board.state.objective.hp == 8
		and "补运" in board.definition.presentation.title and board.round_limit() == 1,
		"once reported, the actual relay becomes the starting practice board")
	return super._verify_memory(session, route, facts)
