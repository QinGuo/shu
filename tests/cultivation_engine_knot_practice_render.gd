extends "res://tests/cultivation_engine_bridge_tokens_render.gd"

const KnotScene := preload("res://scenes/demos/cultivation_engine_v38_knot_practice.tscn")
const DONE := "ResultContinueButton"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-knot-practice"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "both routes use their actual native scenes")
	test_store_dir = _allocate_store_dir()
	app = KnotScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		if qa_size.x >= 1000:
			check(await _enter_town() and await _play_illustrated_bridge(true), "timely arrival retains the existing escort outcome")
		elif await _hear_mentor():
			check(await _late_lesson() and await _repair_in_trial(), "late arrival leads to a different working technique")
	_finish()


func _late_lesson() -> bool:
	for _step in 3:
		if not await _click_sequence(["ActionButton_rest_practice", DONE]):
			return false
	if not await _enter_town() or not await _walk_hint("su_ahe"):
		return false
	if not await _click_sequence(["ChoiceButton_take_empty_tray", "DialogContinueButton", DONE]):
		return false
	if not await _walk_hint("luo_songnian"):
		return false
	check(_label_contains("KnotSkillPreview", "四点耐久") and _label_contains("TrayKnotPreview", "修为+5"),
		"the paid lesson previews the new repair and the existing cultivation insight")
	await _check_layout("late lesson", ["KnotSkillPreview", "ChoiceButton_hand_over_tray", "ChoiceButton_learn_tray_knot"])
	await _capture("00-lesson.png", "the new consequence is readable beside the usual lesson")
	if not await _click_sequence(["ChoiceButton_learn_tray_knot", "DialogContinueButton", "DialogContinueButton"]):
		return false
	check(_state().counts.study_empty_tray_knot == 1 and _has_control("KnotSkillLearned"),
		"the normal town result records the lesson once")
	if not await _click(DONE) or not await _walk_hint("mountain_exit"):
		return false
	return await _click_sequence([DONE, "ActionButton_go_to_mountain", DONE, "ActionButton_begin_sparring"])


func _repair_in_trial() -> bool:
	check(_has_control("tighten") and _audit().sparring.objective.hp == 12, "the trained Jiang brings repair to the ordinary trial")
	if not await _strike_or_wait("SparringEnd") or not await _click("BattleReviewToggle"):
		return false
	check(_audit().sparring.objective.hp == 6 and _label_contains("BattleEstimate", "6 → 0"),
		"the real first blow leads to a threatening second forecast")
	if not await _click_sequence(["tighten", "2,2"]):
		return false
	check(_label_contains("BattleEstimate", "6 → 4") and _label_contains("BattleEstimate", "紧结先补 4")
		and _audit().sparring.objective.hp == 6, "the forecast compares the repair and the next blow before committing")
	await _check_layout("repair preview", ["tighten", "BattleEstimate", "BattleConfirm", "SparringEnd"])
	await _capture("01-repair-preview.png", "repair before the second blow is clearly shown")
	if not await _strike_or_wait("BattleConfirm"):
		return false
	check(_audit().sparring.objective.hp == 10 and _button_disabled("tighten"),
		"the confirmation actually repairs and spends the action")
	if not await _click("SparringEnd") or not await _strike_or_wait("BattleConfirm"):
		return false
	check(_audit().sparring.phase == "won" and _audit().sparring.objective.hp == 4,
		"the regular trial ends with the exact forecast")
	await _capture("02-saved-basket.png", "the saved basket remains visible at the end of the original trial")
	if not await _click("SparringLeave"):
		return false
	check(_state().flags.sparring_passed and _state().flags.tray_knot_hint,
		"trial settlement retains the separate bonus for the next regular sword practice")
	return true
