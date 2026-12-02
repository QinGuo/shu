extends "res://tests/cultivation_engine_bridge_escort_test.gd"

const RelayStore = preload("res://addons/cultivation_mode/bridge_relay_save_store.gd")
const RELAY_MANIFEST := "res://games/shu_bridge_relay/game.json"


func _run() -> void:
	var loaded: Dictionary = LoaderScript.new().load_pack(RELAY_MANIFEST)
	check(loaded.ok, "the relay chapter loads: " + str(loaded.get("errors", [])))
	if loaded.ok:
		town = loaded.pack
		_test_retry(true)
		_test_retry(false)
		_test_import()
	_finish()


func _first_crossing(session: SparringSession, win: bool = false) -> void:
	_town_ready(session)
	_at_apprentice(session)
	check(_interact(session, "su_ahe", "relay-inspection").ok and session.choose("review_baskets").ok
			and session.continue_event().ok and session.acknowledge_result().ok, "the original inspection remains playable")
	check(_move(session, [1010, 560]).ok and _move(session, [940, 599]).ok
			and _interact(session, "bridge_post", "relay-first-post").ok, "approach the normal dispatch board")
	check(session.select_action(SparringSession.ESCORT_START, "relay-first").ok, "start the first attempt through the post")
	if win:
		check(session.battle.move_unit("jiang", [3, 2]).ok and session.battle.end_round().ok and session.battle.end_round().ok
			and session.battle.snapshot().phase == "won", "the original crossing can be won")
	else:
		check(session.battle.abandon().ok, "withdraw on the first attempt")
	var id := SparringSession.ESCORT_PASS if win else SparringSession.ESCORT_CLOSE
	check(session.finish_sparring(session.state.run_id, "relay-first").get("action_id") == id
		and session.acknowledge_result().ok, "the first outcome settles independently")


func _leave_town(session: SparringSession) -> void:
	check(_move(session, [160, 560]).ok and _move(session, [160, 260]).ok, "walk to the normal town exit")
	check(_interact(session, "mountain_exit", "").ok and session.acknowledge_result().ok, "return to the corridor through the usual exit")


func _at_post(session: SparringSession, operation: String) -> void:
	check(_move(session, [940, 599]).ok and _interact(session, "bridge_post", operation).ok, "read the actual dispatch post")


