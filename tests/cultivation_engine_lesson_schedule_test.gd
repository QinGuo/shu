extends "res://tests/cultivation_engine_partner_opening_test.gd"

const SchedulePlanner := preload("res://addons/cultivation_mode/day_plan.gd")
const ScheduleRoute := preload("res://addons/cultivation_mode/day_route.gd")


func _run() -> void:
	var built := PartnerLoader.new().load_pack(PartnerLoader.PARTNER_MANIFEST)
	check(built.ok, "the previous content pack still loads")
	if built.ok:
		_verify_schedule(built.pack)
	print("CULTIVATION_ENGINE_LESSON_SCHEDULE_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _verify_schedule(pack: Dictionary) -> void:
	var run := Partner.new()
	run.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if not (run.configure(pack).ok and _reach_mountain(run) and run.select_action("return_to_corridor").ok
			and run.acknowledge_result().ok and _visit_late(run, false)):
		check(false, "reach the original late journey and write it down")
		return
	var planner := SchedulePlanner.new()
	planner.offer_opening_lessons = true
	planner.offer_sparring = true
	check(not planner.forecast(run, []).options.has(Lesson.ROOTED), "the forecast respects the real earliest day")
	if not (run.rest_to_dawn(run.state.run_id, run.state.revision).ok and run.acknowledge_result().ok):
		check(false, "reach the actual morning")
		return
	var before := run.snapshot()
	var steps: Array[String] = [Lesson.ROOTED, "go_to_mountain", "drill_basket_cover", Partner.PARTNER_LEARN]
	var forecast := planner.forecast(run, steps)
	check(not forecast.is_empty() and forecast.energy == int(before.stats.energy) - 24 and forecast.position.slot == 3
		and forecast.rows.back().label == "听岚练活步" and forecast.rows[0].referral == "去找叶知闲"
		and run.snapshot() == before, "the plan uses the real entry, timeline and its untouched source")
	if forecast.is_empty():
		return
	var bad_order: Array[String] = [Lesson.ROOTED, "go_to_mountain", Partner.PARTNER_LEARN]
	var partial := planner.forecast(run, bad_order, true)
	check(partial.rows.size() == 2 and partial.blocked == Partner.PARTNER_LEARN, "the pair cannot precede the shared drill")
	var route := ScheduleRoute.new()
	route.begin(run, steps)
	if not (run.select_action(Lesson.OPEN_LESSON).ok and run.choose("choose_stride").ok):
		check(false, "choose the other original course")
		return
	route.reconcile(run)
	check(route.remaining == steps and not route.lesson_revised, "the active conversation keeps the route open")
	if not (run.continue_event().ok and run.acknowledge_result().ok):
		check(false, "finish the real morning conversation")
		return
	route.reconcile(run)
	var revised := planner.forecast(run, route.remaining)
	check(route.lesson_revised and revised.rows.size() == 3 and revised.rows.back().label == "听岚练定桩"
		and revised.position == forecast.position and revised.energy == forecast.energy,
		"the alternate lesson advances the route and recomputes the actual paired stance")
	route.reconcile(run)
	check(route.remaining.size() == 3, "duplicate reconciliation advances no further")
	var previous := SchedulePlanner.new()
	check(not previous.forecast(run, route.remaining, true).blocked.is_empty(), "old entries keep their original action lists")
