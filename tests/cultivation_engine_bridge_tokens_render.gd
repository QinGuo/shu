extends "res://tests/cultivation_engine_bridge_rounds_render.gd"

const IllustratedScene := preload("res://scenes/demos/cultivation_engine_v32_bridge_tokens.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-bridge-tokens"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the illustrated figures use a native battle window")
	test_store_dir = _allocate_store_dir()
	app = IllustratedScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0", "ActionButton_go_to_town", "ResultContinueButton"]):
		check(await _play_illustrated_bridge(qa_size.x >= 1000), "figures, threat marks and live controls agree throughout the crossing")
	_finish()


func _play_illustrated_bridge(defend: bool) -> bool:
	if not await _walk_hint("su_ahe") or not await _click_sequence([REVIEW, "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _walk_hint("bridge_post") or not await _click("BridgeEscortButton"):
		return false
	var initial: Dictionary = _audit().sparring
	var figures := _figure_state()
	check(figures.size() == 5 and figures.has_all(["jiang", "tinglan", "ram", "sweep", "objective"]),
		"the board places all four identities and the basket")
	for member: Dictionary in initial.units:
		check(figures[member.id].cell == member.pos and figures[member.id].hp == member.hp, "the illustrated cell matches " + member.id)
	check(figures.objective.cell == [2, 2] and figures.objective.hp == 12 and figures.objective.threatened,
		"the live basket shows full durability and a red warning")
	await _check_layout("illustrated bridge", ["BridgeFigures", "2,2", "4,2", "BattleEstimate", "SparringEnd", "SparringLeave"])
	await _capture("00-bridge.png", "the original five illustrated pieces and dangerous cells are visible together")
	var display := app.call("ui_control", "BattlePlayback") as Control
	if defend:
		var tile := await _fresh_button("3,2")
		if tile == null:
			return false
		var motion := InputEventMouseMotion.new()
		motion.position = root.get_final_transform() * (tile.get_global_transform_with_canvas() * (tile.size * 0.5))
		motion.global_position = motion.position
		root.push_input(motion)
		await process_frame
		await process_frame
		check(not _figure_state().objective.threatened and _audit().sparring == initial,
			"aiming at a blocking step updates the warning without moving Jiang")
		if not await _click("3,2"):
			return false
		if display.visible:
			check(not _figure_state().has("jiang") and (display.get("token_renderer") as Callable).is_valid(),
				"the same illustrated Jiang moves without a duplicate figure on his old square")
			await _capture("01-move.png", "the illustrated moving piece uses the live action animation")
		if not await _wait_for_journey_playback(display):
			return false
		check(_figure_state().jiang.cell == [3, 2], "the placed figure arrives on the real new cell")
	if not await _strike_or_wait("SparringEnd"):
		return false
	var first: Dictionary = _audit().sparring
	var expected := 12 if defend else 6
	check(_figure_state().objective.hp == expected and first.objective.hp == expected,
		"the illustrated basket meter follows the actual damage")
	await _capture("02-after-round.png", "the board shows the changed durability with the same characters")
	if not await _click_sequence(["BridgeReviewButton", "BridgeReviewReplay"]):
		return false
	if not await _wait_for_journey_playback(display):
		return false
	check(_audit().sparring == first and _figure_state().objective.hp == expected,
		"replaying restores the same live pieces and durability")
	if not await _strike_or_wait("SparringEnd"):
		return false
	var ended: Dictionary = _audit().sparring
	check(ended.phase == ("won" if defend else "lost") and _figure_state().objective.hp == ended.objective.hp,
		"the end state keeps the actual basket on the board, even when empty")
	await _capture("03-terminal.png", "the original result agrees with the illustrated positions")
	if not await _click("SparringLeave"):
		return false
	check(_state().flags.escort_delivered == defend and ("药篓耐久 %d/12" % ended.objective.hp) in _state().last_result.message,
		"leaving returns the existing receipt with the exact durability")
	return true


func _figure_state() -> Dictionary:
	var overlay := app.call("ui_control", "BridgeFigures") as Control
	return overlay.call("audit") if overlay != null else {}
