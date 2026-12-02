extends "res://tests/cultivation_engine_bridge_reflection_render.gd"

const RosterScene := preload("res://scenes/demos/cultivation_engine_v39_skill_roster.tscn")
const ROSTER := "SwordManualRoster"
const STONE_BRIDGE := "Roster_begin_escort"
const BACK_MOUNTAIN := "Roster_begin_sparring"
const COVER_COURSE := "RosterLesson_drill_basket_cover"
const DONE := "ResultContinueButton"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-skill-roster"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "check roster with a native window")
	test_store_dir = _allocate_store_dir()
	app = RosterScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		check(await _inspect_and_train(qa_size.x < 1000), "the browsing choice becomes an actual learned move")
	else:
		check(false, "reach the ordinary ready corridor")
	_finish()


func _inspect_and_train(cover: bool) -> bool:
	var before := _state()
	if not await _click_sequence(["SwordManualButton", ROSTER, "Roster_begin_mountain_duel"]):
		return false
	check(_has_control("RosterKnown_jiang") and not _has_control("RosterKnown_tinglan"),
		"the duel lists only the actual player-side swordsman")
	if not await _click(STONE_BRIDGE):
		return false
	check(_state() == before and _label_contains(COVER_COURSE, "8") and _label_contains(COVER_COURSE, "1时辰"),
		"the roster previews the actual time and energy without changes")
	await _check_layout("bridge roster", ["SwordManualPanel", ROSTER, STONE_BRIDGE, COVER_COURSE, "RosterGoMountain"])
	await _capture("00-bridge-roster.png", "the roster shows the bridge formation and real lesson costs")
	if not await _click_sequence(["RosterGoMountain", DONE, "SwordManualButton", ROSTER]):
		return false
	check(_state().slot == before.slot and _state().stats == before.stats and _state().scene == "back_mountain",
		"the normal walk to the mountain spends no time or energy")
	if cover:
		if not await _click_sequence([STONE_BRIDGE, "RosterCompanionDrills"]):
			return false
		check(_state().phase == "event" and _state().stats == before.stats,
			"the button opens the actual dialogue without committing a lesson")
		if not await _click_sequence(["ChoiceButton_drill_cover", "DialogContinueButton", DONE, "SwordManualButton", ROSTER, STONE_BRIDGE]):
			return false
		check(_state().slot == before.slot + 1 and _state().stats.energy == before.stats.energy - 8
			and _label_contains("RosterKnown_tinglan", "护篓") and not _has_control(COVER_COURSE),
			"cover is learned at its advertised cost and now lists among the bridge moves")
		await _check_layout("trained bridge roster", ["RosterKnown_jiang", "RosterKnown_tinglan", "RosterCompanionDrills"])
		await _capture("01-learned-cover.png", "only the unlearned companion lesson remains")
		if not await _click(BACK_MOUNTAIN):
			return false
		return not _label_contains("RosterKnown_tinglan", "护篓")
	if not await _click("RosterLesson_pine_wind"):
		return false
	check(_label_contains("SwordManualStatus", "未习") and _has_control("SwordManualPractice"),
		"the roster opens the selected sword diagram and its live practice")
	if not await _click("SwordManualPractice") or not await _wait_for_phase("result", 360):
		return false
	if not await _click_sequence([DONE, "SwordManualButton", ROSTER]):
		return false
	check(_state().slot == before.slot + 1 and _state().stats.energy == before.stats.energy - 22,
		"the actual sword practice charges one time")
	await _check_layout("trained wooden trial", ["RosterKnown_jiang", "RosterKnown_tinglan", "SwordManualClose"])
	await _capture("01-learned-pine.png", "the learned sword is ready for the regular trial")
	return _label_contains("RosterKnown_jiang", "松风剑") and not _has_control("RosterLesson_pine_wind")
