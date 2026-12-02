extends "res://tests/cultivation_engine_bridge_relay_test.gd"

const RECEIPTS_MANIFEST := "res://games/shu_delivery_followup/game.json"
const TRAINING_PATH := "res://games/shu_delivery_followup/swordbook_training.json"
const PINE := "pine_wind_strike"
const PEAK := "rising_peak_interrupt"
const SWEEP := "swift_swallow_sweep"


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(RECEIPTS_MANIFEST)
	check(loaded.ok, "the existing receipts pack loads")
	if loaded.ok:
		town = loaded.pack
		_play_swordbook()
	print("CULTIVATION_ENGINE_SWORDBOOK_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _play_swordbook() -> void:
	var session := SparringSession.new()
	var overlay: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	session.swordbook_training = overlay
	if not session.configure(town).ok:
		check(false, "the combat overlay validates against all four encounters")
		return
	check(session.select_action("talk_mentor").ok, "start with the existing mentor interaction")
	for _line in 4:
		check(session.continue_event().ok, "read the mentor's words")
	check(session.choose("return_to_practice").ok, "pick the original free lesson")
	for _line in 3:
		check(session.continue_event().ok, "finish the mentor's response")
	if not session.acknowledge_result().ok or not session.select_action("go_to_mountain").ok or not session.acknowledge_result().ok:
		check(false, "reach the existing training grounds")
		return
	var original := session.snapshot()
	if not session.select_action(SparringSession.DUEL_START, "locked-start").ok:
		check(false, "open the untrained duel")
		return
	check(session.battle.unit("jiang").skills == ["strike", "guard"], "all five styles start locked")
	check(session.battle.abandon().ok and session.finish_sparring(original.run_id, "locked-start").ok,
		"leave the first board with its ordinary cost")
	var plain := SparringSession.new()
	check(plain.configure(town).ok and plain.restore(original).ok and plain.snapshot() == original,
		"a normal session can restore the same checkpoint without the combat overlay")
	var one_style := {}
	for practice in ["pine_wind", "rising_peak", "swift_swallow", "listening_rain", "returning_tide"]:
		if not _practice(plain, practice):
			check(false, "the predecessor can train %s" % practice)
			return
		if practice == "pine_wind":
			one_style = plain.snapshot()
		if int(plain.state.stats.energy) < 22:
			check(plain.select_action("rest_practice").ok and plain.acknowledge_result().ok, "rest with the original rules")
	var trained := plain.snapshot()
	check(session.restore(trained).ok and session.snapshot() == trained, "old-edition counts enter the new view without conversion")
	if not session.select_action(SparringSession.DUEL_START, "swordbook-duel").ok:
		check(false, "begin the real duel with the restored training")
		return
	var board := session.battle
	var learned: Array = board.unit("jiang").skills
	check([PINE, PEAK, SWEEP, "pierce", "push"].all(func(skill: String) -> bool: return skill in learned)
		and board.unit("tinglan").skills.is_empty(), "the right actor can use all five techniques")
	_check_repeat_interrupt(board)
	check(board.move_unit("jiang", [3, 2]).ok, "move into the enemy's marked line")
	var initial := board.snapshot()
	var pine := board.forecast_round("jiang", PINE, [4, 2])
	check(pine.ok and pine.damage.jiang == 3 and pine.action_events.back().type == "guard"
		and board.snapshot() == initial, "the guarding strike previews its actual damage reduction")
	check(board.use_skill("jiang", PINE, [4, 2]).ok and board.unit("tinglan").hp == 6
		and board.end_round().ok and board.unit("jiang").hp == 13 and not board.unit("jiang").guarded,
		"four damage and the three-point guard settle on the real board for one round")
	var peak := board.forecast_round("jiang", PEAK, [4, 2])
	check(peak.ok and peak.plans[0].interrupted and peak.damage.is_empty(), "the interruption preview clears the real counter")
	check(board.use_skill("jiang", PEAK, [4, 2]).ok and board.unit("tinglan").hp == 4
		and board.end_round().ok and board.unit("jiang").hp == 13, "the interrupted attack deals no damage")
	check(board.use_skill("jiang", "strike", [4, 2]).ok and board.state.phase == "won", "both attacks contribute to an actual win")
	var won := session.finish_sparring(original.run_id, "swordbook-duel")
	check(won.ok and won.delta.slots == 1 and won.delta.stats.sword == 6,
		"the new moves still use the original one-hour victory receipt")
	check(plain.restore(session.snapshot()).ok and plain.snapshot() == session.snapshot(), "the predecessor can read back the new victory exactly")
	if not session.acknowledge_result().ok or not session.select_action(SparringSession.START, "sweep-session").ok:
		check(false, "open the existing team exercise to check the sweep")
		return
	check(SWEEP in session.battle.unit("jiang").skills and SWEEP not in session.battle.unit("tinglan").skills,
		"the same training also applies to the team board")
	_check_sweep_pattern(session.battle)
	_check_bridge_training(overlay, one_style)


func _practice(session: SparringSession, action: String) -> bool:
	var op := "swordbook-" + action
	if not session.select_action(action, op).ok:
		return false
	return session.finish_presentation(session.state.run_id, op).ok and session.acknowledge_result().ok


func _check_repeat_interrupt(live: SparringSession.Rules) -> void:
	var board := SparringSession.Rules.new()
	var ready := board.configure(live.definition)
	if not ready.ok or not board.move_unit("jiang", [3, 2]).ok:
		check(false, "set up the same duel for a four-round balance check")
		return
	for round_index in 4:
		check(board.use_skill("jiang", PEAK, [4, 2]).ok and board.end_round().ok,
			"repeat the interruption in round %d" % (round_index + 1))
	check(board.state.outcome == "timeout" and board.unit("tinglan").hp == 2 and board.unit("jiang").hp == 16,
		"repeating the safe interruption leaves the opponent standing when time runs out")


func _check_bridge_training(overlay: Dictionary, trained: Dictionary) -> void:
	var session := SparringSession.new()
	session.swordbook_training = overlay
	if not session.configure(town).ok or not session.restore(trained).ok:
		check(false, "restore the early Songfeng practice before going to town")
		return
	check(session.select_action("return_to_corridor").ok and session.acknowledge_result().ok, "leave the mountain on time")
	_town_ready(session)
	_at_apprentice(session)
	check(_interact(session, "su_ahe", "").ok and session.choose("review_baskets").ok
		and session.continue_event().ok and session.acknowledge_result().ok, "complete the original timed inspection")
	check(_move(session, [1010, 560]).ok, "walk toward the original dispatch")
	_at_post(session, "swordbook-post")
	if not session.select_action(SparringSession.ESCORT_START, "swordbook-escort").ok:
		check(false, "open the original escort")
		return
	check(PINE in session.battle.unit("jiang").skills and PEAK not in session.battle.unit("jiang").skills,
		"the first escort derives its weapon list from the same early training")
	check(session.battle.abandon().ok and session.finish_sparring(session.state.run_id, "swordbook-escort").ok
		and session.acknowledge_result().ok, "leave and settle the first trip")
	_leave_town(session)
	check(session.select_action(SparringSession.REPORT_CLOSE).ok and session.acknowledge_result().ok, "report the outcome before retrying")
	_town_ready(session)
	_at_post(session, "swordbook-relay-post")
	check(session.select_action(SparringSession.RELAY_START, "swordbook-relay").ok
		and PINE in session.battle.unit("jiang").skills and PINE not in session.battle.unit("tinglan").skills,
		"the next-day relay uses the same trained actor")


func _check_sweep_pattern(live: SparringSession.Rules) -> void:
	# Compact geometry fixture using the actual unlocked team definition.
	var fixture := live.definition.duplicate(true)
	fixture.units[2].pos = [3, 2]
	fixture.units[3].pos = [3, 3]
	var board := SparringSession.Rules.new()
	if not board.configure(fixture).ok:
		check(false, "align two enemies and an ally in the three sweep cells")
		return
	var before := board.snapshot()
	var preview := board.preview("jiang", SWEEP, [3, 3])
	check(preview.ok and preview.cells.size() == 3 and preview.targets.size() == 2 and preview.total_damage == 8,
		"the sweep outlines all three cells and only the two enemies")
	check(not board.preview("jiang", SWEEP, [3, 2]).ok and board.snapshot() == before, "use an orthogonal direction to select the front row")
	check(board.use_skill("jiang", SWEEP, [3, 3]).ok and board.unit("ram").hp == 5 and board.unit("sweep").hp == 4
		and board.unit("tinglan").hp == 14 and board.state.objective.hp == 12, "sweep execution matches the preview without hitting allies or cargo")
