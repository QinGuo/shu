extends "res://tests/cultivation_engine_bridge_reflection_test.gd"

const Knot := preload("res://addons/cultivation_mode/knot_practice_session.gd")


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(REFLECTION_MANIFEST)
	check(loaded.ok, "the late and timely chapters share the original content and checkpoints")
	if loaded.ok:
		town = loaded.pack
		_test_timed_branches()
	print("CULTIVATION_ENGINE_KNOT_PRACTICE_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _knot_session() -> Knot:
	var run := Knot.new()
	run.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	check(run.configure(town).ok, "the same pack opens the new rules")
	return run


func _test_timed_branches() -> void:
	var early := _knot_session()
	_first_crossing(early, true)
	check(not early.knows_knot() and early.state.flags.escort_delivered,
		"the actual timely route still reaches delivery without the late lesson")
	var previous := _reflection_session()
	if not _reach_mountain(previous) or not _get_to_luo_after_close(previous):
		check(false, "reach the actual late choice in the previous edition")
		return
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/knot-practice-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(previous.cancel_event().ok, "close the offer without changing the actual tray")
	var pending := previous.snapshot()
	check(store.save_session(previous).ok, "the previous edition saves the carried tray")
	var run := _knot_session()
	check(store.load_session(run).ok and run.snapshot() == pending and not run.knows_knot(),
		"the new edition loads exactly the same pending source")
	if not (_interact(run, "luo_songnian", "free").ok and run.choose("hand_over_tray").ok
			and run.continue_event().ok and run.acknowledge_result().ok):
		check(false, "complete the real courtesy handoff")
		return
	check(not run.knows_knot(), "a free handoff carries no lesson")
	if not (store.load_session(run).ok and _interact(run, "luo_songnian", "paid").ok
			and run.choose("learn_tray_knot").ok and run.continue_event().ok and run.continue_event().ok
			and run.acknowledge_result().ok):
		check(false, "actually take the paid lesson through the old dialogue")
		return
	check(run.knows_knot() and run.state.flags.tray_knot_hint, "the original receipt grants both the technique and pending insight")
	check(_move(run, [1010, 560]).ok, "walk back toward the original exit")
	_leave_town(run)
	if not (run.select_action("go_to_mountain").ok and run.acknowledge_result().ok and _practice(run, "pine_wind")):
		check(false, "perform an actual sword practice with the old bonus")
		return
	check(run.state.stats.cultivation == 5 and not run.state.flags.tray_knot_hint and run.knows_knot(),
		"sword practice consumes its insight while the technique stays available")
	if not run.select_action(SparringSession.START, "tighten-practice").ok:
		check(false, "open the ordinary mountain trial")
		return
	var battle := run.battle
	var initial := battle.snapshot()
	check("tighten" in battle.unit("jiang").skills and "tighten" not in battle.unit("tinglan").skills
		and not battle.use_skill("jiang", "tighten", [2, 2]).ok and battle.snapshot() == initial,
		"only the learner may use the skill, and a full basket costs nothing")
	check(battle.end_round().ok and battle.state.objective.hp == 6, "the first actual blow leaves damage to repair")
	var before := battle.snapshot()
	var alternate := battle.forecast_round("jiang", "tighten", [2, 2])
	check(alternate.get("objective_hp") == 4 and battle.forecast_round().objective_hp == 0
		and battle.snapshot() == before, "the repair forecast saves four durability without committing")
	var used := battle.use_skill("jiang", "tighten", [2, 2])
	check(used.ok and used.events[0].amount == 4 and battle.state.objective.hp == 10 and battle.unit("jiang").acted,
		"the actual move spends one action and restores four durability")
	check(battle.end_round().ok and battle.state.phase == "won" and battle.state.objective.hp == 4
		and run.finish_sparring(run.state.run_id, "tighten-practice").ok,
		"the existing trial settles a real victory at the forecast durability")
	var saved := run.snapshot()
	check(store.save_session(run).ok and store.load_session(previous).ok and previous.snapshot() == saved,
		"the older edition reads the exact ordinary trial result")
	_test_once_and_cap(battle.definition)


func _get_to_luo_after_close(run: Reflection) -> bool:
	if not (run.select_action("return_to_corridor").ok and run.acknowledge_result().ok):
		return false
	for _step in 3:
		if not (run.select_action("rest_practice").ok and run.acknowledge_result().ok):
			return false
	_town_ready(run)
	_at_apprentice(run)
	return (_interact(run, "su_ahe", "late-tray").action_id == Tray.OPEN_TRAY
		and run.choose("take_empty_tray").ok and run.continue_event().ok and run.acknowledge_result().ok
		and _move_to_luo(run) and _interact(run, "luo_songnian", "opening-tray").ok)


func _test_once_and_cap(source: Dictionary) -> void:
	var data := source.duplicate(true)
	data.objective.hp = 11
	var battle := SparringSession.Rules.new()
	check(battle.configure(data).ok and battle.use_skill("jiang", "tighten", [2, 2]).events[0].amount == 1
		and battle.state.objective.hp == 12, "the rule caps repair at the actual missing point")
	check(battle.end_round().ok and not battle.unit("jiang").acted
		and not battle.use_skill("jiang", "tighten", [2, 2]).ok, "repair remains spent after the round resets actions")
