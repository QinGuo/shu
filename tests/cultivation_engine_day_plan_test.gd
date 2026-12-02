extends "res://tests/cultivation_engine_bridge_reflection_test.gd"

const Planner := preload("res://addons/cultivation_mode/day_plan.gd")


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(REFLECTION_MANIFEST)
	check(loaded.ok, "the existing playthrough pack loads")
	if loaded.ok:
		town = loaded.pack
		_test_plan()
		_test_energy_and_date()
	print("CULTIVATION_ENGINE_DAY_PLAN_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_plan() -> void:
	var run := _reflection_session()
	var planner := Planner.new()
	var initial := run.snapshot()
	var first := planner.forecast(run, [])
	check(first.options.has("go_to_town") and not first.options.has("go_to_mountain")
		and planner.forecast(run, ["go_to_mountain"]).is_empty() and run.snapshot() == initial,
		"forecast uses the real mentor gate before opening the mountain")
	if not _reach_mountain(run):
		check(false, "hear the original mentor and open the mountain")
		return
	check(run.select_action("return_to_corridor").ok and run.acknowledge_result().ok, "return to plan from the corridor")
	var before := run.snapshot()
	var steps: Array[String] = ["go_to_mountain", "drill_basket_cover", "return_to_corridor", "go_to_town"]
	var full := planner.forecast(run, steps)
	check(full.get("position") == {"day": 1, "slot": 2, "scene": "shanxia_town"} and full.get("energy") == 92
		and full.options.is_empty() and run.snapshot() == before, "mountain, lesson, return and arrival forecast exact effects")
	check(planner.forecast(run, ["go_to_mountain", "drill_basket_cover", "drill_basket_cover"]).is_empty(),
		"the one-time lesson is unavailable after already planning it")
	check(planner.forecast(run, ["go_to_town", "rest_practice"]).is_empty(), "the town arrival ends the scope of the plan")
	if full.is_empty():
		return
	for row: Dictionary in full.rows:
		check(run.select_action(row.menu).ok, "the planned menu action exists in normal play")
		if not row.choice.is_empty():
			check(run.choose(row.choice).ok and run.continue_event().ok, "the ordinary optional lesson settles")
		var actual: Dictionary = run.state.last_result
		check(actual.action_id == row.receipt.action_id and actual.after == row.receipt.after and actual.delta == row.receipt.delta,
			"the real receipt agrees with this step of the preview")
		check(run.acknowledge_result().ok, "acknowledge each real result before the next choice")
	check(run.state.stats.energy == full.energy and run.state.flags.companion_cover_learned,
		"actual travel preserves the planned energy and unlock")


func _test_energy_and_date() -> void:
	var run := _reflection_session()
	if not _reach_mountain(run):
		check(false, "reach the mountain to test animated practice")
		return
	var planner := Planner.new()
	var preview := planner.forecast(run, ["listening_rain", "rest_practice", "drill_with_tinglan"])
	check(preview.get("energy") == 92 and preview.position.slot == 3
		and preview.rows[0].receipt.delta.stats.sword == 10 and preview.rows[1].receipt.delta.stats.energy == 22,
		"real motion settlement and capped restoration affect subsequent options")
	var long_training: Array[String] = ["listening_rain", "pine_wind", "swift_swallow", "returning_tide"]
	check(planner.forecast(run, long_training).get("energy") == 12, "four cost-bearing activities see the remaining energy")
	var low := planner.forecast(run, long_training.slice(0, 3))
	check(low.options.has("listening_rain") and planner.forecast(run, ["pine_wind", "listening_rain",
		"swift_swallow", "returning_tide", "rising_peak"]).is_empty(), "the draft has an explicit four-step limit")
	for _step in 4:
		check(run.select_action("rest_practice").ok and run.acknowledge_result().ok, "advance the real clock to late afternoon")
	var before := run.snapshot()
	var late := planner.forecast(run, ["rest_practice", "listening_rain", "return_to_corridor", "go_to_town"])
	check(late.get("position") == {"day": 2, "slot": 1, "scene": "shanxia_town"} and run.snapshot() == before,
		"the plan can show an arrival after crossing the actual day boundary")
