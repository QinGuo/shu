extends "res://tests/cultivation_engine_sword_training_test.gd"

const OutingPlanner := preload("res://addons/cultivation_mode/day_plan.gd")
const ROUTE: Array[String] = ["returning_tide", SparringSession.START, "return_to_corridor", "go_to_town"]


func _run() -> void:
	var loaded := TagLoader.new().load_pack(TagLoader.RIVER_MANIFEST)
	check(loaded.ok, "load the existing playable chapter")
	if loaded.ok:
		_test_outing(loaded.pack)
	print("CULTIVATION_ENGINE_FIRST_OUTING_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_outing(pack: Dictionary) -> void:
	var run := Training.new()
	run.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if not (run.configure(pack).ok and _reach_mountain(run)):
		check(false, "play the opening and reach the real mountain")
		return
	var initial := run.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/first-outing-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(store.save_session(run).ok, "write an actual v45 opening for compatibility verification")
	var planner := OutingPlanner.new()
	check(planner.forecast(run, ROUTE).is_empty(), "earlier planner editions have the existing menu")
	planner.offer_sparring = true
	var direct := planner.forecast(run, ["return_to_corridor", "go_to_town"])
	var practice := planner.forecast(run, ["returning_tide", "return_to_corridor", "go_to_town"])
	var trial := planner.forecast(run, ROUTE)
	check(not trial.is_empty() and direct.position.slot == 1 and practice.position.slot == 2 and trial.position.slot == 3,
		"the three routes arrive in different slots of the same opening day")
	check(run.snapshot() == initial and run.battle == null and trial.energy == practice.energy
		and trial.rows[1].receipt.delta.slots == 1 and not run.state.flags.sparring_passed,
		"the draft knows the shared cost and creates no live result or battle")
	_play_outing(run, planner, false)
	if not (run.restore(initial).ok and run.select_action("rest_practice").ok and run.acknowledge_result().ok):
		check(false, "open a later draft from a real extra activity")
		return
	var late := planner.forecast(run, ROUTE)
	check(late.position.slot == 4, "an extra activity really puts the same route after closing")
	_play_outing(run, planner, true)
	if not (run.restore(initial).ok and run.rest_to_dawn(run.state.run_id, run.state.revision).ok and run.acknowledge_result().ok):
		check(false, "enter the existing second day using the dawn receipt")
		return
	check(planner.forecast(run, ROUTE).get("position", {}).get("day") == 2,
		"forecasting uses the live session's receipt format after dawn too")


func _play_outing(run: Training, planner: OutingPlanner, withdraw: bool) -> void:
	var track := Follow.new()
	track.begin(run, ROUTE)
	if not _practice_once(run, ROUTE[0]):
		check(false, "go through the genuine first practice")
		return
	track.reconcile(run)
	var preview := planner.forecast(run, track.remaining)
	var before := run.snapshot()
	if not run.select_action(SparringSession.START).ok:
		check(false, "open the live encounter through the planned action")
		return
	track.reconcile(run)
	check(track.remaining == ROUTE.slice(1) and run.state.slot == before.slot and run.state.stats == before.stats,
		"entering an unfinished board does not settle or advance")
	var board := run.battle
	if withdraw:
		check(board.abandon().ok, "leave the real trial")
	else:
		check(board.move_unit("jiang", [3, 2]).ok and board.use_skill("jiang", "push", [4, 2]).ok
			and board.end_round().ok and board.end_round().ok and board.state.outcome == "victory",
			"win through the learned form on the live board")
	var op := run.battle_operation
	var settled := run.finish_sparring(before.run_id, op)
	track.reconcile(run)
	check(settled.ok and settled.action_id == (SparringSession.CLOSE if withdraw else SparringSession.PASS)
		and settled.after == preview.rows[0].receipt.after and track.remaining == ROUTE.slice(2),
		"the actual result matches the forecast and removes one planned step")
	var result := run.snapshot()
	check(run.finish_sparring(before.run_id, op).ok and run.snapshot() == result, "replaying a receipt cannot spend another hour")
	track.reconcile(run)
	check(track.remaining == ROUTE.slice(2) and run.acknowledge_result().ok, "acknowledge the same result and continue")
	for id: String in ROUTE.slice(2):
		check(run.select_action(id).ok, "perform the actual travel step")
		track.reconcile(run)
		check(run.acknowledge_result().ok, "return to the usual action panel")
	check(run.state.scene == preview.position.scene and run.state.slot == preview.position.slot
		and run.state.flags.sparring_passed == not withdraw and track.remaining.is_empty(),
		"the player reaches the projected town state with only their actual battle result")
