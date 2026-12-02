extends "res://tests/cultivation_engine_bridge_breathing_test.gd"

const Escort := preload("res://scripts/formation_skirmish/bridge_formation_session.gd")
const Earlier := preload("res://addons/cultivation_mode/duel_rematch_session.gd")
const BridgeTrial := preload("res://scripts/formation_skirmish/bridge_formation_trial_view.gd")
const BOARD := SparringSession.ESCORT_START
const OP := "hex-escort"


func _run() -> void:
	var loaded := PackLoader.new().load_pack(PackLoader.PARTNER_MANIFEST)
	check(loaded.ok, "the shared chapter still loads")
	if loaded.ok:
		_hold(loaded.pack)
		_lose(loaded.pack)
		_withdraw(loaded.pack)
		_trained_crossing(loaded.pack)
		_cover_lesson(loaded.pack)
		_guard_order(loaded.pack)
		_returning_tide_opening(loaded.pack)
	print("CULTIVATION_ENGINE_BRIDGE_FORMATION: %d checks, %d failures" % [checks, failures])
	quit(int(failures > 0))


func _runner(pack: Dictionary, paid: bool) -> Escort:
	var run := Escort.new()
	run.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if not (run.configure(pack).ok and run.select_action("talk_mentor").ok):
		check(false, "configure the chapter and talk to Ye")
		return null
	for _line in 4:
		check(run.continue_event().ok, "advance the original mentor dialogue")
	check(run.choose("take_lesson" if paid else "return_to_practice").ok, "select the actual study branch")
	for _line in 3:
		check(run.continue_event().ok, "close the original mentor dialogue")
	check(run.acknowledge_result().ok, "acknowledge practice before leaving")
	return run


func _hold(pack: Dictionary) -> void:
	var run := _runner(pack, true)
	if run == null or not _enter_first_crossing(run, OP):
		check(false, "real bridge dispatch after paid lesson")
		return
	var board := run.bridge_formation
	var active := run.snapshot()
	check(board != null and run.battle == null and active.phase == SparringSession.PHASE, "only the new rules own the first escort")
	check(not board.knows_returning_tide() and not board.choose_returning_tide(true), "unlearned sword form is unavailable")
	check(board.units[4].cell == Vector2i(2, 2) and board.units[0].opening_guard and board.tick == 0, "reviewed basket and learned guard reach the board")
	check(not board.deploy(0, Vector2i(2, 2)) and not board.deploy(0, Vector2i(3, 1)) and not board.deploy(0, Vector2i(4, 2)),
		"cargo, stone rails and enemy hexes reject deployment")
	var starting: Array[Vector2i] = [board.units[0].cell, board.units[1].cell]
	var invalid: Array[Vector2i] = [Vector2i.ZERO, board.units[4].cell]
	var swapped: Array[Vector2i] = [starting[1], starting[0]]
	check(not board.deploy_lineup(invalid) and board.units[0].cell == starting[0],
		"a recorded lineup with an obstructed second tile moves neither disciple")
	check(board.deploy_lineup(swapped) and board.units[0].cell == starting[1] and board.units[1].cell == starting[0]
		and board.deploy_lineup(starting), "applying two recorded tiles can swap the disciples and restore the opening")
	_rejected(run, run.finish_sparring(active.run_id, OP), active, "early settlement")
	_rejected(run, run.finish_sparring("obsolete", OP), active, "obsolete run")
	_rejected(run, run.finish_sparring(active.run_id, "obsolete"), active, "obsolete operation")
	_rejected(run, run.restore(active), active, "restore during live skirmish")
	check(not run.can_save(), "live formation is outside the save boundary")
	var opening := board.opening_forecast()
	var first_hit: Dictionary = opening[0].actions[1]
	check(first_hit.damage == 1 and first_hit.guarded == 3 and board.guarded_damage == 0 and run.snapshot() == active,
		"forecast knows the actual guard but neither spends it nor touches the campaign")
	var actual := board.advance()
	check(first_hit in actual and board.opening_forecast().is_empty(), "the timed fight uses the same marked hit and closes planning")
	check(board.units[0].hp == 15 and board.guarded_damage == 3 and not board.deploy(0, Vector2i(0, 0)),
		"the actual first hit loses three damage and deployment locks")
	check(not board.deploy_lineup(swapped), "a rehearsed lineup cannot apply to an active fight")
	_play_out(board)
	var pass_receipt := _settle_once(run, active, SparringSession.ESCORT_PASS, "victory", 12)
	check(pass_receipt.get("message", "").contains("首拍调息挡下 3 点"), "settlement reports the learned effect it actually used")
	if not run.acknowledge_result().ok:
		check(false, "return to the street")
		return
	_leave_town(run)
	check(run.select_action(SparringSession.REPORT_PASS).ok and run.acknowledge_result().ok, "original mentor accepts the actual delivery")
	var old := Earlier.new()
	old.swordbook_training = run.swordbook_training
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/hex-bridge-%d" % OS.get_process_id()
	var stored := run.snapshot()
	check(old.configure(pack).ok and store.save_session(run).ok and store.load_session(old).ok and old.snapshot() == stored,
		"files written by new rules reload through the earlier chapter")
	check(store.load_session(run).ok and run.snapshot() == stored and run.state.flags.escort_reported,
		"the new session can read its finished report with the same clock and journal")
	_rehearse_without_review(board, run)