func _test_retry(win: bool) -> void:
	var session := _escort_session()
	_first_crossing(session)
	check(session.relay_status(session.state.day) == "before_report" and session.relay_day() == 2, "the first retreat writes the next possible day")
	_at_post(session, "needs-report")
	var before := session.snapshot()
	_rejected(session, session.select_action(SparringSession.RELAY_START), before, "the next attempt without a report")
	check(session.acknowledge_result().ok, "close the post notice")
	_leave_town(session)
	check(session.select_action(SparringSession.REPORT_CLOSE).ok and session.acknowledge_result().ok, "report the retreat at the corridor")
	check(session.relay_status(1) == "wait_day" and session.relay_status(2) == "ready", "the same receipt gives a clear departure day")
	_town_ready(session)
	_at_post(session, "too-early")
	before = session.snapshot()
	_rejected(session, session.select_action(SparringSession.RELAY_START), before, "departing on day one even after reporting")
	check(session.acknowledge_result().ok, "close the early notice")
	_leave_town(session)
	check(session.state.day == 2 and session.state.slot == 0, "ordinary travel crosses the day boundary")
	_town_ready(session)
	_at_post(session, "relay-ready")
	before = session.snapshot()
	_rejected(session, session.select_action(SparringSession.RELAY_PASS), before, "direct settlement outside the board")
	check(session.select_action(SparringSession.RELAY_START, "relay-operation").ok, "the second date permits departure through the post")
	var battle := session.battle
	check(battle.snapshot().objective.hp == 8 and battle.unit("tinglan").pos == [3, 3], "the retry uses a lighter basket and a different starting position")
	check(not session.can_save(), "an unresolved encounter is not a checkpoint")
	if win:
		check(battle.move_unit("tinglan", [4, 3]).ok and battle.use_skill("tinglan", "interrupt", [4, 2]).ok, "Tinglan can step forward and stop the first attack")
		check(battle.end_round().ok and battle.snapshot().objective.hp == 8 and battle.end_round().ok and battle.snapshot().phase == "won",
			"the different tactic preserves the light basket")
	else:
		check(battle.abandon().ok, "the player can withdraw all the way to the freight house outcome")
	var id := SparringSession.RELAY_PASS if win else SparringSession.RELAY_CLOSE
	var receipt := session.finish_sparring(before.run_id, "relay-operation")
	var settled := session.snapshot()
	check(receipt.get("action_id") == id and receipt.delta.slots == 1 and settled.exploration == before.exploration, "one hour settles the relay in the same place")
	check(settled.flags.escort_resolved and not settled.flags.escort_delivered and settled.flags.escort_relay_delivered == win,
		"the first retreat remains visible alongside the second outcome")
	check(session.finish_sparring(before.run_id, "relay-operation").get("duplicate", false) and session.snapshot() == settled,
		"the result cannot be charged or written twice")
	var restored := _escort_session()
	check(restored.restore(settled).ok, "save validation accepts the completed retry")
	var forged := settled.duplicate(true)
	forged.flags.escort_relay_reported = true
	_rejected(restored, restored.restore(forged), settled, "a retry report flag without a matching receipt")
	check(restored.acknowledge_result().ok, "clear the retry receipt")
	_at_post(restored, "finished-post")
	_rejected(restored, restored.select_action(SparringSession.RELAY_START), restored.snapshot(), "starting a third crossing")
	check(restored.acknowledge_result().ok, "clear the final post reading")
	_leave_town(restored)
	var report := SparringSession.RELAY_REPORT_PASS if win else SparringSession.RELAY_REPORT_CLOSE
	check(restored.select_action(report).get("delta", {}).get("slots") == 0 and restored.state.flags.escort_relay_reported,
		"the correct second outcome can be recorded for free")
	check(restored.acknowledge_result().ok and restored.select_action("rest_practice").ok, "cultivation continues after the relay")


func _test_import() -> void:
	var previous: Dictionary = LoaderScript.new().load_pack(BRIDGE_MANIFEST)
	var original := SparringSession.new()
	check(previous.ok and original.configure(previous.pack).ok, "the prior live chapter is loadable separately")
	_first_crossing(original)
	var old := original.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/bridge-relay-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(store.save_session(original).ok, "write a real original checkpoint")
	var imported := _escort_session()
	check(store.has_save(imported.pack) and store.load_session(imported).ok, "the new chapter offers Continue from the old checkpoint")
	var extended := old.duplicate(true)
	extended.flags.merge({"escort_relay_resolved": false, "escort_relay_delivered": false, "escort_relay_reported": false})
	check(imported.snapshot() == extended and imported.relay_day() == 2, "migration adds only the three new flags")
	check(imported.select_action("read_bridge_post").get("ok") == false, "migration cannot bypass a walked interaction")
	check(store.save_session(imported).ok, "write an independent checkpoint for the new chapter")
	check(imported.commit_walk_position("shanxia_town", [840, 560], imported.state.run_id, imported.state.revision).ok
		and store.save_session(imported).ok, "save newer progress separately")
	var new_snapshot := imported.snapshot()
	check(store.load_session(original).ok and original.snapshot() == old, "the previous build still sees the unchanged older save")
	check(store.load_session(imported).ok and imported.snapshot() == new_snapshot, "the new checkpoint takes precedence")
	for pack: Dictionary in [original.pack, imported.pack]:
		var folder := store.base_dir.path_join(pack.id)
		for index: int in range(2):
			var path := folder.path_join("checkpoint_%d.json" % index)
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
		DirAccess.remove_absolute(folder)
	DirAccess.remove_absolute(store.base_dir)
	var early_success := _escort_session()
	_first_crossing(early_success, true)
	check(early_success.relay_status(3).is_empty(), "a completed original delivery never offers a redundant retry")


func _finish() -> void:
	print("CULTIVATION_ENGINE_BRIDGE_RELAY_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
