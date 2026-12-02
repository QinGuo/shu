extends "res://tests/cultivation_engine_first_trial_test.gd"

const LessonLoader := preload("res://addons/cultivation_mode/morning_lesson_pack_loader.gd")
const Lesson := preload("res://addons/cultivation_mode/morning_lesson_session.gd")


func _run() -> void:
	var loaded := LessonLoader.new().load_pack(LessonLoader.MANIFEST)
	var previous := LoaderScript.new().load_pack(REFLECTION_MANIFEST)
	check(loaded.ok and previous.ok and loaded.pack.id != previous.pack.id, "both chapter editions validate with distinct save identities")
	if loaded.ok and previous.ok:
		town = previous.pack
		_test_morning_choices(loaded.pack)
	print("CULTIVATION_ENGINE_MORNING_LESSON_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_morning_choices(pack: Dictionary) -> void:
	var previous := Opening.new()
	previous.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if not (previous.configure(town).ok and _reach_mountain(previous)
			and previous.select_action("return_to_corridor").ok and previous.acknowledge_result().ok):
		check(false, "prepare a proper v40 journey")
		return
	_first_crossing(previous, true)
	_leave_town(previous)
	if not (previous.select_action(SparringSession.REPORT_PASS).ok and previous.acknowledge_result().ok
			and _write_entry(previous, Home.OPENINGS[0], Home.EVENTS[0])):
		check(false, "write the actual successful crossing in v40")
		return
	var old := previous.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/morning-lesson-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var run := Lesson.new()
	run.swordbook_training = previous.swordbook_training
	if not (run.configure(pack).ok and store.save_session(previous).ok and store.describe(run.pack).available and store.load_session(run).ok):
		check(false, "discover and import the actual v40 checkpoint")
		return
	var expected := old.duplicate(true)
	expected.flags.morning_lesson_done = false
	check(run.snapshot() == expected and not run.journey_record().crossings[0].facts.is_empty(),
		"migration preserves all original receipts including the real crossing facts")
	check(run.lesson_day() == int(old.day) + 1 and not run.select_action(Lesson.OPEN_LESSON).ok and run.snapshot() == expected,
		"the gate also rejects a direct call on the inscription day")
	while int(run.state.day) < run.lesson_day():
		if not (run.select_action("rest_practice").ok and run.acknowledge_result().ok):
			check(false, "reach the actual next day")
			return
	var morning := run.snapshot()
	for choice: String in ["choose_root", "choose_stride"]:
		if not (run.restore(morning).ok and run.select_action(Lesson.OPEN_LESSON).ok):
			check(false, "open the actual event on the correct date")
			return
		var prompt := run.event_view()
		check(prompt.text.contains("石桥交了差") and prompt.options[0].forecast.stats.energy == -8
			and prompt.options[1].forecast.duration == 1, "the real history and costs lead into both choices")
		check(run.choose("morning_later").ok and run.continue_event().ok and run.acknowledge_result().ok
			and run.state.slot == morning.slot and run.state.stats == morning.stats, "deferring leaves both courses open")
		if not (run.select_action(Lesson.OPEN_LESSON).ok and run.choose(choice, "stance").ok
				and run.choose(choice, "stance").get("duplicate", false)
				and run.continue_event().ok and run.acknowledge_result().ok):
			check(false, "choose the proper lesson and accept its original receipt on retry")
			return
		var trained := run.snapshot()
		check(trained.flags.morning_lesson_done and trained.stats.energy == morning.stats.energy - 8
			and trained.slot == morning.slot + 1 and not run.select_action(Lesson.OPEN_LESSON).ok,
			"only one lesson settles, at its announced cost")
		check(store.save_session(run).ok and store.load_session(run).ok and run.snapshot() == trained
			and store.load_session(previous).ok and previous.snapshot() == old, "new progress saves separately from the exact old slot")
		var forged := trained.duplicate(true)
		forged.flags.morning_lesson_done = false
		check(not run.restore(forged).ok and run.snapshot() == trained, "a checkpoint cannot contradict its stance receipt")
		if not (run.select_action("go_to_mountain").ok and run.acknowledge_result().ok and run.select_action(SparringSession.START).ok):
			check(false, "take the selected opening into a real trial")
			return
		var battle := run.battle
		var root_picked := choice == "choose_root"
		check(battle.unit("jiang").guarded == root_picked and not battle.unit("tinglan").guarded
			and ([0, 1] in battle.reachable("jiang")) == (not root_picked), "only Jiang brings the chosen first-round effect")
		check(int(battle.forecast_round().damage.get("jiang", 0)) == (1 if root_picked else 4),
			"the existing enemy forecast uses the real stance")
		check(battle.end_round().ok and battle.state.round == 2 and not battle.unit("jiang").guarded
			and [0, 1] not in battle.reachable("jiang"), "both effects expire at the first round boundary")
		check(battle.end_round().ok and run.finish_sparring(run.state.run_id, run.battle_operation).ok,
			"both variants settle through the normal trial receipt")
		var formation := SparringSession.Rules.new()
		var duel := SparringSession.Rules.new()
		check(formation.configure(run._battle_party_definition(SparringSession.FORMATION_START)).ok
			and formation.unit("jiang").guarded == root_picked
			and int(formation.unit("jiang").get("opening_steps", 0)) == (0 if root_picked else 1)
			and duel.configure(run._battle_party_definition(SparringSession.DUEL_START)).ok
			and not duel.unit("jiang").guarded and not duel.unit("jiang").has("opening_steps"),
			"formation carries the chosen opening and the separate duel has ordinary rules")
	check(run.start_new().ok and run.opening_stance().is_empty() and run.lesson_day() == 0, "starting over clears route and stance")