func _rehearse_without_review(board: Escort.BridgeFormation, run: Escort) -> void:
	var view := BridgeTrial.new()
	var positions: Array[Vector2i] = []
	view.setup_trial(board, null, positions, "", "", "")
	root.add_child(view)
	var before := run.snapshot()
	view._advance_or_reset()
	for _beat in Escort.BridgeFormation.HOLD_BEATS:
		if not view._running:
			break
		view._play_tick()
	check(view._battle.tick > 0 and not view._battle.outcome.is_empty() and not view._running
		and view._review_rows.is_empty(),
		"the original free rehearsal without replay enabled advances and reaches its result")
	check(run.snapshot() == before, "playing the free rehearsal leaves the formal report and clock untouched")
	view.free()


func _lose(pack: Dictionary) -> void:
	var run := _runner(pack, false)
	if run == null or not _enter_first_crossing(run, OP):
		check(false, "real bridge dispatch without the lesson")
		return
	var active := run.snapshot()
	var board := run.bridge_formation
	check(board.deploy(0, Vector2i(0, 0)) and board.deploy(1, Vector2i(1, 0)), "leave a path to the basket by deploying in the far corner")
	_play_out(board)
	_settle_once(run, active, SparringSession.ESCORT_CLOSE, "defeat", 0)
	check(run.acknowledge_result().ok, "return to the street after a loss")
	_leave_town(run)
	check(run.select_action(SparringSession.REPORT_CLOSE).ok and run.acknowledge_result().ok
		and run.relay_status(1) == "wait_day", "the first loss unlocks the original report and next-day relay")


func _withdraw(pack: Dictionary) -> void:
	var run := _runner(pack, false)
	if run == null or not _enter_first_crossing(run, OP):
		check(false, "real dispatch before withdrawal")
		return
	var active := run.snapshot()
	var board := run.bridge_formation
	board.abandon()
	check(board.tick == 0 and board.advance().is_empty(), "withdrawal leaves the state at its latest tick")
	_settle_once(run, active, SparringSession.ESCORT_CLOSE, "abandoned", 12)


