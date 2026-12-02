extends "res://tests/cultivation_engine_river_tag_test.gd"

const Intent := preload("res://addons/cultivation_mode/read_intent_session.gd")
const READ := "read_intent"


func _run() -> void:
	var loaded := TagLoader.new().load_pack(TagLoader.RIVER_MANIFEST)
	check(loaded.ok, "the v43 chapter package is shared")
	if loaded.ok:
		_test_live_insight(loaded.pack)
	print("CULTIVATION_ENGINE_READ_INTENT_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_live_insight(pack: Dictionary) -> void:
	var previous := River.new()
	previous.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	var run := Intent.new()
	run.swordbook_training = previous.swordbook_training
	if not (run.configure(pack).ok and previous.configure(pack).ok
			and _reach_mountain(previous) and previous.select_action("return_to_corridor").ok and previous.acknowledge_result().ok):
		check(false, "prepare a true previous edition outing")
		return
	check(not run.can_read_intent() and not _has_intent(run, SparringSession.START),
		"the untrained board does not gain a move")
	_first_crossing(previous, true)
	_leave_town(previous)
	if not (previous.select_action(SparringSession.REPORT_PASS).ok and previous.acknowledge_result().ok
			and _write_entry(previous, Home.OPENINGS[0], Home.EVENTS[0])
			and previous.rest_to_dawn(previous.state.run_id, previous.state.revision).ok and previous.acknowledge_result().ok):
		check(false, "finish the actual first delivery and return to town the next day")
		return
	_town_ready(previous)
	if not (_move_to_tea(previous) and _interact(previous, "tea_seller", "insight-offer").ok
			and previous.choose("take_river_tag").ok and previous.continue_event().ok and previous.acknowledge_result().ok
			and _move_to_zhou(previous) and _interact(previous, "zhou_xiaoman", "insight-help").ok
			and previous.choose("return_tag_to_zhou").ok and previous.continue_event().ok and previous.acknowledge_result().ok
			and _move(previous, [390, 560]).ok):
		check(false, "earn actual understanding by helping the runner")
		return
	_leave_town(previous)
	var old := previous.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/read-intent-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not (store.save_session(previous).ok and store.load_session(run).ok):
		check(false, "load the actual v43 checkpoint")
		return
	check(run.snapshot() == old and run.can_read_intent() and old.stats.understanding == 3,
		"the genuine old stat opens the choice with no extra settlement")
	check(_has_intent(run, SparringSession.START) and _has_intent(run, SparringSession.ESCORT_START)
		and _has_intent(run, SparringSession.RELAY_START) and not _has_intent(run, SparringSession.DUEL_START)
		and not _has_intent(run, SparringSession.FORMATION_START), "all and only the three guardian encounters carry the new ability")
	var rehearsal := run.make_bridge_rehearsal()
	check(rehearsal != null and READ in rehearsal.unit("jiang").skills and run.snapshot() == old,
		"the existing free rehearsal also uses the actual roster")
	if not (run.select_action("go_to_mountain").ok and run.acknowledge_result().ok and run.select_action(SparringSession.START).ok):
		check(false, "open a live trial after travelling back")
		return
	var battle := run.battle
	var before := battle.snapshot()
	check(battle.forecast_round().objective_hp == 6 and not battle.use_skill("jiang", READ, [1, 1]).ok
		and battle.snapshot() == before, "reject an invalid target without spending the move")
	var forecast := battle.forecast_round("jiang", READ, [4, 2])
	check(forecast.ok and forecast.objective_hp == 12 and forecast.plans[0].move_to == [4, 2]
		and [3, 2] in forecast.plans[0].cells and battle.snapshot() == before,
		"preview keeps the real attack from the correct original square without committing")
	if not battle.use_skill("jiang", READ, [4, 2]).ok:
		check(false, "use the real technique")
		return
	check(int(battle.unit("ram").hp) == 9 and battle.unit("jiang").acted and READ in battle.unit("jiang").spent_skills,
		"the technique costs an action and deals zero damage")
	check(battle.move_unit("tinglan", [3, 2]).ok and battle.forecast_round().damage.get("tinglan", 0) == 6
		and battle.end_round().ok and battle.state.objective.hp == 12 and battle.unit("tinglan").hp == 8,
		"the stationary enemy still hits a fighter standing in its existing attack cell")
	check(not battle.use_skill("jiang", READ, [4, 2]).ok and not battle.state.plans[0].has("held"),
		"the opponent has a new plan next round and the move is spent for the battle")
	if not battle.end_round().ok:
		check(false, "complete the normal two-round trial")
		return
	var result := run.finish_sparring(run.state.run_id, run.battle_operation)
	check(result.ok and str(result.message).contains("用过识势") and run.state.stats.understanding == 3,
		"the original receipt records actual use without draining understanding")
	var settled := run.snapshot()
	check(store.save_session(run).ok and store.load_session(previous).ok and previous.snapshot() == settled,
		"v43 reads the exact settled record")


func _has_intent(run: Intent, encounter: String) -> bool:
	var definition := run._battle_party_definition(encounter)
	for member: Dictionary in definition.units:
		if member.id == "jiang":
			return READ in member.skills
	return false
