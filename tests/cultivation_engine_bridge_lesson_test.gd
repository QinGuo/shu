extends "res://tests/cultivation_engine_bridge_breathing_test.gd"

const LessonView := preload("res://addons/cultivation_mode/bridge_lesson_mode_view.gd")
const Planner := preload("res://addons/cultivation_mode/day_plan.gd")


func _run() -> void:
	var loaded := PackLoader.new().load_pack(PackLoader.PARTNER_MANIFEST)
	check(loaded.ok, "the shared chapter loads")
	if loaded.ok:
		_check_rehearsal_projection(loaded.pack)
	print("CULTIVATION_ENGINE_BRIDGE_LESSON_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _check_rehearsal_projection(pack: Dictionary) -> void:
	var run := Breathing.new()
	run.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	var planner := Planner.new()
	var relay := SparringSession.RELAY_START
	if not run.configure(pack).ok:
		check(false, "configure the actual playable chapter")
		return
	check(planner.rehearsal_after_plan(run, LessonView.COVER_ROUTE, relay).is_empty(), "no training rehearsal before a real report")
	if not (_reach_mountain(run) and run.select_action("return_to_corridor").ok and run.acknowledge_result().ok
			and _enter_first_crossing(run, "lesson-first")):
		check(false, "enter the first crossing through the original case")
		return
	check(planner.rehearsal_after_plan(run, LessonView.COVER_ROUTE, relay).is_empty(), "no preview during the formal battle")
	check(run.battle.abandon().ok and run.finish_sparring(run.state.run_id, "lesson-first").ok
		and run.acknowledge_result().ok, "the first retreat settles")
	_leave_town(run)
	if not run.select_action(SparringSession.REPORT_CLOSE).ok:
		check(false, "report actual first retreat")
		return
	var before := run.snapshot()
	var plan := planner.rehearsal_after_plan(run, LessonView.COVER_ROUTE, relay)
	check(not plan.is_empty() and run.snapshot() == before, "the result-screen forecast preserves the complete original checkpoint")
	if plan.is_empty():
		return
	var lesson: Dictionary = plan.rows[1].receipt
	check(lesson.action_id == "drill_basket_cover" and lesson.delta.slots == 1 and lesson.delta.stats.energy == -8
		and not run.state.flags.companion_cover_learned, "the cost comes from the original lesson in a private projection")
	var plain := run.make_bridge_rehearsal(relay)
	var borrowed: SparringSession.Rules = plan.battle
	check(plain.state.objective == borrowed.state.objective and plain.unit("tinglan").pos == borrowed.unit("tinglan").pos
		and "cover" not in plain.unit("tinglan").skills and "cover" in borrowed.unit("tinglan").skills,
		"same board, with only the lesson applied to the projected party")
	check(_play_bridge_round(plain, false) and plain.state.objective.hp == 2
		and _play_bridge_round(borrowed, true) and borrowed.state.objective.hp == 5 and run.snapshot() == before,
		"same moves give 8 to 2 versus 8 to 5 at no actual cost or unlock")
	if not (run.acknowledge_result().ok and run.select_action("go_to_mountain").ok and run.acknowledge_result().ok
			and run.select_action("open_companion_drills").ok and run.choose("drill_cover").ok
			and run.continue_event().ok and run.acknowledge_result().ok
			and run.select_action("return_to_corridor").ok and run.acknowledge_result().ok):
		check(false, "train through the real scene and dialogue")
		return
	check(run.state.flags.companion_cover_learned and run.state.stats.energy == before.stats.energy - 8
		and run.state.counts.drill_basket_cover == 1 and planner.rehearsal_after_plan(run, LessonView.COVER_ROUTE, relay).is_empty(),
		"a real lesson settles once and makes the loan unnecessary")
	if run.relay_status(int(run.state.day)) == "wait_day":
		check(run.rest_to_dawn(run.state.run_id, run.state.revision).ok and run.acknowledge_result().ok,
			"the actual departure still waits for the designated day")
	_town_ready(run)
	_at_post(run, "lesson-relay")
	if not run.select_action(relay, "lesson-second").ok:
		check(false, "start the second crossing at the counter")
		return
	check(_play_bridge_round(run.battle, true) and run.battle.state.objective.hp == borrowed.state.objective.hp,
		"real training reproduces the projected first round in the official relay")
	check(run.battle.abandon().ok and run.finish_sparring(run.state.run_id, "lesson-second").ok
		and run.state.last_result.bridge_teamwork.absorbed == 3, "real cover mitigation is recorded in the existing settlement")


func _play_bridge_round(board: SparringSession.Rules, use_cover: bool) -> bool:
	return (board.move_unit("jiang", [1, 3]).ok and board.move_unit("tinglan", [2, 3]).ok
		and (not use_cover or board.use_skill("tinglan", "cover", [2, 2]).ok) and board.end_round().ok)
