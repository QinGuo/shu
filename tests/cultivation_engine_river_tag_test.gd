extends "res://tests/cultivation_engine_dawn_rest_test.gd"

const TagLoader := preload("res://addons/cultivation_mode/river_tag_pack_loader.gd")
const River := preload("res://addons/cultivation_mode/river_tag_session.gd")


func _run() -> void:
	var latest := TagLoader.new().load_pack(TagLoader.RIVER_MANIFEST)
	var previous := LessonLoader.new().load_pack(LessonLoader.MANIFEST)
	check(latest.ok and previous.ok, "both real chapter packages validate")
	if latest.ok and previous.ok:
		_test_tag_return(previous.pack, latest.pack)
	else:
		print(latest.get("errors", []))
	print("CULTIVATION_ENGINE_RIVER_TAG_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_tag_return(previous_pack: Dictionary, current_pack: Dictionary) -> void:
	var previous := Dawn.new()
	previous.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if not (previous.configure(previous_pack).ok and _reach_mountain(previous)
			and previous.select_action("return_to_corridor").ok and previous.acknowledge_result().ok):
		check(false, "play the real v42 opening")
		return
	_first_crossing(previous, true)
	_leave_town(previous)
	if not (previous.select_action(SparringSession.REPORT_PASS).ok and previous.acknowledge_result().ok
			and _write_entry(previous, Home.OPENINGS[0], Home.EVENTS[0])
			and previous.rest_to_dawn(previous.state.run_id, previous.state.revision).ok and previous.acknowledge_result().ok):
		check(false, "write the actual old journey and advance to dawn")
		return
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/river-tag-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var old := previous.snapshot()
	var run := River.new()
	run.swordbook_training = previous.swordbook_training
	if not (run.configure(current_pack).ok and store.save_session(previous).ok and store.describe(run.pack).available and store.load_session(run).ok):
		check(false, "read the actual old saved journey")
		return
	var expected := old.duplicate(true)
	for flag: String in ["river_tag_found", "river_tag_returned", "river_tag_left_at_inn"]:
		expected.flags[flag] = false
	check(run.snapshot() == expected and run.tag_stage() == "offer", "import preserves the entire old story and dawn receipt")
	_town_ready(run)
	check(_interact(run, "tea_seller", "too-far").get("code") == "too_far", "the new errand starts only beside the real cup stand")
	if not (_move_to_tea(run) and _interact(run, "tea_seller", "tag-offer").ok
			and run.choose("take_river_tag").ok and run.continue_event().ok and run.acknowledge_result().ok):
		check(false, "actually collect the token after walking to the shop")
		return
	var carried := run.snapshot()
	check(run.tag_stage() == "carried" and carried.stats == old.stats and carried.slot == 1,
		"looking and collection consume only the ordinary trip time")
	check(store.save_session(run).ok and store.load_session(run).ok and run.snapshot() == carried,
		"the exact carrying state can be resumed on the street")
	if not (_move_to_zhou(run) and _interact(run, "zhou_xiaoman", "direct-token").ok):
		check(false, "find the actual runner in the northern lane")
		return
	var active := run.event_view()
	check(active.options[0].forecast.duration == 1 and active.options[0].forecast.stats.understanding == 3
		and active.options[0].forecast.stats.energy == -8, "the live choice has the exact time, training gain and cost")
	check(run.choose("return_tag_to_zhou", "return-token").ok and run.choose("return_tag_to_zhou", "return-token").duplicate
		and run.continue_event().ok and run.acknowledge_result().ok and run.tag_stage() == "returned"
		and int(run.state.stats.understanding) == int(carried.stats.understanding) + 3, "the direct branch settles once")
	check(_move_to_tea(run) and _interact(run, "tea_seller", "direct-followup").get("action_id") == "recall_river_tag_zhou",
		"the original pickup point now reflects the result")
	if not run.restore(carried).ok:
		check(false, "resume the original carrying checkpoint for the late route")
		return
	if not _move(run, [1010, 560]).ok:
		check(false, "leave the tea stall by the river road")
		return
	_leave_town(run)
	for _step in 2:
		check(run.select_action("rest_practice").ok and run.acknowledge_result().ok, "spend clocks outside the errand")
	_town_ready(run)
	if not (_move(run, [390, 560]).ok and _move(run, [390, 320]).ok and _interact(run, "zhou_xiaoman", "late-zhou").ok):
		check(false, "reach the runner after the real window")
		return
	var late := run.snapshot()
	check(run.event_view().text.contains("今天") or run.event_view().text.contains("今儿"), "the same character changes response when closed")
	check(not run.choose("return_tag_to_zhou").ok and run.snapshot() == late and not run.event_view().options[0].enabled,
		"after closing, a rejected choice changes no time, cost or flag")
	if not (run.choose("keep_river_tag").ok and run.continue_event().ok and run.acknowledge_result().ok
			and _move(run, [350, 380]).ok and _interact(run, "he_shouchuan", "proxy-token").ok
			and run.choose("leave_tag_at_inn").ok and run.continue_event().ok and run.acknowledge_result().ok):
		check(false, "settle through the actual keeper")
		return
	var done := run.snapshot()
	check(run.tag_stage() == "inn" and run.state.stats == late.stats and run.state.slot == late.slot,
		"leaving the token is valid after closing and costs no time or resources")
	check(store.save_session(run).ok and store.load_session(run).ok and run.snapshot() == done
		and store.load_session(previous).ok and previous.snapshot() == old, "new outcome saves apart from the exact previous journey")
	check(_move_to_tea(run) and _interact(run, "tea_seller", "inn-followup").get("action_id") == "recall_river_tag_inn",
		"the tea seller refers to the actual handoff")


func _move_to_tea(run: River) -> bool:
	return _move(run, [run.state.exploration.positions.shanxia_town[0], 560]).ok \
		and _move(run, [1010, 560]).ok and _move(run, [1010, 350]).ok


func _move_to_zhou(run: River) -> bool:
	return _move(run, [1010, 560]).ok and _move(run, [390, 560]).ok and _move(run, [390, 320]).ok
