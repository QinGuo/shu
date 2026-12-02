extends "res://tests/cultivation_engine_tray_mark_render.gd"

const MountainScene := preload("res://scenes/demos/cultivation_engine_v49_mountain_battle.tscn")
const REVIEW_BUTTON := "BridgeReviewButton"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-mountain-battle"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the tactical figures are verified in the native view")
	test_store_dir = _allocate_store_dir()
	app = MountainScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor() \
			and await _click_sequence(["ActionButton_go_to_mountain", DONE]):
		check(await _mountain_defence() if qa_size.x >= 1000 else await _wooden_formation(),
			"the painted board and the real encounter progress together")
	else:
		check(false, "reach the normal back mountain")
	_finish()


func _mountain_defence() -> bool:
	if not await _click("ActionButton_begin_sparring"):
		return false
	var board: Dictionary = _audit().sparring
	var art := app.call("ui_control", "MountainBattleArt") as TextureRect
	check(art != null and art.texture.resource_path.ends_with("back_mountain_training/far.png") and art.get_child_count() == 2,
		"the fight uses the familiar three layers of the real mountain scene")
	var figures := _figure_state()
	check(figures.has_all(["jiang", "tinglan", "ram", "sweep", "objective"]) and figures.ram.cell == [4, 2]
		and _incoming().objective.amount == 6, "named figures and basket damage occupy their real cells")
	if not await _click("Threat_ram"):
		return false
	var routes := app.call("ui_control", "BattleRoutes") as Control
	check(routes.get("spotlight") == "ram", "the enemy's move and strike can be singled out")
	await _capture("00-threat.png", "the marked attacker leads to the threatened basket")
	if not await _click_sequence(["BattleReviewToggle", "3,2"]):
		return false
	check(not _incoming().has("objective") and _intent_text("BattleEstimate", "12 → 12")
		and _incoming().get("jiang") == {"cell": [3, 2], "amount": 6} and _audit().sparring == board,
		"the warning follows the projected target without moving the actual unit")
	await _check_layout("protected route", ["BridgeFigures", "BattleEstimate", "BattleConfirm", "SparringEnd"])
	await _capture("01-step-preview.png", "the projected blocking step removes the damage marker")
	if not await _click("BattleCancel"):
		return false
	check(_incoming().objective.amount == 6, "cancel restores the six-point warning")
	var playback := app.call("ui_control", "BattlePlayback") as Control
	if not await _battle_action(["3,2"], playback) or not await _battle_action(["SparringEnd"], playback):
		return false
	var settled: Dictionary = _audit().sparring
	check(settled.objective.hp == 12 and _figure_state().jiang.cell == [3, 2] and _figure_state().jiang.hp == 10,
		"the basket stays whole and Jiang takes the predicted six damage")
	if not await _click(REVIEW_BUTTON):
		return false
	check(_intent_text("BridgeReviewTotals", "药篓耐久 12 → 12") and _intent_text("BridgeReviewEvents", "第 4 列第 3 行"),
		"round history retains the real move and durability")
	await _capture("02-review.png", "the actual round confirms which step mattered")
	if not await _click("BridgeReviewReplay") or not await _wait_for_journey_playback(playback):
		return false
	check(_audit().sparring == settled and _figure_state().jiang.cell == [3, 2], "replaying returns the exact state with the same figure")
	if not await _battle_action(["SparringEnd"], playback) or not await _click("SparringLeave"):
		return false
	return _state().flags.sparring_passed and "药篓耐久 12/12" in str(_state().last_result.message)


func _wooden_formation() -> bool:
	if not await _click("ActionButton_begin_mountain_duel"):
		return false
	var playback := app.call("ui_control", "BattlePlayback") as Control
	if not await _mountain_actions(["4,1", "4,2", "SparringEnd", "3,2", "4,2"], playback) \
			or not await _click_sequence(["SparringLeave", DONE, "ActionButton_begin_formation_trial"]):
		return false
	playback = app.call("ui_control", "BattlePlayback") as Control
	check(_figure_state().has_all(["pine_gate", "center_dummy", "south_dummy", "north_dummy"])
		and _figure_state().pine_gate.hp == 6, "the actual obstacles and each type of dummy have distinct tokens")
	await _capture("00-opening-formation.png", "the fragile gate and three wooden opponents are distinguishable")
	if not await _mountain_actions(["2,2", "BattleReviewToggle", "3,2"], playback):
		return false
	check(_figure_state().pine_gate.hp == 6 and _intent_text("BattleEstimate", "松木栅 6 → 0"), "the gate stays intact while its destruction is forecast")
	if not await _battle_action([], playback):
		return false
	check(not _figure_state().has("pine_gate") and _audit().sparring.barricades[0].hp == 0, "the broken gate clears the real cell")
	if not await _battle_action(["SparringEnd"], playback) or not await _click(REVIEW_BUTTON):
		return false
	check(_intent_text("BridgeReviewEvents", "松木栅 · −6") and _intent_text("BridgeReviewTotals", "江砚秋")
		and _visible_label_contains("后山破阵复盘"), "the ledger supports an encounter with no basket and reports damage to the gate")
	await _check_layout("formation round review", ["BridgeReviewTotals", "BridgeReviewEvents", "BridgeReviewReplay"])
	await _capture("01-formation-review.png", "the round review names the actual object that took damage")
	if not await _click("BridgeReviewReplay") or not await _wait_for_journey_playback(playback):
		return false
	return not _figure_state().has("pine_gate") and await _click("SparringLeave")


func _mountain_actions(ids: Array[String], playback: Control) -> bool:
	for id: String in ids:
		if not await _click(id) or not await _wait_for_journey_playback(playback):
			return false
	return true


func _incoming() -> Dictionary:
	return app.call("ui_control", "BridgeFigures").get("_incoming")


func _figure_state() -> Dictionary:
	var figures := app.call("ui_control", "BridgeFigures") as Control
	return figures.call("audit") if figures != null else {}
