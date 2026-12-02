extends "res://tests/cultivation_engine_bridge_relay_test.gd"

const FOLLOWUP_MANIFEST := "res://games/shu_delivery_followup/game.json"
const DUEL_MANIFEST := "res://games/shu_mountain_duel/game.json"


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(FOLLOWUP_MANIFEST)
	check(loaded.ok, "the handoff chapter loads: " + str(loaded.get("errors", [])))
	if loaded.ok:
		town = loaded.pack
		_read_early_delivery()
		_read_after_retry(false)
		_read_after_retry(true)
		_check_import()
		_check_invalid_content()
	print("CULTIVATION_ENGINE_DELIVERY_FOLLOWUP_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _read_early_delivery() -> void:
	var session := _escort_session()
	_first_crossing(session, true)
	var before := session.snapshot()
	_rejected(session, _interact(session, "su_ahe", ""), before, "opening the return slip from the dispatch post")
	_rejected(session, session.select_action("open_bridge_handoff"), before, "calling the visit from a menu")
	_at_apprentice(session)
	var opened := _interact(session, "su_ahe", "first-view")
	check(opened.get("action_id") == "open_bridge_handoff" and "对岸验签" in str(opened.get("message", ""))
		and session.state.slot == before.slot and session.state.stats == before.stats,
		"the proven bridge delivery gives the signed slip free of charge")
	check(session.choose("leave_handoff").ok and session.continue_event().ok and session.acknowledge_result().ok,
		"leaving the records preserves a free route out of the visit")
	check(not session.state.flags.handoff_copied and session.state.slot == before.slot, "leaving does not consume the study")
	check(_interact(session, "su_ahe", "copy-view").ok and session.choose("copy_handoff", "copy-once").ok
		and session.continue_event().ok, "walking up again permits paid copying")
	var copied := session.snapshot()
	check(copied.flags.handoff_copied and copied.stats.understanding == before.stats.understanding + 2
		and copied.slot == before.slot + 1 and copied.counts.copy_handoff_receipt == 1, "the copy spends one hour and adds two insight")
	var restored := _escort_session()
	check(restored.restore(copied).ok and restored.snapshot() == copied and restored.acknowledge_result().ok,
		"load reconstructs the exact record and copy receipt")
	_rejected(restored, restored.restore(_without_copy_flag(copied)), restored.snapshot(), "clearing the copy flag while keeping the reward")
	check(_interact(restored, "su_ahe", "reread").ok and restored.event_view().event_id == "bridge_handoff_receipt",
		"the same return slip is still readable")
	_rejected(restored, restored.choose("copy_handoff"), restored.snapshot(), "copying the receipt a second time")


func _read_after_retry(delivered: bool) -> void:
	var session := _escort_session()
	_first_crossing(session)
	_at_apprentice(session)
	var pending := _interact(session, "su_ahe", "pending-slip")
	check(pending.get("action_id") == "read_escort_hold" and "签收处空着" in str(pending.get("message", ""))
		and session.state.phase == "result", "a setback leaves a pending entry with no study choice")
	check(session.acknowledge_result().ok, "return from the pending entry")
	_leave_town(session)
	check(session.select_action(SparringSession.REPORT_CLOSE).ok and session.acknowledge_result().ok
		and session.select_action("rest_practice").ok and session.acknowledge_result().ok, "report and let the agreed day arrive")
	_town_ready(session)
	_at_post(session, "relay-visit")
	if not session.select_action(SparringSession.RELAY_START, "relay-attempt").ok:
		check(false, "the healthy relay still starts after reading the pending entry")
		return
	var board := session.battle
	if delivered:
		check(board.move_unit("tinglan", [4, 3]).ok and board.use_skill("tinglan", "interrupt", [4, 2]).ok
			and board.end_round().ok and board.end_round().ok and board.state.phase == "won", "the relay delivers on the bridge")
	else:
		check(board.abandon().ok, "the next attempt can be handed to the freight house")
	check(session.finish_sparring(session.state.run_id, "relay-attempt").ok and session.acknowledge_result().ok,
		"the existing host settles the relay")
	_at_apprentice(session)
	var receipt := _interact(session, "su_ahe", "new-slip")
	var action_id := "open_relay_handoff" if delivered else "open_road_handoff"
	var record := "对岸验签" if delivered else "暂空"
	check(receipt.get("action_id") == action_id and record in str(receipt.get("message", "")),
		"the pending record is replaced by the actual new handoff")
	check(session.choose("copy_handoff", "learn-from-relay").ok and session.continue_event().ok
		and session.state.flags.handoff_copied, "both final routes allow one study")
	var restored := _escort_session()
	check(restored.restore(session.snapshot()).ok and restored.snapshot() == session.snapshot(),
		"the pending and later followup receipts coexist in a valid saved history")


func _check_import() -> void:
	var old_pack := LoaderScript.new().load_pack(DUEL_MANIFEST)
	var previous := SparringSession.new()
	if not old_pack.ok or not previous.configure(old_pack.pack).ok:
		check(false, "the duel predecessor loads")
		return
	_first_crossing(previous, true)
	var old := previous.snapshot()
	var current := _escort_session()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/handoff-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(store.save_session(previous).ok and store.load_session(current).ok, "continue the previous completed crossing")
	var extended := old.duplicate(true)
	extended.flags.handoff_copied = false
	check(current.snapshot() == extended, "the study flag is the only added field")
	check(store.save_session(current).ok and store.load_session(previous).ok and previous.snapshot() == old,
		"new save writes preserve the previous edition")
	for id: String in [previous.pack.id, current.pack.id]:
		var directory := store.base_dir.path_join(id)
		DirAccess.remove_absolute(directory.path_join("checkpoint_0.json"))
		DirAccess.remove_absolute(directory)
	DirAccess.remove_absolute(store.base_dir)


func _check_invalid_content() -> void:
	var bad := town.duplicate(true)
	bad.actions.open_bridge_handoff.duration = 1
	check(not LoaderScript.new().validate(bad).is_empty(), "a paid action cannot be inserted as a free visit")
	bad = town.duplicate(true)
	bad.actions.open_bridge_handoff.conditions.flags["unknown_handoff"] = true
	check(not LoaderScript.new().validate(bad).is_empty(), "undeclared visit conditions are rejected")


func _without_copy_flag(snapshot: Dictionary) -> Dictionary:
	var altered := snapshot.duplicate(true)
	altered.flags.handoff_copied = false
	return altered
