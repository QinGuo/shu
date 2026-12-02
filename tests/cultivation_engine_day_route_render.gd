extends "res://tests/cultivation_engine_day_plan_render.gd"

const RouteScene := preload("res://scenes/demos/cultivation_engine_v37_day_route.tscn")
const NEXT := "DayRouteNextButton"
const DONE := "ResultContinueButton"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-day-route"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the route uses an actual native window")
	test_store_dir = _allocate_store_dir()
	app = RouteScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		check(await _follow_daily_route(qa_size.x < 1000), "the real route and changed arrival agree")
	else:
		check(false, "reach the regular ready corridor")
	_finish()


func _follow_daily_route(late: bool) -> bool:
	if not await _click_sequence([OPEN_PLAN, "DayPlanAdd_go_to_mountain", COVER_PLAN,
		"DayPlanAdd_return_to_corridor", "DayPlanAdd_go_to_town", "DayPlanStart", DONE]):
		return false
	check(_label_contains("DayRouteProgress", "1 / 4") and _label_contains("DayRouteNext", "练护篓")
		and _label_contains("DayRouteArrival", "巳时到 · 仍可验货"),
		"the first actual receipt leaves three steps and the original forecast")
	await _check_layout("follow-up route", ["DayRouteProgress", "DayRouteNext", NEXT, "DayRouteEdit"])
	await _capture("00-follow-up.png", "follow-up actions are visible inside the cultivation scene")
	if late and not await _take_detour():
		return false
	if not await _click_sequence([NEXT, "ChoiceButton_drill_later", "DialogContinueButton", DONE]):
		return false
	check(_state().stats.energy == 100 and _label_contains("DayRouteProgress", "1 / 4"),
		"postponing the lesson preserves the actual remaining route")
	if not await _click_sequence([NEXT, "ChoiceButton_drill_cover", "DialogContinueButton", DONE]):
		return false
	check(_label_contains("DayRouteProgress", "2 / 4") and _label_contains("DayRouteNext", "听雨廊")
		and _state().stats.energy == 92, "the paid lesson progresses the real route")
	if not await _click_sequence([NEXT, DONE, NEXT]):
		return false
	var hint := "申时到 · 已经收簿" if late else "巳时到 · 仍可验货"
	check(_label_contains("DayRouteProgress", "行程走完") and _label_contains("DayRouteArrival", hint)
		and _state().scene == "shanxia_town" and _state().stats.energy == 92,
		"the completion compares the real arrival with the existing journal gate")
	await _check_layout("completed route", ["DayRouteProgress", "DayRouteArrival", DONE])
	await _capture("02-actual-arrival.png", "the actual arrival confirms the projected closing")
	if not await _click(DONE):
		return false
	check(not _has_control("DayRouteProgress") and _has_control("TownRoute_su_ahe"), "ordinary street actions return after the route")
	return true


func _take_detour() -> bool:
	if not await _click_sequence(["ActionButton_return_to_corridor", DONE]):
		return false
	check(_label_contains("DayRouteBlocked", "练护篓暂不可做") and not _has_control(NEXT),
		"the route cannot pretend to train in the wrong scene")
	if not await _click("DayRouteEdit"):
		return false
	check(_has_control("DayPlanAdd_go_to_mountain") and not _has_control(COVER_PLAN),
		"editing begins from the actual place without committing a different plan")
	if not await _click_sequence(["DayPlanClose", "ActionButton_go_to_mountain", DONE]):
		return false
	for _rest in 2:
		if not await _click_sequence(["ActionButton_rest_practice", DONE]):
			return false
	check(_label_contains("DayRouteProgress", "1 / 4")
		and _label_contains("DayRouteArrival", "申时到 · 已经收簿"), "ordinary rest recalculates the old route and deadline")
	await _capture("01-detour.png", "the original plan shows the rescheduled closing after rest")
	return true
