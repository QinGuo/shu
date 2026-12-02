extends "res://tests/cultivation_engine_journey_home_render.gd"

const MorningScene := preload("res://scenes/demos/cultivation_engine_v41_morning_lesson.tscn")
const DONE := "ResultContinueButton"
const LEARN := "ActionButton_open_morning_lesson"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-morning-lesson"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "check distinct morning choices in native windows")
	test_store_dir = _allocate_store_dir()
	app = MorningScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	var bridge := qa_size.x >= 1000
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		var home: bool = await _take_bridge() if bridge else await _return_tray()
		check(home and await _morning(bridge), "the actual town route continues into a different opening stance")
	else:
		check(false, "reach the actual first scene and dialogue")
	_finish()


func _morning(bridge: bool) -> bool:
	if not await _click_sequence(["ActorButton_mentor_zhixian", "ChoiceButton_write_journey_entry", "DialogContinueButton", DONE]):
		return false
	var written_day := int(_state().day)
	check(_visible_label_contains("第 %d 日起" % (written_day + 1)) and not _has_control(LEARN),
		"the record announces the real next day while the action remains hidden")
	while int(_state().day) == written_day:
		if not await _click_sequence(["ActionButton_rest_practice", DONE]):
			return false
	var morning := _state()
	if not await _click("ActorButton_mentor_zhixian"):
		return false
	var rooted := await _fresh_button("ChoiceButton_choose_root")
	var stride := await _fresh_button("ChoiceButton_choose_stride")
	if rooted == null or stride == null:
		return false
	check(_visible_label_contains("石桥交了差" if bridge else "仍走到街西送还竹匾")
		and "精力−8" in rooted.text and "1时辰" in stride.text, "both course prices and the actual previous route are visible")
	await _check_layout("morning lessons", ["ChoiceButton_choose_root", "ChoiceButton_choose_stride",
		"ChoiceButton_morning_later", "MorningLessonScope"])
	await _capture("00-choice.png", "both options show their real battle effect and cost")
	if not await _click_sequence(["ChoiceButton_morning_later", "DialogContinueButton", DONE, LEARN,
		"ChoiceButton_choose_root" if bridge else "ChoiceButton_choose_stride", "DialogContinueButton"]):
		return false
	var trained := _state()
	check(trained.flags.morning_lesson_done and trained.stats.energy == morning.stats.energy - 8 and trained.slot == morning.slot + 1,
		"allowing a later decision does not add a charge to the actual selected course")
	if not await _click_sequence(["SaveButton", DONE, "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(trained, 90), "the selected stance survives a normal checkpoint reload")
	if not await _click_sequence([DONE, "ActionButton_go_to_mountain", DONE, "ActionButton_begin_sparring"]):
		return false
	var board: Dictionary = _audit().sparring
	var first: Dictionary = board.units[0]
	var rule_log: String = board.log.back()
	check(first.guarded == bridge and ("定桩" if bridge else "活步") in rule_log, "the actual board starts with the taught effect")
	await _capture("01-stance.png", "the battle reports the actual activated stance")
	if not bridge:
		if not await _click("0,1"):
			return false
		if _has_control("BattleConfirm") and not _button_disabled("BattleConfirm"):
			if not await _click("BattleConfirm"):
				return false
		var display := app.call("ui_control", "BattlePlayback") as Control
		return await _wait_for_journey_playback(display) and _audit().sparring.units[0].pos == [0, 1]
	return first.guarded and not first.acted
