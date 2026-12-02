extends "res://tests/cultivation_engine_town_walk_render.gd"

const SparringScene := preload("res://scenes/demos/cultivation_engine_v09_sparring.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-sparring"
	_parse_user_args()
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the board uses an actual native display")
	test_store_dir = _allocate_store_dir()
	app = SparringScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0", "ActionButton_talk_mentor",
		"DialogContinueButton", "DialogContinueButton", "DialogContinueButton", "DialogContinueButton",
		"ChoiceButton_return_to_practice", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "ResultContinueButton", "ActionButton_go_to_mountain", "ResultContinueButton"]):
		await _play_sparring()
	_finish()


func _play_sparring() -> bool:
	if not await _click("ActionButton_begin_sparring"):
		return false
	check(_button_disabled("pierce") and _button_disabled("push"), "an untrained player sees both techniques locked")
	await _check_layout("sparring", ["jiang", "2,2", "6,4", "SparringEnd", "SparringLeave"])
	await _capture("01-sparring-start.png", "the protected basket and threat squares are visible")
	if not await _click_sequence(["SparringEnd", "SparringEnd"]):
		return false
	check(_board().get("outcome") == "defeat", "two idle rounds allow the wooden opponent to break the objective")
	if not await _click_sequence(["SparringLeave", "ResultContinueButton", "ActionButton_returning_tide"]):
		return false
	check(await _wait_for_phase("result", 240), "the original back-mountain practice reaches its real result")
	if not await _click_sequence(["ResultContinueButton", "ActionButton_begin_sparring"]):
		return false
	check(not _button_disabled("push") and _button_disabled("pierce"), "the one recorded form unlocks only its corresponding skill")
	if not await _click_sequence(["3,2", "push"]):
		return false
	var target := await _fresh_button("4,2")
	var landing := await _fresh_button("6,2")
	if target == null or landing == null:
		return false
	var move := InputEventMouseMotion.new()
	move.position = root.get_final_transform() * (target.get_global_transform_with_canvas() * (target.size * 0.5))
	move.global_position = move.position
	root.push_input(move)
	await process_frame
	await process_frame
	check(landing.text == "击退落点" and absf(landing.size.x - target.size.x) <= 1.0,
		"the exact previewed landing tile is labelled without growing its column")
	await _capture("02-push-preview.png", "the marked destination follows the rule prediction")
	if not await _click("4,2"):
		return false
	check(_position_for("ram") == [6, 2], "the selected grid move and learned sword displace the threat")
	await _capture("02-after-push.png", "the displaced opponent and updated threat are visible")
	if not await _click_sequence(["SparringEnd", "SparringEnd"]):
		return false
	check(_board().get("outcome") == "victory", "the actual board settles as success")
	await _capture("03-sparring-won.png", "the defended objective produces a clear result")
	if not await _click_sequence(["SparringLeave", "SaveButton"]):
		return false
	var saved := _state()
	check(saved.flags.sparring_passed and saved.slot == 3 and saved.scene == "back_mountain",
		"the defeat, practice and defence each consumed one slot and returned to cultivation")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(saved, 90) and _board().is_empty(), "loading a settled win restores its receipt without replay")
	return true


func _board() -> Dictionary:
	return _audit().get("sparring", {})


func _position_for(id: String) -> Array:
	for member: Dictionary in _board().get("units", []):
		if member.id == id:
			return member.pos
	return []
