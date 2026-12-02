extends "res://tests/cultivation_engine_day_plan_test.gd"

const Follow := preload("res://addons/cultivation_mode/day_route.gd")


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(REFLECTION_MANIFEST)
	check(loaded.ok, "the old content pack loads with route tracking")
	if loaded.ok:
		town = loaded.pack
		_test_follow_route()
	print("CULTIVATION_ENGINE_DAY_ROUTE_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_follow_route() -> void:
	var run := _reflection_session()
	if not _reach_mountain(run):
		check(false, "finish the real mentor gate")
		return
	var follow := Follow.new()
	var planner := Planner.new()
	follow.begin(run, ["drill_basket_cover", "return_to_corridor", "go_to_town"])
	check(run.select_action("open_companion_drills").ok, "use the actual dialogue")
	follow.reconcile(run)
	check(follow.remaining.size() == 3, "the opener is not completion")
	check(run.choose("drill_later").ok and run.continue_event().ok and run.acknowledge_result().ok,
		"leave the ordinary dialogue without training")
	follow.reconcile(run)
	check(follow.remaining.size() == 3 and run.state.slot == 0, "postponing keeps the step active")
	check(run.select_action("return_to_corridor").ok and run.acknowledge_result().ok,
		"manually leave the scene early")
	follow.reconcile(run)
	var blocked := planner.forecast(run, follow.remaining, true)
	check(blocked.blocked == "drill_basket_cover" and blocked.rows.is_empty() and follow.remaining.size() == 3,
		"the real location blocks the missing lesson and preserves the route")
	check(run.select_action("go_to_mountain").ok and run.acknowledge_result().ok, "return to the required scene")
	for _rest in 2:
		check(run.select_action("rest_practice").ok and run.acknowledge_result().ok, "the player can rest outside the route")
	follow.reconcile(run)
	var adjusted := planner.forecast(run, follow.remaining, true)
	check(adjusted.blocked.is_empty() and adjusted.position.slot == 4 and adjusted.energy == 92,
		"the remainder applies the actual clock and energy to the whole route")
	if adjusted.is_empty():
		return
	for row: Dictionary in adjusted.rows:
		var before := follow.remaining.size()
		check(run.select_action(row.menu).ok, "use the real planned menu")
		if not row.choice.is_empty():
			check(run.choose(row.choice).ok, "select the actual training explicitly")
			follow.reconcile(run)
			check(follow.remaining.size() == before, "unfinished dialogue waits for its ordinary result")
			check(run.continue_event().ok, "finish the dialogue")
		follow.reconcile(run)
		follow.reconcile(run)
		check(follow.remaining.size() == before - 1 and run.state.last_result.after == row.receipt.after,
			"each actual receipt advances exactly one step and matches the forecast")
		if before == 1:
			check(follow.total == 3, "completion remains visible on the actual last result")
		check(run.acknowledge_result().ok, "continue from the real result")
		follow.reconcile(run)
	check(follow.total == 0 and run.state.scene == "shanxia_town" and run.state.slot == 4
		and run.state.stats.energy == 92, "acknowledgement ends a completed route")
	var other := _reflection_session()
	check(other.restore(run.snapshot()).ok, "the old save schema accepts the actual world snapshot")
	follow.begin(run, ["rest_practice"])
	follow.reconcile(other)
	check(follow.total == 0, "a loaded session does not inherit a temporary route")
