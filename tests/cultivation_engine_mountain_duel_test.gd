extends "res://tests/cultivation_engine_bridge_relay_test.gd"

const DUEL_MANIFEST := "res://games/shu_mountain_duel/game.json"
const BOOKSTALL_MANIFEST := "res://games/shu_bookstall_notes/game.json"


func _run() -> void:
	var loaded: Dictionary = LoaderScript.new().load_pack(DUEL_MANIFEST)
	check(loaded.ok, "the duel pack and authored board load")
	if loaded.ok:
		town = loaded.pack
		_play_duel(_escort_session())
		_test_import()
	print("CULTIVATION_ENGINE_MOUNTAIN_DUEL_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _play_duel(session: SparringSession) -> void:
	_rejected(session, session.select_action(SparringSession.DUEL_START), session.snapshot(), "dueling away from the mountain")
	_rejected(session, session.select_action(SparringSession.DUEL_PASS), session.snapshot(), "selecting the award directly")
	var mentor := session.select_action("talk_mentor")
	check(mentor.ok, "the original mentor event remains playable")
	for index in 4:
		check(session.continue_event().ok, "mentor line %d" % index)
	check(session.choose("return_to_practice").ok, "take the shorter lesson")
	for index in 3:
		check(session.continue_event().ok, "mentor response %d" % index)
	if not session.acknowledge_result().ok or not session.select_action("go_to_mountain").ok or not session.acknowledge_result().ok:
		check(false, "reach the normal mountain entry")
		return
	var start := session.snapshot()
	if not session.select_action(SparringSession.DUEL_START, "unresolved").ok:
		check(false, "start a duel from the mountain")
		return
	var battle := session.battle
	var opening: Dictionary = battle.snapshot()
	check(opening.objective.is_empty() and battle.round_limit() == 4 and opening.units.size() == 2,
		"only the two swordsmen occupy the duel board")
	check(start.slot == session.state.slot and not session.can_save() and not session.finish_sparring(start.run_id, "unresolved").ok,
		"starting or trying to settle early neither spends the hour nor exposes a save")
	var danger: Dictionary = battle.forecast_round()
	var flank: Dictionary = battle.forecast_round("jiang", "move", [4, 1])
	check(danger.damage.jiang == 6 and flank.ok and flank.damage.is_empty() and battle.snapshot() == opening,
		"the forecast shows an actual safe flank without changing the board")
	check(not battle.use_skill("jiang", "pierce", [4, 2]).ok and battle.snapshot() == opening,
		"untrained sword techniques stay unavailable")
	for index in 4:
		check(battle.use_skill("jiang", "guard", []).ok and battle.end_round().ok, "guard and wait in round %d" % (index + 1))
	check(battle.state.phase == "lost" and battle.state.outcome == "timeout" and battle.unit("jiang").hp == 4,
		"surviving the four rounds produces a timed-out loss")
	var closed: Dictionary = session.finish_sparring(start.run_id, "unresolved")
	check(closed.ok and closed.action_id == SparringSession.DUEL_CLOSE and closed.delta.slots == 1
		and closed.delta.stats.is_empty() and not session.state.flags.mountain_duel_won, "the timeout spends one hour with no reward")
	if not session.acknowledge_result().ok or not session.select_action("listening_rain", "train-for-duel").ok:
		check(false, "start the ordinary sword training")
		return
	check(session.finish_presentation(start.run_id, "train-for-duel").ok and session.acknowledge_result().ok,
		"finish studying the actual reach skill")
	var trained := session.snapshot()
	if not session.select_action(SparringSession.DUEL_START, "duel-win").ok:
		check(false, "the timed-out match can be retried")
		return
	battle = session.battle
	check("pierce" in battle.unit("jiang").skills and battle.use_skill("jiang", "pierce", [4, 2]).ok
		and battle.unit("tinglan").hp == 6, "the trained blade reaches two cells and deals its authored damage")
	check(battle.move_unit("jiang", [4, 1]).ok and battle.end_round().ok and battle.unit("jiang").hp == 16,
		"strike first, then step outside the enemy line")
	check(battle.move_unit("jiang", [3, 2]).ok and battle.use_skill("jiang", "strike", [4, 2]).ok
		and battle.state.phase == "won", "the trained opening and the flank lead to a real win")
	var result: Dictionary = session.finish_sparring(start.run_id, "duel-win")
	var won := session.snapshot()
	check(result.ok and result.delta.stats.sword == 6 and result.delta.slots == 1
		and won.stats.sword == trained.stats.sword + 6 and won.counts[SparringSession.DUEL_PASS] == 1
		and won.flags.mountain_duel_won, "victory gives the single authored reward and spends one hour")
	check(session.finish_sparring(start.run_id, "duel-win").duplicate and session.snapshot() == won,
		"a repeated settlement leaves the exact previously saved state")
	var forged := won.duplicate(true)
	forged.flags.mountain_duel_won = false
	_rejected(session, session.restore(forged), won, "clearing the victory flag while keeping the paid receipt")
	check(session.acknowledge_result().ok, "finish the victory result")
	_rejected(session, session.select_action(SparringSession.DUEL_START), session.snapshot(), "playing again after the one-time reward")


func _test_import() -> void:
	var loaded: Dictionary = LoaderScript.new().load_pack(BOOKSTALL_MANIFEST)
	var previous := SparringSession.new()
	if not loaded.ok or not previous.configure(loaded.pack).ok or not previous.start_new().ok:
		check(false, "the previous bookstall edition can start and save")
		return
	var before := previous.snapshot()
	var current := _escort_session()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/mountain-duel-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(store.save_session(previous).ok and store.load_session(current).ok, "continue from the latest same-origin predecessor")
	var extended := before.duplicate(true)
	extended.flags.mountain_duel_won = false
	check(current.snapshot() == extended, "the duel flag is the sole addition to the loaded snapshot")
	check(store.save_session(current).ok and store.load_session(previous).ok and previous.snapshot() == before,
		"writing a new-edition checkpoint leaves the predecessor exact")
	for id: String in [previous.pack.id, current.pack.id]:
		var directory := store.base_dir.path_join(id)
		DirAccess.remove_absolute(directory.path_join("checkpoint_0.json"))
		DirAccess.remove_absolute(directory)
	DirAccess.remove_absolute(store.base_dir)
