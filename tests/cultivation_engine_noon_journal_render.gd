extends "res://tests/cultivation_engine_counter_evidence_render.gd"

const NoonScene := preload("res://scenes/demos/cultivation_engine_v59_noon_journal.tscn")
const CLOSE_JOURNAL := "JourneyJournalClose"
const OPEN_JOURNAL := "JourneyJournalOpen"
const DONE := "ResultContinueButton"
const RECORD := "NoonJournalRecordText"
const SIGN := "NoonJournalEvidence_street_sign"
const BASKETS := "NoonJournalEvidence_luo_songnian"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-noon-journal"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the case and town walk use a real window")
	test_store_dir = _allocate_store_dir()
	app = NoonScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	var early := qa_size.x >= 1000
	if await _click("PackStartButton_0") and await _begin_case(1 if early else 2) and await _walk_two_leads(early):
		check(await _finish_case(early), "both receipts can be opened in the journal and used for the real dispatch")
		if not early:
			check(await _miss_the_window(), "a long study archives the closed case and exposes the original late route")
	else:
		check(false, "the actual town investigation can start and be followed")
	_finish()


func _begin_case(rests: int) -> bool:
	for _step in rests:
		if not await _click_sequence(["ActionButton_rest_practice", DONE]):
			return false
	if not await _enter_town() or not await _walk_hint("su_ahe"):
		return false
	return await _leave_counter()


func _walk_two_leads(early: bool, capture_evidence: bool = true) -> bool:
	var before := _state()
	if not await _click(OPEN_JOURNAL):
		return false
	check(_label_contains("NoonJournalPendingText", "第 1 日 · 午时") and not _has_control(SIGN) and not _has_control(BASKETS)
		and _has_control("JourneyRoute_street_sign") and _has_control("JourneyRoute_luo_songnian") and _state() == before,
		"each known lead is actionable but its text stays undiscovered")
	await _check_layout("free investigation", ["NoonJournalPendingText", "JourneyRoute_street_sign", "JourneyRoute_luo_songnian", CLOSE_JOURNAL])
	if capture_evidence:
		await _capture("00-case-leads.png", "pick a street lead before having read either")
	var first := "luo_songnian" if early else "street_sign"
	var second := "street_sign" if early else "luo_songnian"
	if not await _read_from_book(first) or not await _close_reading() or not await _click(OPEN_JOURNAL):
		return false
	check(_has_control("NoonJournalEvidence_" + first) and not _has_control("NoonJournalEvidence_" + second)
		and not _has_control("NoonJournalInference"), "reading one physical clue exposes only its actual text")
	if not await _read_from_book(second) or not await _close_reading() or not await _click(OPEN_JOURNAL):
		return false
	check(_label_contains(SIGN, "双绳一匾入柜") and _label_contains(BASKETS, "一个只扎了一道")
		and _label_contains("NoonJournalInference", "交还罗松年") and _state().slot == before.slot
		and _state().stats == before.stats, "both routes lead to real free readings and unlock the paired inference")
	check(_has_control("JourneyRoute_liu_zhiheng") == early and _has_control("NoonJournalDeadline") == not early,
		"the measured remaining window controls the optional study shortcut")
	if capture_evidence:
		await _capture("01-case-evidence.png", "two genuine observations and the relevant decision are readable together")
	return true


func _finish_case(early: bool) -> bool:
	if early:
		if not await _read_from_book("liu_zhiheng"):
			return false
		if not await _click_sequence(["ChoiceButton_east_to_west", "DialogContinueButton", DONE, OPEN_JOURNAL]):
			return false
		check(_state().stats.understanding == 2 and _state().slot == 3 and not _has_control("JourneyRoute_liu_zhiheng"),
			"the original book puzzle changes understanding and still permits noon inspection")
	if not await _read_from_book("su_ahe"):
		return false
	check(_button_disabled(SORT) == not early and not _button_disabled(REVIEW), "the original counter validates evidence, understanding and time")
	var before := _state()
	if not await _click_sequence([SORT if early else REVIEW, "DialogContinueButton", DONE]):
		return false
	var settled := _state()
	check(settled.flags.herb_delivery_done and settled.flags.herb_delivery_sorted == early
		and settled.slot == before.slot + (0 if early else 1), "the choice uses the real time and settlement")
	if not await _click_sequence(["SaveButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90), "reloading keeps the result and both clues")
	if not await _click(OPEN_JOURNAL):
		return false
	check(_label_contains(RECORD, "当面交还罗松年" if early else "等罗松年来取")
		and not _has_control("NoonJournalPendingText") and not _has_control("NoonJournalDispatch"),
		"the finished case records the actual difference in handoff and hides unseen dispatch details")
	if not await _read_from_book("bridge_post") or not await _click(OPEN_JOURNAL):
		return false
	check(_label_contains("NoonJournalDispatch", "近岸石栏后" if early else "桥心宽处")
		and _has_control(BASKETS) and _has_control(SIGN), "the inspected dispatch expands the saved case and retains its observations")
	await _capture("02-dispatch-record.png", "read the actual handoff and dispatch explanation together")
	if not await _click_sequence([CLOSE_JOURNAL, "BridgeEscortButton"]):
		return false
	check(_audit().sparring.objective.pos == ([1, 2] if early else [2, 2]), "first bridge placement follows the chosen handling")
	return await _click_sequence(["SparringLeave", DONE])


func _miss_the_window() -> bool:
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]) or not await _begin_case(1):
		return false
	if not await _walk_two_leads(true, false) or not await _read_from_book("liu_zhiheng"):
		return false
	if not await _click_sequence(["ChoiceButton_copy_bookstall", "DialogContinueButton", DONE, OPEN_JOURNAL]):
		return false
	check(_state().slot == 4 and not _has_control("NoonJournalPendingText")
		and _label_contains(RECORD, "药铺已经收簿") and _has_control(BASKETS) and _has_control(SIGN),
		"the longer original choice closes the active case while retaining its real inspections")
	await _capture("03-window-closed.png", "the archived case sits beside the actual late opportunity")
	if not await _read_from_book("su_ahe"):
		return false
	return _state().event.id == "evening_tray_offer"


func _read_from_book(id: String) -> bool:
	var count := int(_town().interaction_count)
	if not await _click("JourneyRoute_" + id):
		return false
	check(_town().pending_target == id, "the journal requests a genuine walk to " + id)
	return await _wait_for_interaction(count)
