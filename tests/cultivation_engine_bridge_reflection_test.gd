extends "res://tests/cultivation_engine_journey_home_test.gd"

const Reflection := preload("res://addons/cultivation_mode/bridge_reflection_session.gd")
const Cover := preload("res://addons/cultivation_mode/escort_cover_session.gd")
const REFLECTION_MANIFEST := "res://games/shu_bridge_reflection/game.json"


func _run() -> void:
	var latest := LoaderScript.new().load_pack(REFLECTION_MANIFEST)
	var previous := LoaderScript.new().load_pack(RelayStore.COVER_MANIFEST)
	check(latest.ok and previous.ok, "the new and previous editions load")
	if latest.ok and previous.ok:
		town = latest.pack
		_test_actual_cover_and_swap()
		_test_two_crossings()
		_test_old_completed_run(previous.pack)
	print("CULTIVATION_ENGINE_BRIDGE_REFLECTION_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _reflection_session() -> Reflection:
	var session := Reflection.new()
	session.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	check(session.configure(town).ok, "the reflection edition configures")
	return session


func _train(session: Home, lessons: Array[String]) -> bool:
	if not _reach_mountain(session):
		return false
	for lesson: String in lessons:
		if not (session.select_action("open_companion_drills").ok and session.choose(lesson).ok
				and session.continue_event().ok and session.acknowledge_result().ok):
			return false
	return session.select_action("return_to_corridor").ok and session.acknowledge_result().ok


func _enter_first_crossing(session: Home, operation: String) -> bool:
	_town_ready(session)
	_at_apprentice(session)
	if not (_interact(session, "su_ahe", "reflection-review").ok and session.choose("review_baskets").ok
			and session.continue_event().ok and session.acknowledge_result().ok):
		return false
	return (_move(session, [1010, 560]).ok and _move(session, [940, 599]).ok
		and _interact(session, "bridge_post", "reflection-first-post").ok
		and session.select_action(SparringSession.ESCORT_START, operation).ok)


func _test_actual_cover_and_swap() -> void:
	var session := _reflection_session()
	if not _train(session, ["drill_cover", "drill_swap"]) or not _enter_first_crossing(session, "used-both"):
		check(false, "train the two real lessons and enter the first crossing")
		return
	var battle := session.battle
	check(battle.move_unit("jiang", [1, 3]).ok and battle.move_unit("tinglan", [2, 3]).ok,
		"create space at the medicine basket")
	var before := battle.snapshot()
	check(battle.forecast_round("tinglan", "cover", [2, 2]).objective_hp == 9 and battle.snapshot() == before,
		"hovering over the action leaves every recorded counter unchanged")
	check(battle.use_skill("tinglan", "cover", [2, 2]).ok and battle.end_round().ok
		and battle.use_skill("tinglan", "swap", [1, 3]).ok and battle.end_round().ok and battle.state.phase == "won",
		"play both lessons through the real rounds")
	var settlement := session.finish_sparring(session.state.run_id, "used-both")
	var facts: Dictionary = settlement.get(Reflection.FACTS, {})
	check(facts == {"cover_known": true, "cover_uses": 1, "absorbed": 3, "swaps": 1,
		"basket_hp": 3, "basket_max_hp": 12, "outcome": "victory"}, "the host saves facts directly from the completed battle")
	check(session.finish_sparring(session.state.run_id, "used-both").get(Reflection.FACTS) == facts
		and session.state.counts[SparringSession.ESCORT_PASS] == 1, "a repeated submit keeps one receipt and one set of facts")
	var settled := session.snapshot()
	var forged := settled.duplicate(true)
	forged.last_result[Reflection.FACTS].absorbed = 4
	forged.receipts["used-both"].result = forged.last_result.duplicate(true)
	forged.journal[-1] = forged.last_result.duplicate(true)
	_rejected(session, session.restore(forged), settled, "impossible absorbed damage")
	check(session.acknowledge_result().ok, "return to the street")
	_leave_town(session)
	check(_openings(session).is_empty(), "the review still waits for the actual report")
	check(session.select_action(SparringSession.REPORT_PASS).ok and session.acknowledge_result().ok, "report the first delivery")
	if not _verify_memory(session, 0, [facts]):
		return
	var record := session.journey_record()
	var written := session.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/reflection-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(store.save_session(session).ok and store.load_session(session).ok and session.snapshot() == written
		and session.journey_record() == record, "a completed journey reloads with the exact team tactics")
	check(session.select_action("rest_practice").ok and session.acknowledge_result().ok and session.journey_record() == record,
		"ordinary cultivation continues beside a fixed journey record")
	check(session.start_new().ok and session.journey_record().is_empty() and _openings(session).is_empty(),
		"a fresh run clears both tactical and narrative history")


func _test_two_crossings() -> void:
	var session := _reflection_session()
	if not _train(session, ["drill_cover"]) or not _enter_first_crossing(session, "first-held"):
		check(false, "enter an alternate first crossing")
		return
	var first := session.battle
	check(first.move_unit("jiang", [3, 2]).ok and first.move_unit("tinglan", [2, 3]).ok
		and first.use_skill("tinglan", "cover", [2, 2]).ok and first.end_round().ok and first.abandon().ok,
		"blocking the bridge preserves the basket and leaves cover unused against damage")
	var initial: Dictionary = session.finish_sparring(session.state.run_id, "first-held").get(Reflection.FACTS, {})
	check(initial.get("basket_hp") == 12 and initial.get("outcome") == "abandoned"
		and initial.get("cover_uses") == 1 and initial.get("absorbed") == 0, "the first report distinguishes the stance and its effect")
	check(session.acknowledge_result().ok, "close the first receipt")
	_leave_town(session)
	check(session.select_action(SparringSession.REPORT_CLOSE).ok and session.acknowledge_result().ok
		and _openings(session).is_empty(), "withdrawal opens a relay and leaves the journey unfinished")
	if session.relay_status(int(session.state.day)) == "wait_day":
		check(session.select_action("rest_practice").ok and session.acknowledge_result().ok, "wait for the actual dispatch day")
	_town_ready(session)
	_at_post(session, "reflection-relay-post")
	if not session.select_action(SparringSession.RELAY_START, "second-covered").ok:
		check(false, "open the real second crossing")
		return
	var second := session.battle
	check(second.move_unit("jiang", [1, 3]).ok and second.move_unit("tinglan", [2, 3]).ok
		and second.use_skill("tinglan", "cover", [2, 2]).ok and second.end_round().ok,
		"hold the smaller basket against the real first blow")
	check(second.move_unit("tinglan", [3, 3]).ok and second.use_skill("tinglan", "interrupt", [3, 2]).ok
		and second.end_round().ok and second.state.phase == "won", "interrupt the next incoming blow and finish")
	var relay: Dictionary = session.finish_sparring(session.state.run_id, "second-covered").get(Reflection.FACTS, {})
	check(relay.get("basket_hp") == 5 and relay.get("basket_max_hp") == 8 and relay.get("absorbed") == 3,
		"the relay receipt has its own basket and mitigation, independent of the first")
	check(session.acknowledge_result().ok, "close the second receipt")
	_leave_town(session)
	check(session.select_action(SparringSession.RELAY_REPORT_PASS).ok and session.acknowledge_result().ok,
		"report the actual second result")
	_verify_memory(session, 1, [initial, relay])


func _test_old_completed_run(previous_pack: Dictionary) -> void:
	var previous := Cover.new()
	check(previous.configure(previous_pack).ok, "the original cover edition configures")
	check(_train(previous, ["drill_cover"]), "complete an original lesson before migration")
	_first_crossing(previous, true)
	_leave_town(previous)
	check(previous.select_action(SparringSession.REPORT_PASS).ok and previous.acknowledge_result().ok,
		"finish an actual old crossing and report")
	var old := previous.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/reflection-import-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var session := _reflection_session()
	check(store.save_session(previous).ok and store.describe(session.pack).available
		and store.load_session(session).ok and session.snapshot() == old,
		"the former edition imports its complete original state without invented evidence")
	if _verify_memory(session, 0, [{}]):
		check(store.save_session(session).ok and store.load_session(previous).ok and previous.snapshot() == old,
			"writing a new journey keeps the old checkpoint readable")


func _verify_memory(session: Reflection, route: int, facts: Array) -> bool:
	var opening: String = Home.OPENINGS[route]
	if not session.select_action(opening).ok:
		check(false, "the route opens the right mentor memory")
		return false
	var offered: Array = session.event_view().get("crossings", [])
	check(offered.map(func(crossing: Dictionary) -> Dictionary: return crossing.facts) == facts,
		"the displayed reflection reads each actual crossing in order")
	check(session.choose("journey_later").ok and session.continue_event().ok and session.acknowledge_result().ok
		and session.journey_record().is_empty(), "putting off the inscription leaves no permanent entry")
	if not _write_entry(session, opening, Home.EVENTS[route]):
		return false
	check(session.journey_record().crossings == offered, "the signed entry reflects exactly what was shown")
	return true
