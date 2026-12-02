extends "res://tests/cultivation_engine_bridge_relay_test.gd"

const COMPANION_MANIFEST := "res://games/shu_companion_drill/game.json"
const DRILL := "drill_with_tinglan"


func _run() -> void:
	var loaded: Dictionary = LoaderScript.new().load_pack(COMPANION_MANIFEST)
	check(loaded.ok, "the companion chapter loads: " + str(loaded.get("errors", [])))
	if loaded.ok:
		town = loaded.pack
		_test_drill()
		_test_relay_import()
	_finish()


func _test_drill() -> void:
	var session := _escort_session()
	var initial := session.snapshot()
	_rejected(session, session.select_action(DRILL), initial, "drilling away from the sword grounds")
	check(session.select_action("talk_mentor").ok, "the original mentor meeting can still be opened")
	for _line: int in range(4):
		check(session.continue_event().ok, "continue toward the mentor choice")
	check(session.choose("return_to_practice").ok, "take the original free lesson route")
	for _line: int in range(3):
		check(session.continue_event().ok, "finish the existing teacher scene")
	check(session.acknowledge_result().ok and session.select_action("go_to_mountain").ok and session.acknowledge_result().ok,
		"walk to the original training grounds")
	check(session.select_action(SparringSession.START, "untrained").ok and not "swap" in session.battle.unit("tinglan").skills,
		"the companion has no swap before the drill")
	check(session.battle.abandon().ok and session.finish_sparring(session.state.run_id, "untrained").ok and session.acknowledge_result().ok,
		"return from the first board through the host")
	var before := session.snapshot()
	var trained := session.select_action(DRILL, "train")
	check(trained.ok and trained.delta.slots == 1 and trained.delta.stats.energy == -8, "one hour and eight energy are spent on the drill")
	var after := session.snapshot()
	check(after.flags.companion_swap_learned and after.counts[DRILL] == 1, "the unit's training lives in the host receipt and flag")
	check(session.select_action(DRILL, "train").get("duplicate", false) and session.snapshot() == after, "retrying the operation is free")
	check(session.acknowledge_result().ok, "close the drill receipt")
	_rejected(session, session.select_action(DRILL), session.snapshot(), "repeating the one-time drill")

	var restored := _escort_session()
	check(restored.restore(after).ok and restored.snapshot() == after and after.slot == before.slot + 1, "restore the exact learned-skill receipt")
	var forged := after.duplicate(true)
	forged.flags.companion_swap_learned = false
	_rejected(restored, restored.restore(forged), after, "removing the training flag while retaining the paid receipt")
	check(restored.acknowledge_result().ok and restored.select_action(SparringSession.START, "trained").ok, "start the training board from the restored save")
	var battle := restored.battle
	check("swap" in battle.unit("tinglan").skills and not "swap" in battle.unit("jiang").skills,
		"only the trained companion receives the move")
	var opening := battle.snapshot()
	check(not battle.preview("tinglan", "swap", [2, 3]).ok and not battle.preview("tinglan", "swap", [3, 4]).ok
		and battle.snapshot() == opening, "diagonal and self targets are rejected without changing state")
	check(battle.move_unit("jiang", [3, 2]).ok and battle.move_unit("tinglan", [3, 3]).ok, "take two adjacent jobs in the line")
	var poised := battle.snapshot()
	var risk := battle.forecast_round()
	var swap := battle.forecast_round("tinglan", "swap", [3, 2])
	check(swap.ok and swap.action_events[0].type == "swap" and risk.damage.jiang == 6 and swap.damage.tinglan == 3
		and swap.objective_hp == risk.objective_hp and battle.snapshot() == poised, "preview transfers the predicted hit and applies the guard on a private copy")
	check(battle.use_skill("tinglan", "swap", [3, 2]).ok and battle.unit("tinglan").pos == [3, 2]
		and battle.unit("jiang").pos == [3, 3] and battle.unit("tinglan").guarded, "the real skill swaps the exact two occupants and guards Tinglan")
	check(battle.unit("tinglan").acted and battle.unit("tinglan").moved and battle.unit("jiang").moved
		and not battle.unit("jiang").acted and not battle.use_skill("tinglan", "swap", [3, 3]).ok, "swap uses a single action and does not refund either move")
	check(battle.end_round().ok and battle.unit("tinglan").hp == 11 and battle.snapshot().objective.hp == swap.objective_hp,
		"the next round deals the previewed reduced damage")

	# Keep the original arrival window: route from the safe snapshot, before the extra practice board.
	restored = _escort_session()
	check(restored.restore(after).ok and restored.acknowledge_result().ok and restored.select_action("return_to_corridor").ok
		and restored.acknowledge_result().ok, "return from the drill to the original corridor")
	_town_ready(restored)
	check(restored.state.day == 1 and restored.state.slot == 3, "training is part of the actual trip's time budget")
	_at_apprentice(restored)
	check(_interact(restored, "su_ahe", "").ok and restored.choose("review_baskets").ok and restored.continue_event().ok
		and restored.acknowledge_result().ok, "ordinary town inspection remains reachable after the drill")
	check(_move(restored, [1010, 560]).ok, "walk back along the town lane")
	_at_post(restored, "town-drill-post")
	check(restored.select_action(SparringSession.ESCORT_START).ok and "swap" in restored.battle.unit("tinglan").skills,
		"the benefit is available in the original bridge encounter too")


func _test_relay_import() -> void:
	var previous: Dictionary = LoaderScript.new().load_pack(RELAY_MANIFEST)
	var old := SparringSession.new()
	check(previous.ok and old.configure(previous.pack).ok, "load the previous relay pack")
	_first_crossing(old)
	var original := old.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/companion-drill-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(store.save_session(old).ok, "write a real old checkpoint")
	var current := _escort_session()
	check(store.has_save(current.pack) and store.load_session(current).ok, "the new chapter can continue the relay save")
	var extended := original.duplicate(true)
	extended.flags.companion_swap_learned = false
	check(current.snapshot() == extended and current.relay_status(2) == "before_report",
		"import keeps the retreat and all old fields, adding only the untrained flag")
	check(store.save_session(current).ok and store.load_session(old).ok and old.snapshot() == original,
		"saving the new chapter leaves the previous checkpoint unchanged")
	for id: String in [old.pack.id, current.pack.id]:
		var dir := store.base_dir.path_join(id)
		DirAccess.remove_absolute(dir.path_join("checkpoint_0.json"))
		DirAccess.remove_absolute(dir)
	DirAccess.remove_absolute(store.base_dir)


func _finish() -> void:
	print("CULTIVATION_ENGINE_COMPANION_DRILL_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
