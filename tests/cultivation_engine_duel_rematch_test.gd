extends "res://tests/cultivation_engine_partner_opening_test.gd"

const Rematch := preload("res://addons/cultivation_mode/duel_rematch_session.gd")
const PreviousDuel := preload("res://addons/cultivation_mode/bridge_breathing_session.gd")


func _run() -> void:
	var loaded := PartnerLoader.new().load_pack(PartnerLoader.PARTNER_MANIFEST)
	check(loaded.ok, "the active chapter loads")
	if loaded.ok:
		for rooted: bool in [true, false]:
			_check_rematch(loaded.pack, rooted)
	print("CULTIVATION_ENGINE_DUEL_REMATCH_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _check_rematch(pack: Dictionary, rooted: bool) -> void:
	var old := PreviousDuel.new()
	var run := Rematch.new()
	old.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	run.swordbook_training = old.swordbook_training
	if not (old.configure(pack).ok and run.configure(pack).ok and _reach_mountain(old) and _win_duel(old)
			and old.select_action("return_to_corridor").ok and old.acknowledge_result().ok and _visit_late(old, false)
			and old.rest_to_dawn(old.state.run_id, old.state.revision).ok and old.acknowledge_result().ok
			and run.restore(old.snapshot()).ok):
		check(false, "resume the genuine earlier first win and first journey")
		return
	check(run.state.stats.sword == 6 and run.state.counts[SparringSession.DUEL_PASS] == 1,
		"the original first win awards six sword points once")
	if not (run.select_action(Lesson.OPEN_LESSON).ok and run.choose("choose_root" if rooted else "choose_stride").ok
			and run.continue_event().ok and run.acknowledge_result().ok and run.select_action("go_to_mountain").ok
			and run.acknowledge_result().ok and _train_sword(run, "returning_tide" if rooted else "listening_rain", 3 if rooted else 1)):
		check(false, "bring a real morning choice and newly learned form back to the sword terrace")
		return
	var before := run.snapshot()
	var offer := run.available_actions(true).filter(func(action: Dictionary) -> bool: return action.id == SparringSession.DUEL_START)
	check(offer.size() == 1 and offer[0].enabled and offer[0].duration == 1 and offer[0].forecast.stats.is_empty(),
		"the real rematch is enabled and previews one hour without a growth reward")
	check(run.select_action(SparringSession.DUEL_START, "repeat-duel").ok, "open the real rematch")
	var board := run.battle
	if board == null:
		return
	check(board.unit("tinglan").pos == [4, 1] and board.unit("jiang").guarded == rooted
		and board.remaining_move_range("jiang") == (3 if rooted else 4) and not board.unit("tinglan").guarded,
		"opponent moves to the upper lane and only Jiang gets the real morning stance")
	check(run.state.slot == before.slot and not run.can_save(), "the preview board cannot charge or save mid-fight")
	if rooted:
		check(_familiar_victory(board), "returning tide opens an extra move and wins the official rematch")
	else:
		check(board.move_unit("jiang", [2, 1]).ok and board.use_skill("jiang", "pierce", [4, 1]).ok
			and board.unit("tinglan").hp < 10 and board.abandon().ok,
			"the other practiced form reaches Tinglan in the new lane before a voluntary retreat")
	if board.state.phase == "player":
		return
	var result := run.finish_sparring(run.state.run_id, "repeat-duel")
	var settled := run.snapshot()
	check(result.ok and result.action_id == SparringSession.DUEL_CLOSE and result.delta.slots == 1
		and settled.stats == before.stats and settled.counts[SparringSession.DUEL_PASS] == 1
		and ("这回复试得胜" in result.message) == rooted, "each outcome settles exactly once with accurate wording")
	check(run.finish_sparring(run.state.run_id, "repeat-duel").get("duplicate", false) and run.snapshot() == settled,
		"repeated finish never recharges")
	check(old.restore(settled).ok and old.snapshot() == settled, "an older runtime reads the exact rematch checkpoint")
	check(run.acknowledge_result().ok and run.select_action(SparringSession.DUEL_START, "another-repeat").ok,
		"the once-only first win is preserved and rematches remain available")


func _train_sword(run: Rematch, action: String, times: int) -> bool:
	for _step in times:
		if not run.select_action(action).ok:
			return false
		var pending := run.pending_presentation()
		if not run.finish_presentation(pending.run_id, pending.operation_id).ok or not run.acknowledge_result().ok:
			return false
	return true


func _familiar_victory(board: SparringSession.Rules) -> bool:
	if not (board.move_unit("jiang", [4, 2]).ok and board.use_skill("jiang", "push", [4, 1]).ok
			and board.remaining_move_range("jiang") == 1 and board.move_unit("jiang", [3, 2]).ok and board.end_round().ok):
		return false
	return (board.move_unit("jiang", [4, 1]).ok and board.use_skill("jiang", "strike", [4, 0]).ok
		and board.end_round().ok and board.move_unit("jiang", [3, 1]).ok and board.use_skill("jiang", "strike", [3, 0]).ok
		and board.state.phase == "won" and board.unit("jiang").familiar_used)