func _trained_crossing(pack: Dictionary) -> void:
	var run := _runner(pack, true)
	if run == null or not (run.select_action("go_to_mountain").ok and run.acknowledge_result().ok
			and run.select_action("listening_rain").ok):
		check(false, "reach back mountain and begin the real sword practice")
		return
	var pending := run.pending_presentation()
	if not (run.finish_presentation(pending.run_id, pending.operation_id).ok and run.acknowledge_result().ok
			and run.select_action("return_to_corridor").ok and run.acknowledge_result().ok):
		check(false, "complete actual practice before going to town")
		return
	_town_ready(run)
	_find_clues(run)
	_at_apprentice(run)
	if not (_interact(run, "su_ahe", "hex-inspect").ok and run.choose("sort_baskets").ok
			and run.continue_event().ok and run.acknowledge_result().ok
			and _move(run, [1010, 560]).ok and _move(run, [940, 599]).ok
			and _interact(run, "bridge_post", "hex-post").ok and run.select_action(BOARD, OP).ok):
		check(false, "the trained and sheltered route reaches dispatch: " + run.last_error)
		return
	var active := run.snapshot()
	var board := run.bridge_formation
	check(board.units[4].cell == Vector2i(1, 2) and Vector2i(2, 2) in board.obstacles
		and board.units[0].pierce and board.units[0].opening_guard, "training and inspection use their own actual results")
	var placed := board.trial_copy([Vector2i(2, 3), Vector2i(1, 0)])
	var from_bank: Array[Dictionary] = placed.opening_forecast()
	check(from_bank[1].after == 12 and from_bank[1].actions[0].type == "move"
		and from_bank[1].actions[0].to == Vector2i(2, 3) and board.units[4].hp == 12,
		"the basket behind the real rail gets a detour on beat two")
	check(not board._in_reach(board.units[0], Vector2i(1, 2), Vector2i(3, 2)), "the real stone rail blocks a straight sword line")
	_play_out(board)
	var receipt := _settle_once(run, active, SparringSession.ESCORT_PASS, "victory", 12)
	check(board.pierce_uses > 0 and receipt.get("message", "").contains("穿云剑出手"), "two-hex attack is used and recorded")


func _play_out(board: Escort.BridgeFormation) -> void:
	for _beat in Escort.BridgeFormation.HOLD_BEATS:
		if not board.outcome.is_empty():
			break
		board.advance()


func _cover_lesson(pack: Dictionary) -> void:
	var run := _runner(pack, false)
	if run == null or not (run.select_action("go_to_mountain").ok and run.acknowledge_result().ok
			and run.select_action("open_companion_drills").ok and run.choose("drill_cover").ok
			and run.continue_event().ok and run.acknowledge_result().ok
			and run.select_action("return_to_corridor").ok and run.acknowledge_result().ok
			and _enter_first_crossing(run, OP)):
		check(false, "learn escort cover from Tinglan and actually dispatch")
		return
	var board := run.bridge_formation
	check(board.units[1].cover and board.deploy(0, Vector2i(0, 0)) and board.deploy(1, Vector2i(1, 0)),
		"take the actual lesson to the same previously losing deployment")
	var active := run.snapshot()
	_play_out(board)
	var receipt := _settle_once(run, active, SparringSession.ESCORT_PASS, "victory", 3)
	var facts: Dictionary = receipt.get(Reflection.FACTS, {})
	check(facts.get("cover_known") == true and facts.get("cover_uses") == 1 and facts.get("absorbed") == 3,
		"Tinglan's adjacent intervention saves three durability and is recorded")
	check(run.acknowledge_result().ok and run.restore(run.snapshot()).ok, "automatic cover facts remain safe to save")


func _guard_order(pack: Dictionary) -> void:
	var run := _runner(pack, true)
	if run == null or not _enter_first_crossing(run, OP):
		check(false, "reach the real bridge with a mid-bridge basket")
		return
	var board := run.bridge_formation
	var active := run.snapshot()
	check(board.deploy(0, Vector2i(3, 2)) and board.units[1].cell == Vector2i(3, 4),
		"reach the comparison deployment through actual board coordinates")
	var placement: Array[Vector2i] = [board.units[0].cell, board.units[1].cell]
	var hunt := board.trial_copy(placement) as Escort.BridgeFormation
	_play_out(hunt)
	check(not hunt.basket_guard and hunt.outcome == "胜" and hunt.units[4].hp == 6,
		"the same opening on the default attack order finishes at six durability")
	check(board.set_basket_guard(true), "guard order is available in deployment")
	var planning := board.opening_forecast()
	var step: Dictionary = planning[0].actions[0]
	check(step.index == 1 and step.type == "move" and step.approach_basket and step.to == Vector2i(2, 3)
		and board.tick == 0 and board.units[1].cell == placement[1] and run.snapshot() == active,
		"forecast shows an actual nearby guard position without moving the current board")
	check(step in board.advance() and board.units[1].cell == step.to
		and not board.set_basket_guard(false), "battle performs the previewed move and locks the order")
	var held := false
	while board.outcome.is_empty():
		for event: Dictionary in board.advance():
			held = held or (event.type == "hold" and event.adjacent)
	check(held and board.outcome == "胜" and board.units[4].hp == 12 and board.tick == 5,
		"leaving the same ally beside the cargo preserves the full basket")
	var receipt := _settle_once(run, active, SparringSession.ESCORT_PASS, "victory", 12)
	check(str(receipt.get("message", "")).contains("听岚按守篓布阵"), "the original paid receipt records the selected battle order")


