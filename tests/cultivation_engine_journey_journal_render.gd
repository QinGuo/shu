extends "res://tests/cultivation_engine_tray_mark_render.gd"

const JournalScene := preload("res://scenes/demos/cultivation_engine_v50_journey_journal.tscn")
const OPEN := "JourneyJournalOpen"
const CLOSE := "JourneyJournalClose"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-journey-journal"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the journal uses the actual window and input")
	test_store_dir = _allocate_store_dir()
	app = JournalScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		check(await _verify_new_journal() and await _finish_tray_and_return(false) and await _run_journal(),
			"the journal resumes an actual unfinished delivery and an independent investigation")
	else:
		check(false, "start with the original mentor introduction")
	_finish()


func _verify_new_journal() -> bool:
	var start := _state()
	if not await _click(OPEN):
		return false
	check(_visible_label_contains("眼下没有待续的街坊差事") and _visible_label_contains("还没有落笔的行旅")
		and not _has_control("JourneyLeadRiver") and not _has_control("JourneyLeadMark"), "unknown leads stay hidden in a fresh journal")
	if not await _escape_journal():
		return false
	check(root.gui_get_focus_owner() == app.call("ui_control", OPEN) and _state() == start,
		"Escape restores focus to the same button and opening or closing spends nothing")
	return _state() == start


func _run_journal() -> bool:
	if not await _click(OPEN):
		return false
	check(_has_control("JourneyReceiptHome") and _has_control("JourneyRoute_tea_seller") and _has_control("JourneyRoute_luo_songnian"),
		"the written trip and two distinct leads share the same view")
	if not await _pick_route("tea_seller") or not await _click_sequence(["ChoiceButton_take_river_tag", "DialogContinueButton", DONE]):
		return false
	if not await _click(OPEN) or not await _pick_route("luo_songnian") or not await _click(DONE):
		return false
	if not await _click(OPEN):
		return false
	var next_opening := "今日辰时" if int(_state().slot) == 0 else "明日辰时"
	check(_has_control("JourneyRoute_he_shouchuan") and not _has_control("JourneyRoute_zhou_xiaoman")
		and _intent_text("JourneyLeadRiverText", next_opening), "outside the hours only the inn is offered with the correct next opening")
	if not await _pick_route("street_sign", true):
		return false
	var after_clue := _state()
	check(after_clue.flags.tray_mark_board and not after_clue.flags.tray_mark_ahe and not _button_disabled(OPEN),
		"the free reading leaves a result with a journal entry")
	if not await _click(OPEN):
		return false
	check(_intent_text("JourneyLeadMarkText", "木牌 · 茶棚借印") and not _intent_text("JourneyLeadMarkText", "苏阿禾 ·")
		and not _has_control("JourneyRoute_su_ahe"), "a partial clue is readable before handling the result without skipping to the next interaction")
	if not await _click_sequence([CLOSE, DONE, "SaveButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	var ready := _state()
	check(ready.flags.tray_mark_board and ready.flags.river_tag_found and ready.phase == "ready",
		"loading keeps both actual unfinished errands")
	var direct := qa_size.x >= 1000
	if direct and not await _to_next_day():
		return false
	if not await _click(OPEN):
		return false
	check(_has_control("JourneyRoute_he_shouchuan") and _has_control("JourneyRoute_zhou_xiaoman") == direct
		and _has_control("JourneyRoute_su_ahe") and _has_control("JourneyReceiptHome"),
		"the journal restores independent routes and adds the direct handoff during the actual window")
	var target := "zhou_xiaoman" if direct else "he_shouchuan"
	await _check_layout("routes and previous trip", ["JourneyJournalSheet", CLOSE, "JourneyRoute_" + target, "JourneyReceiptHomeText"])
	await _capture("01-resume.png", "unfinished errands and the prior result are visible together")
	var before := _state()
	if not await _pick_route(target):
		return false
	check(_state().phase == "event" and _button_disabled(OPEN), "the route opens the original event and its decisions")
	var outcome := "return_tag_to_zhou" if direct else "leave_tag_at_inn"
	if not await _click_sequence(["ChoiceButton_" + outcome, "DialogContinueButton", DONE, OPEN]):
		return false
	var after := _state()
	check(after.slot == before.slot + int(direct) and after.stats.understanding == before.stats.understanding + 3 * int(direct)
		and _has_control("JourneyReceipt_" + outcome) and _has_control("JourneyRoute_su_ahe"),
		"the journal shows the actual handoff receipt and the other lead still waits")
	await _capture("02-handoff.png", "the new receipt is visible alongside the open case")
	if not await _click_sequence([CLOSE, "NewRunButton", "ConfirmAcceptButton", OPEN]):
		return false
	check(_state().scene == "tingyu_corridor" and not _has_control("JourneyReceiptHome")
		and not _has_control("JourneyLeadMark"), "a confirmed new run clears the journal")
	return true


func _to_next_day() -> bool:
	if not await _follow("mountain_exit") or not await _click_sequence([DONE, OPEN]):
		return false
	check(_has_control("JourneyLeadMark") and _has_control("JourneyLeadRiver") and
		not _has_control("JourneyRoute_he_shouchuan"), "a return to the mountains keeps the facts and leaves town navigation in town")
	await _capture("00-corridor.png", "the same two errands can be recalled away from town")
	return await _click_sequence([CLOSE, DAWN, "ConfirmAcceptButton", DONE, "ActionButton_go_to_town", DONE])


func _pick_route(id: String, check_pause: bool = false) -> bool:
	var before := _state()
	var count := int(_town().interaction_count)
	if not await _click("JourneyRoute_" + id):
		return false
	var walking := _town()
	check(not _has_control("JourneyJournalSheet") and walking.pending_target == id and _state().slot == before.slot,
		"the choice closes the journal and sets a real walking target without advancing time")
	if check_pause:
		if not await _click(OPEN):
			return false
		var paused := _state()
		await create_timer(0.3).timeout
		check(_state() == paused and _town().pending_target == id, "reading during a walk holds the route without changing position")
		if not await _escape_journal():
			return false
	return await _wait_for_interaction(count)


func _escape_journal() -> bool:
	var key := InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.pressed = true
	Input.parse_input_event(key)
	await process_frame
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	await process_frame
	return not _has_control("JourneyJournalSheet")
