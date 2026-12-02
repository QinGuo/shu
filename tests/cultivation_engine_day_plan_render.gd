extends "res://tests/cultivation_engine_bridge_reflection_render.gd"

const DayPlanScene := preload("res://scenes/demos/cultivation_engine_v36_day_plan.tscn")
const OPEN_PLAN := "DayPlanOpen"
const COVER_PLAN := "DayPlanAdd_drill_basket_cover"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-day-plan"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the daily planner uses a native window")
	test_store_dir = _allocate_store_dir()
	app = DayPlanScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		check(await _plan_and_train(qa_size.x < 1000), "the draft and the real first steps agree")
	else:
		check(false, "reach the ordinary ready corridor")
	_finish()


func _plan_and_train(late: bool) -> bool:
	if late:
		for _rest in 2:
			if not await _click_sequence(["ActionButton_rest_practice", "ResultContinueButton"]):
				return false
	var start := _state()
	if not await _click_sequence([OPEN_PLAN, "DayPlanAdd_go_to_mountain", COVER_PLAN,
		"DayPlanAdd_return_to_corridor", "DayPlanAdd_go_to_town"]):
		return false
	var arrival := "申时到 · 已经收簿" if late else "巳时到 · 仍可验货"
	check(_label_contains("DayPlanArrival", arrival) and _visible_label_contains("精力 92")
		and _state() == start, "the complete route previews both energy and the correct deadline without committing")
	await _check_layout("four-step route", ["DayPlanPanel", "DayPlanArrival", "DayPlanUndo", "DayPlanStart", "DayPlanClose"])
	await _capture("00-plan-to-town.png", "the full route and the real closing window are readable")
	if not await _click("DayPlanUndo"):
		return false
	check(_label_contains("DayPlanArrival", "做完再下山") and _has_control("DayPlanAdd_go_to_town"),
		"undo restores the previous scene and its available menu")
	if not await _click("DayPlanClose"):
		return false
	check(_state() == start and not _has_control("DayPlanPanel"), "closing discards an otherwise free draft")
	if not await _click_sequence([OPEN_PLAN, "DayPlanAdd_go_to_mountain", COVER_PLAN, "DayPlanStart"]):
		return false
	check(_state().scene == "back_mountain" and _state().slot == start.slot and _state().stats == start.stats
		and not _state().flags.companion_cover_learned, "starting the plan performs only the selected first step")
	if not await _click_sequence(["ResultContinueButton", OPEN_PLAN, COVER_PLAN, "DayPlanStart"]):
		return false
	check(_state().phase == "event" and _state().stats == start.stats and _state().slot == start.slot
		and not _state().flags.companion_cover_learned, "a planned lesson opens the normal dialogue before any payment")
	if not await _click_sequence(["ChoiceButton_drill_cover", "DialogContinueButton"]):
		return false
	var practiced := _state()
	check(practiced.flags.companion_cover_learned and practiced.stats.energy == 92
		and practiced.slot == start.slot + 1, "the true lesson costs the same time and energy as planned")
	if not await _click_sequence(["SaveButton", "ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(practiced, 90), "the normal checkpoint stores the action and no draft")
	if not await _click_sequence(["ResultContinueButton", OPEN_PLAN]):
		return false
	check(not _has_control(COVER_PLAN) and _has_control("DayPlanAdd_drill_with_tinglan"), "the already learned course disappears from the next draft")
	if not await _click_sequence(["DayPlanClose", "NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().slot == 0 and not _state().flags.companion_cover_learned, "a new run returns to the actual starting schedule")
	return true
