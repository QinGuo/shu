extends "res://tests/cultivation_engine_morning_lesson_test.gd"

const Dawn := preload("res://addons/cultivation_mode/dawn_rest_session.gd")
const Follow := preload("res://addons/cultivation_mode/day_route.gd")


func _run() -> void:
	var loaded := LessonLoader.new().load_pack(LessonLoader.MANIFEST)
	check(loaded.ok, "the same v41 chapter loads")
	if loaded.ok:
		_test_dawn_rest(loaded.pack)
	print("CULTIVATION_ENGINE_DAWN_REST_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_dawn_rest(pack: Dictionary) -> void:
	var previous := Lesson.new()
	previous.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if not (previous.configure(pack).ok and _reach_mountain(previous) and _practice(previous, "returning_tide")
			and previous.select_action("return_to_corridor").ok and previous.acknowledge_result().ok):
		check(false, "prepare a real v41 checkpoint after the first sword practice")
		return
	var old := previous.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/dawn-rest-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var run := Dawn.new()
	run.swordbook_training = previous.swordbook_training
	if not (run.configure(pack).ok and store.save_session(previous).ok and store.load_session(run).ok):
		check(false, "load the actual ordinary checkpoint")
		return
	var preview := run.dawn_rest_preview()
	check(run.snapshot() == old and preview.get("after") == {"day": 2, "slot": 0}
		and preview.duration == 5 and preview.energy_before == 78 and preview.energy_after == 100,
		"reviewing the remaining slots and capped recovery is free")
	check(not run.rest_to_dawn(old.run_id, int(old.revision) - 1).ok and run.snapshot() == old,
		"a stale confirmation changes neither world nor clock")
	var follow := Follow.new()
	follow.begin(run, ["rest_practice", "go_to_town"])
	if not run.rest_to_dawn(old.run_id, old.revision).ok:
		check(false, "accept the matching confirmation")
		return
	var receipt := run.last_dawn_receipt()
	check(run.state.sequence == old.sequence + 1 and receipt.delta.slots == 5 and receipt.delta.stats.energy == 22
		and run.state.phase == "result", "one normal receipt stores actual duration and capped energy")
	check(not run.rest_to_dawn(old.run_id, old.revision).ok and run.state.day == 2,
		"a second click cannot skip another day")
	var recap := run.day_recap(int(old.day))
	check(int(recap.growth.sword) == 10 and "回澜剑" in recap.highlights and "歇至明早" not in recap.highlights,
		"the day summary reads actual gains and already completed actions")
	follow.reconcile(run)
	check(follow.remaining == ["rest_practice", "go_to_town"], "ending the day does not consume the explicitly planned rest")
	for _slot in preview.duration:
		check(previous.select_action("rest_practice").ok and previous.acknowledge_result().ok,
			"ordinary one-hour recovery also remains playable")
	check(previous.state.stats == run.state.stats and previous.state.flags == run.state.flags
		and previous.state.day == run.state.day and previous.state.slot == run.state.slot,
		"sleeping until dawn has the same time and resource effects as ordinary rest")
	var settled := run.snapshot()
	check(store.save_session(run).ok and store.load_session(previous).ok and previous.snapshot() == settled
		and store.load_session(run).ok and run.snapshot() == settled,
		"both versions read the exact combined receipt")
	check(not run.dawn_rest_preview().has("after") and run.acknowledge_result().ok
		and run.select_action("rest_practice").ok, "the summary must be opened before another actual rest")
	follow.reconcile(run)
	check(follow.remaining == ["go_to_town"], "the explicit one-slot rest still advances the planned step")
	check(run.acknowledge_result().ok and run.select_action("go_to_town").ok and run.acknowledge_result().ok
		and run.dawn_rest_preview().is_empty(), "the town cannot skip time through the mountain action")
