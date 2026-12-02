extends "res://tests/cultivation_engine_companion_handoff_render.gd"

const MarkScene := preload("res://scenes/demos/cultivation_engine_v48_tray_mark.tscn")
const MARK_JOURNAL := "TrayMarkJournal"
const MARK_EXPLAIN := "ChoiceButton_explain_tray_mark"
const MARK_HOLD := "ChoiceButton_hold_tray_mark"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-tray-mark"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the street and case use the native window")
	test_store_dir = _allocate_store_dir()
	app = MarkScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	var study := qa_size.x >= 1000
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		check(await _finish_tray_and_return(study) and await _read_clues() and await _close_mark_case(study),
			"the missed inspection leads to distinct, checkable outcomes in the next town visit")
	else:
		check(false, "start in the actual mentor scene")
	_finish()


func _finish_tray_and_return(study: bool) -> bool:
	for _hour in 3:
		if not await _click_sequence(["ActionButton_rest_practice", DONE]):
			return false
	if not await _click_sequence(["ActionButton_go_to_town", DONE]) or not await _follow("su_ahe"):
		return false
	if not await _click_sequence(["ChoiceButton_take_empty_tray", "DialogContinueButton", DONE]) or not await _follow("luo_songnian"):
		return false
	var choice := "ChoiceButton_learn_tray_knot" if study else "ChoiceButton_hand_over_tray"
	if not await _click_sequence([choice, "DialogContinueButton"]):
		return false
	if study and not await _click("DialogContinueButton"):
		return false
	if not await _click(DONE) or not await _follow("mountain_exit"):
		return false
	return await _click_sequence([DONE, "ActorButton_mentor_zhixian", "ChoiceButton_write_journey_entry",
		"DialogContinueButton", DONE, "ActionButton_go_to_town", DONE])


func _read_clues() -> bool:
	var first := _state()
	check(_has_control("TownRoute_tea_seller") and _has_control("TownRoute_luo_songnian"),
		"the previous town lead and the new optional lead are independently reachable")
	check("旧匾待认" in str(_town().painted.captions.luo_songnian), "Luo's map label refers to the current object")
	if not await _follow("luo_songnian"):
		return false
	check(_visible_label_contains("旁边有一短横") and _state().flags.tray_mark_open,
		"the actual object states what looks odd")
	if not await _click(DONE) or not await _follow("street_sign"):
		return false
	check(_intent_text(MARK_JOURNAL, "木牌 · 茶棚借印") and not _intent_text(MARK_JOURNAL, "苏阿禾 ·"),
		"the street sign records one clue without revealing the unread one")
	if not await _click(DONE) or not await _follow("su_ahe"):
		return false
	check(_intent_text(MARK_JOURNAL, "苏阿禾 · 补竹处另有一道短横") and _state().slot == first.slot and _state().stats == first.stats,
		"the second conversation records a different clue without charging for reading")
	await _check_layout("recorded clues", [MARK_JOURNAL, "TownRoute_luo_songnian", DONE])
	await _capture("00-clues.png", "the journal shows both actual statements")
	return await _click(DONE) and await _follow("luo_songnian")


func _close_mark_case(study: bool) -> bool:
	var before := _state()
	var explain := app.call("ui_control", MARK_EXPLAIN) as Button
	check(explain != null and explain.disabled == not study,
		"the case applies the existing knot expertise requirement to the paid route")
	if explain == null:
		return false
	check(("理解+2" in explain.text and "1时辰" in explain.text) if study else "理解达到二点" in explain.text,
		"the player sees the exact return or how to qualify")
	await _check_layout("case decision", [MARK_JOURNAL, MARK_EXPLAIN, MARK_HOLD, "ChoiceButton_think_tray_mark"])
	await _capture("01-verdict.png", "evidence and the two choices fit together")
	if not await _click_sequence([MARK_EXPLAIN if study else MARK_HOLD, "DialogContinueButton"]):
		return false
	var result := _state()
	check(result.flags.tray_mark_explained == study and result.last_result.delta.slots == int(study)
		and result.stats.understanding == before.stats.understanding + 2 * int(study),
		"only explaining the actual clues pays time and earns understanding")
	if not await _click_sequence(["SaveButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	if not await _wait_for_snapshot(result, 90) or not await _click(DONE):
		return false
	var target := "su_ahe" if study else "luo_songnian"
	if not await _follow(target):
		return false
	check(_visible_label_contains("借印照旧抄" if study else "真有人来认") and _state().flags.tray_mark_revisited,
		"the old residents respond to the actual location")
	await _capture("02-world-response.png", "the actual resident confirms the selected place")
	return await _click(DONE) and not _has_control("TownRoute_" + target)
