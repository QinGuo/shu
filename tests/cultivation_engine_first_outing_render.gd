extends "res://tests/cultivation_engine_sword_training_render.gd"

const OutingScene := preload("res://scenes/demos/cultivation_engine_v46_first_outing.tscn")
const STEP := "DayRouteNextButton"
const DIRECT := "FirstOutingDirect"
const PRACTICE_ROUTE := "FirstOutingAfterPractice"
const TRIAL_ROUTE := "FirstOutingAfterTrial"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-first-outing"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the first outing runs in the native view")
	test_store_dir = _allocate_store_dir()
	app = OutingScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	var late := qa_size.x < 1000
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _first_outing_mentor(late) \
			and await _click_sequence(["ActionButton_go_to_mountain", DONE]):
		check(await _compare_outings(late) and await _travel_planned_outing(late), "the actual opening reaches the corresponding town option")
	else:
		check(false, "reach the mountain through the real mentor conversation")
	_finish()


func _first_outing_mentor(late: bool) -> bool:
	if not late:
		return await _hear_mentor()
	return await _click_sequence(["ActorButton_mentor_zhixian", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_take_lesson", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", DONE])


func _compare_outings(late: bool) -> bool:
	var origin := _state()
	await _check_layout("first outing entry", ["FirstOutingPlan", "DayPlanOpen", "ActionScroll"])
	if not await _click("FirstOutingPlan"):
		return false
	check(_outing_button_contains(DIRECT, "巳时到" if late else "辰时到"), "direct departure shows its actual arrival")
	if not await _click_sequence([DIRECT, "DayPlanUndo", "DayPlanUndo", "DayPlanAdd_returning_tide"]):
		return false
	check(_outing_button_contains(PRACTICE_ROUTE, "午时到 · 仍可验货" if late else "巳时到 · 仍可验货")
		and _outing_button_contains(TRIAL_ROUTE, "申时到 · 已经收簿" if late else "午时到 · 仍可验货")
		and _state() == origin, "the same chosen sword shows two distinct arrivals without settlement")
	await _check_layout("first outing choices", [PRACTICE_ROUTE, TRIAL_ROUTE, "DayPlanClose", "DayPlanStart"])
	await _capture("00-compare.png", "practice and trial have clear arrival costs before choosing")
	if not await _click(TRIAL_ROUTE):
		return false
	check(_intent_text("DayPlanArrival", "申时到" if late else "午时到") and _state() == origin,
		"prefilling the route still leaves the live game unchanged")
	return await _click("DayPlanStart") and await _wait_for_phase("result", 360) and await _click(DONE)


func _travel_planned_outing(late: bool) -> bool:
	check(_intent_text("DayRouteProgress", "1 / 4") and _intent_text("DayRouteNext", "后山试剑"),
		"only the actual practice has advanced the route")
	if not await _click(STEP):
		return false
	var playback := app.call("ui_control", "BattlePlayback") as Control
	if not late:
		if not await _click("3,2") or not await _wait_for_journey_playback(playback):
			return false
		if not await _click_sequence(["push", "4,2"]) or not await _wait_for_journey_playback(playback):
			return false
		for _turn in 2:
			if not await _click("SparringEnd") or not await _wait_for_journey_playback(playback):
				return false
	if not await _click("SparringLeave"):
		return false
	var battle_result := _state()
	check(battle_result.last_result.action_id == ("sparring_close" if late else "sparring_pass")
		and _intent_text("DayRouteProgress", "2 / 4"), "the real fight or withdrawal advances the planned encounter once")
	await _capture("01-settled.png", "the normal battle receipt shows the correct resumed route")
	if not await _click_sequence([DONE, STEP, DONE, STEP]):
		return false
	var arrival := _state()
	check(_intent_text("DayRouteArrival", "申时到 · 已经收簿" if late else "午时到 · 仍可验货")
		and arrival.slot == (4 if late else 3) and arrival.flags.town_visited, "the actual town arrival confirms its timing")
	await _check_layout("arrival", ["DayRouteArrival", "DayRouteProgress", DONE])
	await _capture("02-arrival.png", "the result confirms which town option survived the itinerary")
	if not await _click(DONE) or not await _follow("su_ahe"):
		return false
	var task := "ChoiceButton_take_empty_tray" if late else "ChoiceButton_review_baskets"
	if not await _click_sequence([task, "DialogContinueButton"]):
		return false
	return _state().phase == "result" and _state().flags.herb_delivery_done == not late


func _outing_button_contains(id: String, fragment: String) -> bool:
	var button := app.call("ui_control", id) as Button
	return button != null and fragment in button.text
