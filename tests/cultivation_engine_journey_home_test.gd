extends "res://tests/cultivation_engine_evening_tray_test.gd"

const Home := preload("res://addons/cultivation_mode/journey_home_session.gd")
const HOME_MANIFEST := "res://games/shu_journey_home/game.json"


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(HOME_MANIFEST)
	var predecessor := LoaderScript.new().load_pack(TRAY_MANIFEST)
	check(loaded.ok and predecessor.ok, "the two editions load with their real content")
	if loaded.ok and predecessor.ok:
		town = loaded.pack
		_bridge_home()
		_relay_home(true)
		_relay_home(false)
		_tray_home(predecessor.pack)
	print("CULTIVATION_ENGINE_JOURNEY_HOME_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _home_session() -> Home:
	var session := Home.new()
	session.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	check(session.configure(town).ok, "the real journey edition configures")
	return session


func _openings(session: Home) -> Array[Dictionary]:
	return session.available_actions().filter(func(action: Dictionary) -> bool: return action.id in Home.OPENINGS)


func _bridge_home() -> void:
	var session := _home_session()
	var initial := session.snapshot()
	check(_openings(session).is_empty() and session.journey_record().is_empty(), "the starting corridor has no premature ending")
	_rejected(session, session.select_action(Home.OPENINGS[0]), initial, "forcing an unresolved route")
	_rejected(session, session.select_action(Home.INSCRIBE), initial, "bypassing the authored conversation")
	if not _reach_mountain(session) or not _practice(session, "listening_rain"):
		check(false, "complete one real mountain practice")
		return
	check(session.select_action("return_to_corridor").ok and session.acknowledge_result().ok, "return to the street entrance from the mountain")
	_first_crossing(session, true)
	_leave_town(session)
	check(_openings(session).is_empty(), "the original report comes before the new record")
	check(session.select_action(SparringSession.REPORT_PASS).ok and session.acknowledge_result().ok, "present the original receipt to the mentor")
	if not _write_entry(session, Home.OPENINGS[0], Home.EVENTS[0]):
		return
	var record := session.journey_record()
	check(record.title == "石桥交割" and record.learned == PackedStringArray(["穿云剑"])
		and record.handling == "逐匾复核" and not record.brought_knot,
		"the bridge record shows the actual inspection and practice")
	check(session.select_action("go_to_mountain").ok and session.acknowledge_result().ok and _practice(session, "pine_wind")
		and session.journey_record() == record, "further cultivation leaves the recorded journey frozen")


func _relay_home(win: bool) -> void:
	var session := _home_session()
	_first_crossing(session)
	_leave_town(session)
	check(session.select_action(SparringSession.REPORT_CLOSE).ok and session.acknowledge_result().ok, "report the first withdrawal")
	check(_openings(session).is_empty() and session.journey_record().is_empty(), "the first withdrawal leaves the relay unresolved")
	if session.relay_status(int(session.state.day)) == "wait_day":
		check(session.select_action("rest_practice").ok and session.acknowledge_result().ok, "reach the next day's real opening")
	_town_ready(session)
	_at_post(session, "home-relay-post")
	if not session.select_action(SparringSession.RELAY_START, "home-relay").ok:
		check(false, "start the second crossing normally")
		return
	var battle := session.battle
	if win:
		check(battle.move_unit("tinglan", [4, 3]).ok and battle.use_skill("tinglan", "interrupt", [4, 2]).ok
			and battle.end_round().ok and battle.end_round().ok and battle.state.phase == "won", "settle the actual successful relay")
	else:
		check(battle.abandon().ok, "withdraw for a real freight handoff")
	check(session.finish_sparring(session.state.run_id, "home-relay").ok and session.acknowledge_result().ok,
		"the relay settlement returns to the existing town or freight outcome")
	_leave_town(session)
	check(_openings(session).is_empty(), "relay reporting also comes first")
	var report := SparringSession.RELAY_REPORT_PASS if win else SparringSession.RELAY_REPORT_CLOSE
	check(session.select_action(report).ok and session.acknowledge_result().ok, "report the real result of the second trip")
	var index := 1 if win else 2
	if not _write_entry(session, Home.OPENINGS[index], Home.EVENTS[index]):
		return
	var record := session.journey_record()
	check(record.title == ("隔日补运" if win else "官道转递")
		and ("隔日重走" in record.summary if win else "签收仍待回报" in record.summary),
		"the two relay endings distinguish a delivery from a freight transfer")


func _tray_home(previous_pack: Dictionary) -> void:
	var previous := Tray.new()
	check(previous.configure(previous_pack).ok, "the previous edition can play the late commission")
	for _slot in 3:
		check(previous.select_action("rest_practice").ok and previous.acknowledge_result().ok, "reach an actual late arrival")
	_town_ready(previous)
	_at_apprentice(previous)
	check(_interact(previous, "su_ahe", "home-tray-offer").action_id == Tray.OPEN_TRAY
		and previous.choose("take_empty_tray").ok and previous.continue_event().ok and previous.acknowledge_result().ok,
		"take the actual tray from Su Ahe")
	check(_move_to_luo(previous) and _interact(previous, "luo_songnian", "home-tray-handoff").ok
		and previous.choose("learn_tray_knot").ok and previous.continue_event().ok and previous.continue_event().ok
		and previous.acknowledge_result().ok, "return the tray and actually learn the knot")
	_leave_town(previous)
	var old := previous.snapshot()
	var session := _home_session()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/journey-home-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(store.save_session(previous).ok and store.load_session(session).ok, "continue a true completed tray route from the previous build")
	var expected := old.duplicate(true)
	expected.flags.journey_home_recorded = false
	check(session.snapshot() == expected, "migration preserves the whole run and adds one flag")
	if not _write_entry(session, Home.OPENINGS[3], Home.EVENTS[3]):
		return
	var record := session.journey_record()
	check(record.title == "街西还匾" and record.brought_knot and record.handling.is_empty()
		and "午时验货已经错过" in record.summary and old.slot == record.time.slot,
		"the actual late route and learned knot remain distinct from the original delivery")
	var saved := session.snapshot()
	check(store.save_session(session).ok and store.load_session(session).ok and session.snapshot() == saved
		and session.journey_record() == record, "the exact recorded journey survives its own checkpoint")
	check(store.load_session(previous).ok and previous.snapshot() == old, "the old chapter keeps its original checkpoint")
	var forged := saved.duplicate(true)
	forged.flags.journey_home_recorded = false
	var rejected := session.restore(JSON.parse_string(JSON.stringify(forged)))
	check(not rejected.ok and "归廊记行" in rejected.reason, "a recorded journey cannot be hidden by resetting its flag")
	check(session.start_new().ok and session.journey_record().is_empty() and _openings(session).is_empty(), "new run clears the record and the available closing")
	for id: String in [previous.pack.id, session.pack.id]:
		var directory := store.base_dir.path_join(id)
		DirAccess.remove_absolute(directory.path_join("checkpoint_0.json"))
		DirAccess.remove_absolute(directory)
	DirAccess.remove_absolute(store.base_dir)


func _write_entry(session: Home, opening: String, event_id: String) -> bool:
	var options := _openings(session)
	check(options.size() == 1 and options[0].id == opening and options[0].enabled, "only the actual journey ending is offered")
	var before := session.snapshot()
	if not session.select_action(opening).ok:
		check(false, "open the authored mentor response")
		return false
	check(session.event_view().event_id == event_id and not session.can_save(), "the real response fits the route and holds the dialogue boundary")
	check(session.choose("journey_later").ok and session.continue_event().ok and session.acknowledge_result().ok
		and not session.state.flags.journey_home_recorded and session.state.slot == before.slot,
		"postponing costs no time and leaves the moment available")
	if not session.select_action(opening).ok:
		check(false, "restart the actual record after deferring")
		return false
	var entry := session.choose("write_journey_entry", "inscribe")
	check(entry.ok and entry.action_id == Home.INSCRIBE and entry.delta.slots == 0
		and entry.delta.stats.is_empty() and session.state.stats == before.stats, "this single choice writes the result without charging")
	check(session.choose("write_journey_entry", "inscribe").duplicate, "a repeated request returns the original record")
	check(session.continue_event().ok and session.acknowledge_result().ok
		and _openings(session).is_empty() and not session.journey_record().is_empty(), "the recorded moment returns to regular play")
	_rejected(session, session.select_action(opening), session.snapshot(), "reopening a completed record")
	return true