func _returning_tide_opening(pack: Dictionary) -> void:
	var run := _runner(pack, true)
	if run == null or not (run.select_action("go_to_mountain").ok and run.acknowledge_result().ok
			and run.select_action("returning_tide").ok):
		check(false, "begin real returning tide sword practice")
		return
	var pending := run.pending_presentation()
	if not (run.finish_presentation(pending.run_id, pending.operation_id).ok and run.acknowledge_result().ok
			and run.select_action("return_to_corridor").ok and run.acknowledge_result().ok
			and _enter_first_crossing(run, OP)):
		check(false, "complete practice and reach the actual crossing: " + run.last_error)
		return
	var board := run.bridge_formation
	var active := run.snapshot()
	var placement: Array[Vector2i] = [Vector2i(3, 2), Vector2i(3, 4)]
	check(board.knows_returning_tide() and not board.returning_tide_selected and board.deploy(0, placement[0]),
		"practice unlocks a choice and keeps the regular opening selected")
	var regular := board.trial_copy(placement) as Escort.BridgeFormation
	_play_out(regular)
	check(regular.units[4].hp == 6 and regular.returning_tide_report().is_empty(), "regular opening wears the same basket")
	check(board.choose_returning_tide(true), "select the form before the start")
	var lane := board.opening_forecast()
	var hit: Dictionary = lane[0].actions[0]
	check(hit.effect == "push" and hit.damage == 2 and hit.push.steps == 2 and hit.push.landing == Vector2i(6, 2)
		and "拦桥" in lane[0].stopped and board.returning_tide_hit.is_empty() and run.snapshot() == active,
		"forecast simulates the real shove and interruption without spending a turn or altering the chapter")
	var blocked := board.trial_copy([Vector2i(1, 3), Vector2i(2, 4)]) as Escort.BridgeFormation
	_play_out(blocked)
	check(blocked.returning_tide_hit.get("push", {}).get("steps") == 0 and blocked.returning_tide_report().contains("石栏挡路"),
		"the same sword observes the actual rail")
	check(hit in board.advance() and board.units[2].cell == Vector2i(6, 2) and not board.choose_returning_tide(false),
		"the live shove matches the forecast and the opening is locked")
	_play_out(board)
	check(board.outcome == "胜" and board.tick == 5 and board.units[4].hp == 12 and board.settlement().skill_uses.jiang.push == 1,
		"this opening keeps the complete basket and records one sword use")
	var receipt := _settle_once(run, active, SparringSession.ESCORT_PASS, "victory", 12)
	check(receipt.get("message", "").contains("回澜剑命中 2 点，击退 2 格"), "the paid receipt states the actual effect")


func _settle_once(run: Escort, active: Dictionary, expected_action: String, reason: String, basket_hp: int) -> Dictionary:
	var receipt := run.finish_sparring(active.run_id, OP)
	var facts: Dictionary = receipt.get(Reflection.FACTS, {})
	check(receipt.get("action_id") == expected_action and receipt.get("delta", {}).get("slots") == 1
		and facts.get("outcome") == reason and facts.get("basket_hp") == basket_hp,
		"settle the actual objective result exactly once: " + reason)
	var completed := run.snapshot()
	check(completed.scene == "shanxia_town" and completed.exploration == active.exploration and run.bridge_formation == null,
		"return to the exact position at the dispatch post")
	var duplicate := run.finish_sparring(active.run_id, OP)
	check(duplicate.get("duplicate", false) and completed == run.snapshot(),
		"a repeat cannot spend another hour or append another receipt")
	return receipt
