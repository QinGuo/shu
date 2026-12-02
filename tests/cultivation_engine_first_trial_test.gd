extends "res://tests/cultivation_engine_skill_roster_test.gd"

const Opening := preload("res://addons/cultivation_mode/first_trial_session.gd")


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(REFLECTION_MANIFEST)
	check(loaded.ok, "the existing journey pack opens")
	if loaded.ok:
		town = loaded.pack
		_test_first_trial()
	print("CULTIVATION_ENGINE_FIRST_TRIAL_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_first_trial() -> void:
	var previous := Roster.new()
	previous.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if not (previous.configure(town).ok and _reach_mountain(previous) and previous.select_action("returning_tide").ok):
		check(false, "perform the first normal sword lesson in v39")
		return
	var clip := previous.pending_presentation()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/first-trial-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var run := Opening.new()
	run.swordbook_training = previous.swordbook_training
	if not (previous.finish_presentation(clip.run_id, clip.operation_id).ok and store.save_session(previous).ok
			and run.configure(town).ok and store.load_session(run).ok):
		check(false, "continue the actual first result from the old version")
		return
	var initial := run.snapshot()
	check(initial == previous.snapshot() and run.first_practice().get("id") == "push" and initial.stats.energy == 78,
		"the existing learned sword and its real cost are present")
	check(not run.trial_from_practice(initial.run_id, initial.revision - 1).ok and run.snapshot() == initial,
		"a stale result button cannot close or charge the current lesson")
	if not run.trial_from_practice(initial.run_id, initial.revision).ok:
		check(false, "the first practice receipt opens the normal defence")
		return
	var rules := run.battle
	check(run.state.slot == initial.slot and run.state.stats == initial.stats and "push" in rules.unit("jiang").skills,
		"starting is free until settlement and brings the learned sword")
	check(not run.trial_from_practice(initial.run_id, initial.revision).ok
		and run.battle == rules and run.state.slot == initial.slot, "the same control cannot start a second battle")
	check(rules.move_unit("jiang", [3, 2]).ok, "close in with real movement")
	check(rules.forecast_round("jiang", "push", [4, 2]).ok
		and not rules.use_skill("jiang", "push", [6, 0]).ok and rules.state.skill_uses.is_empty(),
		"previewing and rejecting a skill do not count as casting it")
	check(rules.use_skill("jiang", "push", [4, 2]).ok and rules.state.skill_uses.jiang.push == 1,
		"only resolving a real attack counts the new sword")
	check(rules.end_round().ok and rules.end_round().ok and rules.state.outcome == "victory",
		"the real moves solve the two-round exercise")
	var operation := run.battle_operation
	var settled := run.finish_sparring(initial.run_id, operation)
	check(settled.ok and settled.delta.slots == 1 and settled.message.contains("回澜剑 1 次")
		and settled.message.contains("药篓耐久 %d/12" % rules.state.objective.hp),
		"the existing trial receipt combines time, actual skill use and final durability")
	var finished := run.snapshot()
	check(run.finish_sparring(initial.run_id, operation).ok and run.snapshot() == finished,
		"a repeated receipt leaves the clock unchanged")
	check(store.save_session(run).ok and store.load_session(previous).ok and previous.snapshot() == finished,
		"the added feedback uses the old receipt format and round-trips exactly")
	check(run.first_practice().is_empty() and run.acknowledge_result().ok and _practice(run, "pine_wind"),
		"later practice and acknowledgement remain independent")
