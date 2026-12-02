extends "res://tests/cultivation_engine_partner_opening_render.gd"

const ScheduleScene := preload("res://scenes/demos/cultivation_engine_v54_lesson_schedule.tscn")
const SCHEDULE := "DayPlanOpen"
const NEXT_STEP := "DayRouteNextButton"
const PLAN_ROOT := "DayPlanAdd_learn_morning_root"
const PLAN_STRIDE := "DayPlanAdd_learn_morning_stride"
const PLAN_PAIR := "DayPlanAdd_learn_partner_opening"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-lesson-schedule"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the expanded itinerary runs in a native window")
	test_store_dir = _allocate_store_dir()
	app = ScheduleScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		var change_lesson := qa_size.x < 1000
		check(await _reach_lesson_day() and await _plan_lessons() and await _play_lessons(change_lesson),
			"the itinerary reaches the actual partnered opening")
	else:
		check(false, "hear the original mentor in the start scene")
	_finish()


func _reach_lesson_day() -> bool:
	if not await _return_tray():
		return false
	if not await _click_sequence(["ActorButton_mentor_zhixian", "ChoiceButton_write_journey_entry", "DialogContinueButton", DONE, SCHEDULE]):
		return false
	check(not _has_control(PLAN_ROOT) and not _has_control(PLAN_STRIDE), "a closed lesson date is absent from the plan")
	return await _click_sequence(["DayPlanClose", DAWN, "ConfirmAcceptButton", DONE])


func _plan_lessons() -> bool:
	var before := _state()
	if not await _click(SCHEDULE):
		return false
	check(_has_control(PLAN_STRIDE) and _has_control(PLAN_ROOT) and not _has_control("DayPlanArrival"),
		"both morning alternatives fit without an expired delivery deadline")
	if not await _click_sequence([PLAN_STRIDE, "DayPlanUndo", PLAN_ROOT]):
		return false
	check(_visible_label_contains("首轮开场即有守势") and _plan_button_reads("DayPlanStart", "去找叶知闲"),
		"the chosen morning course preserves its actual effect and speaker")
	if not await _click("DayPlanAdd_go_to_mountain"):
		return false
	check(not _has_control(PLAN_PAIR) and _has_control("DayPlanAdd_begin_sparring"),
		"the new course respects the old drill prerequisite and the earlier trial remains available")
	if not await _click("DayPlanAdd_drill_basket_cover"):
		return false
	check(_plan_button_reads(PLAN_PAIR, "听岚练活步"), "the isolated forecast enables the complementary course after the simulated drill")
	if not await _click(PLAN_PAIR):
		return false
	check(_visible_label_contains("首轮移步距离加一格") and _visible_label_contains("精力 %d" % (int(before.stats.energy) - 24))
		and _state() == before, "the full itinerary shows the later opening effect and exact energy without charging")
	await _check_layout("four actual lesson steps", ["DayPlanPanel", "DayPlanStart", "DayPlanUndo", "DayPlanClose"])
	await _capture("00-planned.png", "both course effects and the full route fit in the small layout")
	return await _click("DayPlanStart")


func _play_lessons(change_lesson: bool) -> bool:
	var morning := _state()
	check(morning.phase == "event" and _has_control("ChoiceButton_choose_root"), "starting only opens the original conversation")
	var other_lesson := app.call("ui_control", "ChoiceButton_choose_stride") as Button
	check(root.gui_get_focus_owner() == app.call("ui_control", "ChoiceButton_choose_root")
		and other_lesson != null and other_lesson.focus_mode == Control.FOCUS_ALL,
		"the planned option receives keyboard focus and the alternate course can be reached")
	if not change_lesson:
		if not await _click_sequence(["ChoiceButton_morning_later", "DialogContinueButton", DONE]):
			return false
		check(_intent_text("DayRouteProgress", "0 / 4") and _state().stats == morning.stats and _state().slot == morning.slot,
			"not taking the course preserves the itinerary and the clock")
		if not await _click(NEXT_STEP):
			return false
	var choice := "ChoiceButton_choose_stride" if change_lesson else "ChoiceButton_choose_root"
	if not await _click_sequence([choice, "DialogContinueButton"]):
		return false
	check(_intent_text("DayRouteProgress", "1 / 4") and _has_control("DayRouteLessonRevised") == change_lesson,
		"either real morning receipt advances exactly one planned step")
	if not await _click_sequence([DONE, NEXT_STEP, DONE, NEXT_STEP, "ChoiceButton_drill_cover", "DialogContinueButton", DONE]):
		return false
	var partner := "定桩" if change_lesson else "活步"
	check(_intent_text("DayRouteProgress", "3 / 4") and _intent_text("DayRouteNext", "听岚练" + partner),
		"the remaining course updates to the actually learned morning stance")
	await _capture("01-later-lesson.png", "the guide points to Tinglan's actual next course")
	if not await _click_sequence([NEXT_STEP, "ChoiceButton_practice_partner_opening", "DialogContinueButton"]):
		return false
	var trained := _state()
	check(_intent_text("DayRouteProgress", "行程走完") and _intent_text("PartnerOpeningResult", partner)
		and trained.slot == morning.slot + 3 and trained.stats.energy == morning.stats.energy - 24,
		"three paid actions settle through the original dialogue at the predicted price")
	if not await _click_sequence(["SaveButton", DONE, "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(trained, 90) and not _has_control("DayRouteProgress"),
		"the save restores the actual lessons and the route closes when the play session changes")
	if not await _click_sequence([DONE, "ActionButton_begin_sparring"]):
		return false
	check(_plan_button_reads("tinglan", partner) and _plan_button_reads("jiang", "活步" if change_lesson else "定桩"),
		"both forecasted practical effects appear in the actual fight")
	await _capture("02-board.png", "the game applies the same stances chosen in the real conversations")
	return await _click_sequence(["SparringLeave", DONE, "NewRunButton", "ConfirmAcceptButton"])


func _plan_button_reads(id: String, fragment: String) -> bool:
	var button := app.call("ui_control", id) as Button
	return button != null and fragment in button.text
