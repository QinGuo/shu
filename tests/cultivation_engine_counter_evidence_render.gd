extends "res://tests/cultivation_engine_street_hours_render.gd"

const CounterScene := preload("res://scenes/demos/cultivation_engine_v30_counter_evidence.tscn")
const SIGN_TEXT := "CounterText_street_sign"
const BASKET_TEXT := "CounterText_luo_songnian"
const SORT := "ChoiceButton_sort_baskets"
const REVIEW := "ChoiceButton_review_baskets"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-counter-evidence"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the counter and bridge use a native game window")
	test_store_dir = _allocate_store_dir()
	app = CounterScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		check(await _follow_the_evidence(qa_size.x >= 1000), "the counter directs a real investigation and leads to its own bridge setup")
	_finish()


func _follow_the_evidence(early: bool) -> bool:
	for _step: int in (1 if early else 2):
		if not await _click_sequence(["ActionButton_rest_practice", "ResultContinueButton"]):
			return false
	if not await _enter_town() or not await _walk_hint("su_ahe"):
		return false
	var arrived := _state()
	check(_label_contains(SIGN_TEXT, "到街口") and _label_contains(BASKET_TEXT, "到街西")
		and not _has_control("CounterInference") and _button_disabled(SORT) and not _button_disabled(REVIEW),
		"before seeing either object the two papers show leads and the original fallback remains")
	check(_label_contains("CounterUnderstanding", "赶不上今日收簿" if not early else "书铺校记"),
		"the cabinet reflects whether studying can still fit the real window")
	await _check_layout("unread counter", ["ScenePanel", SIGN_TEXT, BASKET_TEXT, REVIEW, SORT, "ChoiceButton_visit_street"])
	await _capture("00-leads.png", "the counter points to observations the character has yet to make")
	if not await _leave_counter() or not await _walk_hint("street_sign") or not await _close_reading():
		return false
	if not await _click_caption("su_ahe"):
		return false
	check(_label_contains(SIGN_TEXT, "双绳一匾入柜") and _label_contains(BASKET_TEXT, "到街西")
		and not _has_control("CounterInference") and _button_disabled(SORT),
		"seeing only the wooden plaque reveals only the original plaque text")
	await _capture("01-one-clue.png", "the unopened clue stays unread after a real inspection")
	if not await _leave_counter() or not await _walk_hint("luo_songnian") or not await _close_reading():
		return false
	check(_state().slot == arrived.slot and _state().stats == arrived.stats,
		"walking, both original observations, and leaving the cabinet are free")
	if early:
		check("还能赶回验货" in _route_status(), "the route uses the shortest successful study before closing")
		if not await _walk_hint("liu_zhiheng"):
			return false
		check(_label_contains("CounterStudyDeadline", "1时辰至午时，仍可验货")
			and _label_contains("CounterStudyDeadline", "2时辰至申时，药铺已收簿"),
			"the book shows the cost of its two durations without answering the riddle")
		await _check_layout("book deadline", ["CounterStudyDeadline", "ChoiceButton_copy_bookstall", "ChoiceButton_east_to_west"])
		if not await _click_sequence(["ChoiceButton_east_to_west", "DialogContinueButton", "ResultContinueButton"]):
			return false
		check("可回药铺" in _route_status() and _state().stats.understanding == 2 and _state().slot == 3,
			"the original successful correction supplies real understanding by noon")
	else:
		check("赶不上收簿" in _route_status() and _has_control("TownRoute_su_ahe"),
			"at noon the guide leaves the legitimate one-slot review reachable")
	if not await _walk_hint("su_ahe"):
		return false
	check(_label_contains(BASKET_TEXT, "一个只扎了一道") and _label_contains("CounterInference", "交还罗松年")
		and _button_disabled(SORT) == not early, "the paired evidence and real understanding determine availability separately")
	var review := app.call("ui_control", REVIEW) as Button
	var sort := app.call("ui_control", SORT) as Button
	check(review != null and "至申时" in review.text and sort != null and "当场交还一匾" in sort.text,
		"the buttons show the actual review time and immediate separation")
	await _check_layout("compared counter", ["CounterInference", SIGN_TEXT, BASKET_TEXT, REVIEW, SORT])
	await _capture("02-comparison.png", "the two real observations support the decision on the same surface")
	var before := _state()
	if not await _click_sequence([SORT if early else REVIEW, "DialogContinueButton", "ResultContinueButton"]):
		return false
	var settled := _state()
	check(settled.flags.herb_delivery_done and settled.flags.herb_delivery_sorted == early
		and settled.slot == int(before.slot) + (0 if early else 1), "the original host settles the chosen branch at its displayed cost")
	if not await _click_sequence(["SaveButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90), "a safe reload preserves observations, clock, and inspection result")
	if not await _walk_hint("bridge_post"):
		return false
	check(_label_contains("BridgeEscortHint", "近岸石栏后" if early else "桥心宽处"),
		"the dispatch plaque describes the exact configuration before the player leaves")
	await _capture("03-briefing.png", "the bridge placement is explained at the dispatch plaque")
	if not await _click("BridgeEscortButton"):
		return false
	var box: Dictionary = _audit().sparring.objective
	check(box.pos == ([1, 2] if early else [2, 2]),
		"the actual bridge uses the same basket placement the dispatch described")
	await _capture("04-on-the-bridge.png", "the real board matches the inspection and dispatch")
	return await _click_sequence(["SparringLeave", "ResultContinueButton", "NewRunButton", "ConfirmAcceptButton"]) \
		and not _state().flags.herb_delivery_done


func _walk_hint(id: String) -> bool:
	var count := int(_town().interaction_count)
	if not await _click("TownRoute_" + id):
		return false
	check(_town().pending_target == id, "the current route requests a real walk to " + id)
	return await _wait_for_interaction(count)


func _leave_counter() -> bool:
	return await _click_sequence(["ChoiceButton_visit_street", "DialogContinueButton", "ResultContinueButton"])


func _label_contains(id: String, fragment: String) -> bool:
	var label := app.call("ui_control", id) as Label
	return label != null and label.is_visible_in_tree() and fragment in label.text
