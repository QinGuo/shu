extends "res://tests/cultivation_engine_town_residents_render.gd"

const JournalScene := preload("res://scenes/demos/cultivation_engine_v08_town_journal.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-town-journal"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "journal verification uses a native display")
	if DisplayServer.get_name() == "headless":
		_finish()
		return
	test_store_dir = _allocate_store_dir()
	app = JournalScene.instantiate() as Control
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		if await _verify_forecast():
			await _verify_case()
	_finish()


func _verify_forecast() -> bool:
	check("尚未开簿" in _notes_text(), "the record distinguishes waiting from an expired appointment")
	check("第 1 日 · 辰时至午时" in _notes_text(), "the record presents an integer day and the authored inclusive hours")
	check(_notes_text().count("待查看") == 2 and not ("双绳" in _notes_text()), "a new run shows both leads without revealing the evidence")
	var travel: Button = await _fresh_button("ActionButton_go_to_town")
	check(travel != null and "抵达时仍可验货" in travel.text, "the travel forecast applies the same window to arrival")
	var before := _state()
	if not await _click("ActionHistoryTab"):
		return false
	check(_has_control("JournalScroll") and not _has_control("CaseNotesScroll") and _state() == before,
		"the history tab remains available and switching tabs leaves the session unchanged")
	if not await _click("CaseNotesTab"):
		return false
	for _step in range(2):
		if not await _click_sequence(["ActionButton_rest_practice", "ResultContinueButton"]):
			return false
	travel = await _fresh_button("ActionButton_go_to_town")
	check(travel != null and "至午时" in travel.text and "抵达时仍可验货" in travel.text, "the forecast includes the last valid arrival")
	if not await _click_sequence(["ActionButton_rest_practice", "ResultContinueButton"]):
		return false
	travel = await _fresh_button("ActionButton_go_to_town")
	check(travel != null and "至申时" in travel.text and "抵达时已收簿" in travel.text, "the forecast catches the missed connection while it is still noon upstairs")
	await _capture("01-travel-forecast.png", "the arrival warning uses the actual clock")
	return await _click_sequence(["NewRunButton", "ConfirmAcceptButton"])


func _verify_case() -> bool:
	if not await _click_sequence(["ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	if not await _read_sign():
		return false
	check("货牌还有一行小字" in _notes_text() and not ("判断" in _notes_text()), "one observation shows only the observed text")
	if not await _visit_resident("luo_songnian", Vector2(338, 562)) or not await _click("ResultContinueButton"):
		return false
	check("绳结却一个扎了两道" in _notes_text() and "判断" in _notes_text(),
		"the second clue reveals the evidence-based inference")
	for _entry in range(8):
		if not await _read_sign():
			return false
	check("绳结却一个扎了两道" in _notes_text() and "判断" in _notes_text(),
		"eight later observations cannot displace the earlier clue")
	await _check_layout("case notes", ["HeaderPanel", "ScenePanel", "CaseNotesTab", "ActionHistoryTab", "CaseNotesScroll"])
	await _capture("02-town-notes.png", "both recorded clues are present in the town journal")
	if not await _visit_resident("su_ahe", Vector2(1085, 530)):
		return false
	if not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check("已经处理" in _notes_text() and "结果 · 逐匾复核" in _notes_text(), "the recorded outcome is separate from the clues")
	var before := int(_town().interaction_count)
	if not await _ground_click(Vector2(160, 260)) or not await _wait_for_interaction(before):
		return false
	check(_state().scene == "tingyu_corridor" and "结果 · 逐匾复核" in _notes_text(), "the account remains available after returning to the corridor")
	await _capture("03-back-at-corridor.png", "the resolved case is visible after returning")
	return true


func _read_sign() -> bool:
	var before := int(_town().interaction_count)
	if not await _ground_click(Vector2(710, 560)) or not await _wait_for_interaction(before):
		return false
	return await _click("ResultContinueButton")


func _visit_resident(id: String, point: Vector2) -> bool:
	var before := int(_town().interaction_count)
	await _click_resident(id, point, false)
	return await _wait_for_interaction(before)


func _notes_text() -> String:
	var notes := app.call("ui_control", "CaseNotesScroll") as Control
	if notes == null or not notes.is_visible_in_tree():
		return ""
	var lines: Array[String] = []
	for child: Node in notes.get_node("CaseNotesContent").get_children():
		if child is Label:
			lines.append(child.text)
	return "\n".join(lines)
