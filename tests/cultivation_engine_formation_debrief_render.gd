extends "res://tests/cultivation_engine_formation_trial_render.gd"

const DebriefScene := preload("res://scenes/demos/cultivation_engine_v23_formation_debrief.tscn")
const OFFER := "ActionButton_open_formation_debrief"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-formation-debrief"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the mentor scene uses a real window")
	test_store_dir = _allocate_store_dir()
	app = DebriefScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		check(not _has_control(OFFER), "the initial corridor keeps the new offer out of view")
		check(await _reach_debrief(), "the original training route leads from mentor to duo victory and back")
		if _has_control(OFFER):
			check(await _play_debrief(qa_size.x >= 1000), "the chosen debrief stays in the same scene and saves normally")
	_finish()


func _reach_debrief() -> bool:
	if not await _click_sequence(["ActorButton_mentor_zhixian", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice",
		"DialogContinueButton", "DialogContinueButton", "DialogContinueButton", "ResultContinueButton",
		"ActionButton_go_to_mountain", "ResultContinueButton", "ActionButton_begin_mountain_duel"]):
		return false
	var display := app.call("ui_control", "BattlePlayback") as Control
	if not await _battle_inputs(["4,1", "4,2", "SparringEnd", "3,2", "4,2"], display):
		return false
	if not await _click_sequence(["SparringLeave", "ResultContinueButton", ENTRY]):
		return false
	display = app.call("ui_control", "BattlePlayback") as Control
	if not await _battle_inputs(["2,2", "3,2", "tinglan", "5,4", "5,3", "SparringEnd", "jiang", "4,2",
		"5,2", "tinglan", "5,3", "5,2", "SparringEnd", "jiang", "4,1", "5,1"], display):
		return false
	if not await _click_sequence(["SparringLeave", "ResultContinueButton"]):
		return false
	var home := await _fresh_button("ActionButton_return_to_corridor")
	check(home != null and home.text.contains("回廊可向师父复盘"), "the action panel points to the immediate follow-up")
	return await _click_sequence(["ActionButton_return_to_corridor", "ResultContinueButton"])


func _play_debrief(blade: bool) -> bool:
	var before := _state()
	if not await _click("ActorButton_mentor_zhixian"):
		return false
	var blade_option := await _fresh_button("ChoiceButton_study_blade")
	var team_option := await _fresh_button("ChoiceButton_study_team")
	check(blade_option != null and blade_option.text.contains("剑术+6") and blade_option.text.contains("至午时")
		and team_option != null and team_option.text.contains("理解+3"), "both actual choice rewards and the end time are displayed")
	check(_state().scene == "tingyu_corridor" and _state().slot == before.slot and _state().stats == before.stats
		and _button_disabled("SaveButton"), "talking in the painted corridor is free with no mid-dialogue save")
	check(_visible_label_contains("复盘后下山") and _visible_label_contains("已经收簿"),
		"the same dialogue shows the actual delivery-window cost")
	await _check_layout("debrief choice", ["ChoiceButton_study_blade", "ChoiceButton_study_team",
		"ChoiceButton_debrief_later", "DebriefTravelForecast", "ScenePanel"])
	await _capture("01-choice.png", "one prompt shows both actual rewards and the effect on town travel")
	if not await _click_sequence(["ChoiceButton_debrief_later", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check(_state().slot == before.slot and _state().stats == before.stats and not _state().flags.formation_debrief_done
		and not _button_disabled(OFFER), "leaving the review for later preserves both time and the offer")
	if not await _click_sequence([OFFER, "ChoiceButton_study_blade" if blade else "ChoiceButton_study_team"]):
		return false
	check(_visible_label_contains("脚还得能走" if blade else "中路的那一步"), "the mentor responds to the selected approach")
	if not await _click_sequence(["DialogContinueButton", "DialogContinueButton", "SaveButton"]):
		return false
	var saved := _state()
	var expected := {"sword": 6} if blade else {"understanding": 3}
	check(saved.flags.formation_debrief_done and saved.stats.energy == before.stats.energy
		and saved.last_result.delta.stats == expected and saved.last_result.delta.slots == 1,
		"the ordinary receipt contains the single projected gain and time cost")
	await _capture("02-receipt.png", "one reply and one settlement remain in the corridor")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(saved, 90), "loading returns to the exact completed conversation")
	if not await _click("ResultContinueButton"):
		return false
	check(not _has_control(OFFER), "settlement removes the one-time offer from the list")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != saved.run_id and not _state().flags.formation_debrief_done and not _has_control(OFFER),
		"reset clears the mentor review and its access")
	return true
