extends "res://tests/cultivation_engine_bridge_escort_render.gd"

const BookstallScene := preload("res://scenes/demos/cultivation_engine_v14_bookstall_notes.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-bookstall"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "a native display shows the bookstall")
	test_store_dir = _allocate_store_dir()
	app = BookstallScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		await _play_books(qa_size.x < 1000)
	_finish()


func _play_books(copy: bool) -> bool:
	if not copy and not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _click_sequence(["ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	if not await _visit("liu_zhiheng"):
		return false
	check(_state().slot == 1 and _state().stats.understanding == 0, "walking and opening the book do not spend time or increase insight")
	if not await _click("BookstallNotesTab"):
		return false
	await _check_layout("bookstall choice", ["PhasePanel", "BookstallNotesScroll", "ChoiceButton_east_to_west",
		"ChoiceButton_copy_bookstall", "ChoiceButton_leave_bookstall"])
	await _capture("01-records.png", "two original slips, their question and the choice costs are visible together")
	if not await _click_sequence(["ChoiceButton_leave_bookstall", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check(_state().slot == 1 and not _state().flags.bookstall_studied, "leaving the desk preserves the chance to return")
	if not await _visit("liu_zhiheng"):
		return false
	var chosen := "ChoiceButton_copy_bookstall" if copy else "ChoiceButton_east_to_west"
	if not await _click_sequence([chosen, "DialogContinueButton", "SaveButton"]):
		return false
	var studied := _state()
	var learned := 1 if copy else 2
	check(studied.stats.understanding == learned and studied.slot == (3 if copy else 2), "the visible result charges the corresponding duration and insight")
	check(_has_control("BookstallProgress"), "the result is placed under the original two records")
	await _capture("02-studied.png", "the bookstall journal shows the actual branch and gains")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(studied, 90) and _has_control("BookstallProgress"), "restore both the record and completed progress")
	if not await _click("ResultContinueButton") or not await _visit("street_sign") or not await _click("ResultContinueButton"):
		return false
	if not await _visit("luo_songnian") or not await _click("ResultContinueButton") or not await _visit("su_ahe"):
		return false
	check(not _button_disabled("ChoiceButton_sort_baskets"), "the existing case recognises insight obtained in town")
	await _capture("03-sort-option.png", "the old medicine case offers its faster route after study and observation")
	if not await _click_sequence(["ChoiceButton_sort_baskets", "DialogContinueButton", "ResultContinueButton", "CaseNotesTab"]):
		return false
	check(_state().flags.herb_delivery_sorted and _state().slot == studied.slot, "the informed medicine choice pays no further time")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().scene == "tingyu_corridor" and not _state().flags.bookstall_studied, "new run resets the study result")
	return true
