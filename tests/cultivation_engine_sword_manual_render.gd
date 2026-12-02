extends "res://tests/cultivation_engine_battle_playback_render.gd"

const ManualScene := preload("res://scenes/demos/cultivation_engine_v25_sword_manual.tscn")
const OPEN := "SwordManualButton"
const CLOSE_BOOK := "SwordManualClose"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-sword-manual"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the manual uses native screen controls")
	test_store_dir = _allocate_store_dir()
	app = ManualScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		check(await _browse_manual(), "the whole manual can be read without changing the run")
		check(await _practice_and_enter(qa_size.x >= 1000), "normal practice and combat follow the manual's selected style")
	_finish()


func _browse_manual() -> bool:
	var before := _state()
	if not await _click(OPEN):
		return false
	check(not _has_control("SaveButton") and not _has_control("SwordManualPractice")
		and _visible_label_contains("预计受伤 6 → 3") and _visible_label_contains("未习 · 练一次即可上场"),
		"the corridor shows the guard example and read-only practice status")
	await _check_layout("open manual", ["SwordManualPanel", "SwordManualGrid", "SwordManual_pine_wind",
		"SwordManual_swift_swallow", "SwordManualPracticeForecast", CLOSE_BOOK])
	await _capture("01-guard.png", "the five-style list, paper grid and guard estimate fit together")
	if not await _click("SwordManual_listening_rain"):
		return false
	check(_visible_label_contains("共 8 点伤害"), "the live pierce diagram displays two actual hits")
	if not await _click("SwordManualStone"):
		return false
	check(_visible_label_contains("共 4 点伤害") and _visible_label_contains("山石"),
		"placing the stone changes the board and actual damage")
	await _capture("02-pierce-blocked.png", "the same move hits just one dummy with a stone placed")
	if not await _click("SwordManual_returning_tide"):
		return false
	check(_visible_label_contains("击退 2 格") and _visible_label_contains("落点"), "the knockback marks the actual landing")
	if not await _click("SwordManualStone"):
		return false
	check(_visible_label_contains("击退 1 格"), "the new rock advances the actual landing toward the actor")
	if not await _click("SwordManual_rising_peak"):
		return false
	check(_visible_label_contains("预计受伤 6 → 0"), "the interrupted enemy does not deal its projected damage")
	if not await _click("SwordManual_swift_swallow"):
		return false
	check(_visible_label_contains("命中 3 具木人") and _visible_label_contains("共 12 点伤害"),
		"the unblocked sweep illustrates all three cells")
	await _check_layout("sweep example", ["SwordManualGrid", "SwordManualStone", "SwordManualEffect", CLOSE_BOOK])
	await _capture("03-sweep.png", "the open landscape example shows all three targets")
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	root.push_input(escape)
	await process_frame
	await process_frame
	return not _has_control("SwordManualPanel") and _has_control("SaveButton") and _state() == before


func _practice_and_enter(pierce: bool) -> bool:
	if not await _click_sequence(["ActorButton_mentor_zhixian", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton", "ActionButton_go_to_mountain",
		"ResultContinueButton", OPEN]):
		return false
	var practice := "listening_rain" if pierce else "swift_swallow"
	var status_button := "SwordManual_" + practice
	if not await _click(status_button):
		return false
	var before := _state()
	check(_visible_label_contains("精力−22") and _visible_label_contains("剑术+10"), "the training card shows the actual host forecast")
	await _check_layout("mountain manual", ["SwordManualPractice", "SwordManualPracticeForecast"])
	if not await _click("SwordManualPractice"):
		return false
	check(_state().phase == "performing" and not _has_control("SwordManualPanel") and _button_disabled(OPEN),
		"one press closes the sheet and starts the original occupied animation")
	if not await _wait_for_phase("result", 240):
		return false
	var result := _state()
	check(result.last_result.action_id == practice and int(result.counts.get(practice, 0)) == 1
		and result.stats.energy == before.stats.energy - 22 and result.last_result.delta.slots == 1,
		"the normal receipt charges one practice and earns its real count")
	if not await _click_sequence(["SaveButton", "ResultContinueButton", OPEN, status_button]):
		return false
	check(_visible_label_contains("已习 · 1 次"), "reopening reads the new count from the same run")
	await _capture("04-learned.png", "the learned state and live forecast are visible after real practice")
	if not await _click_sequence([CLOSE_BOOK, "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(result, 90), "loading restores the exact result and practiced style")
	if not await _click_sequence(["ResultContinueButton", "ActionButton_begin_mountain_duel"]):
		return false
	check(not _has_control(OPEN) and not _button_disabled("pierce" if pierce else "swift_swallow_sweep")
		and _button_disabled("pine_wind_strike"), "the active fight offers exactly the learned move")
	var display := app.call("ui_control", "BattlePlayback") as Control
	if pierce:
		if not await _click_sequence(["pierce", "4,2"]) or not await _wait_for_playback_end(display):
			return false
		check(_audit().sparring.units[1].hp == 6, "the practiced thrust reaches an actual opponent two spaces away")
	if not await _click_sequence(["SparringLeave", "ResultContinueButton", "NewRunButton", "ConfirmAcceptButton", OPEN]):
		return false
	check(_state().run_id != result.run_id and _state().counts.is_empty() and _visible_label_contains("未习 · 练一次即可上场"),
		"a new game also resets the manual")
	return true
