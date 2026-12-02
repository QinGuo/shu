extends "res://tests/cultivation_engine_escort_cover_render.gd"

const ReflectionScene := preload("res://scenes/demos/cultivation_engine_v34_bridge_reflection.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-bridge-reflection"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the battle and homecoming use an actual native window")
	test_store_dir = _allocate_store_dir()
	app = ReflectionScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor() and await _learn_cover():
		check(await _cover_the_crossing(qa_size.x < 1000), "the played lesson reaches the actual mentor record")
	else:
		check(false, "training settles through the original scene")
	_finish()


func _after_cover_crossing() -> bool:
	var settled := _state()
	check(settled.last_result.bridge_teamwork.absorbed == 3 and settled.last_result.bridge_teamwork.basket_hp == 3,
		"the completed crossing has facts at the ordinary saveable receipt")
	if not await _click("ResultContinueButton") or not await _walk_hint("mountain_exit"):
		return false
	if not await _click("ResultContinueButton"):
		return false
	check(not _has_control("ActionButton_open_journey_home_bridge"), "the reflection follows the real report")
	if not await _click_sequence(["ActionButton_escort_report_pass", "ResultContinueButton"]):
		return false
	var before := _state()
	if not await _click("ActorButton_mentor_zhixian"):
		return false
	var expected := "首趟 · 交割 · 药篓 3/12 · 护篓挡下 3 点"
	check(_label_contains("BridgeReflectionFacts", expected) and _label_contains("BridgeReflectionNote", "篓沿")
		and not _has_control("JourneyHomeRecord"), "the mentor response reflects the actual protection before writing")
	await _check_layout("bridge reflection", ["BridgeReflectionFacts", "BridgeReflectionNote", "ChoiceButton_journey_later",
		"ChoiceButton_write_journey_entry"])
	await _capture("07-mentor-reflection.png", "mentor notes and the actual battle outcome appear with the choice")
	if not await _click_sequence(["ChoiceButton_journey_later", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check(_state().stats == before.stats and _state().slot == before.slot and not _state().flags.journey_home_recorded,
		"deferring does not charge resources or write the permanent entry")
	if not await _click_sequence(["ActorButton_mentor_zhixian", "ChoiceButton_write_journey_entry", "DialogContinueButton"]):
		return false
	var recorded := _state()
	check(_label_contains("JourneyHomeResultDetail", expected) and _has_control("JourneyHomeRecord")
		and recorded.stats == before.stats and recorded.slot == before.slot and recorded.counts.inscribe_journey == 1,
		"the existing journal receives the same facts as one free milestone")
	await _check_layout("written reflection", ["JourneyHomeResultTitle", "JourneyHomeResultDetail", "ResultContinueButton"])
	await _capture("08-written-reflection.png", "the history and the continuing cultivation action fit together")
	if not await _click_sequence(["SaveButton", "ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(recorded, 90) and _label_contains("JourneyHomeResultDetail", expected),
		"the written facts survive the normal checkpoint")
	if not await _click_sequence(["ResultContinueButton", "ActionButton_rest_practice", "ResultContinueButton"]):
		return false
	check(_has_control("JourneyHomeRecord") and not _has_control("ActionButton_open_journey_home_bridge"),
		"ordinary cultivation continues beside the completed single entry")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != recorded.run_id and not _has_control("JourneyHomeRecord"),
		"a new run clears the written reflection")
	return true
