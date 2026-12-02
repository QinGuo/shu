extends "res://tests/cultivation_engine_town_walk_test.gd"

const SparringSession = preload("res://addons/cultivation_mode/sparring_session.gd")


func _run() -> void:
	var loaded: Dictionary = LoaderScript.new().load_pack("res://games/shu_sparring/game.json")
	check(loaded.ok, "the training pack loads")
	if loaded.ok:
		town = loaded.pack
		_check_loss_and_retreat()
		_check_practised_victory()
	_finish()


func _mountain() -> SparringSession:
	var session := SparringSession.new()
	check(session.configure(town).ok, "the original session mounts the encounter definition")
	check(session.select_action("talk_mentor").ok, "the teacher conversation can start")
	for _line in range(4):
		check(session.continue_event().ok, "advance to the choice")
	check(session.choose("return_to_practice").ok, "skip the paid lesson")
	for _line in range(3):
		check(session.continue_event().ok, "close the original conversation")
	check(session.acknowledge_result().ok, "close the conversation result")
	check(session.select_action("go_to_mountain").ok and session.acknowledge_result().ok, "enter the mountain from cultivation")
	return session


func _check_loss_and_retreat() -> void:
	var session := _mountain()
	var before := session.snapshot()
	check(not session.select_action(SparringSession.PASS).ok and session.snapshot() == before, "an ordinary action cannot forge the result")
	check(session.select_action(SparringSession.START, "lose").ok, "start the untrained board")
	var battle := session.battle
	var current := session.snapshot()
	check(not session.can_save() and not session.restore(before).ok and session.snapshot() == current, "an active board blocks checkpoints")
	check(current.slot == before.slot and not session.finish_sparring(current.run_id, "lose").ok,
		"opening and an early result request cannot spend time")
	check("pierce" not in battle.unit("jiang").skills and "push" not in battle.unit("jiang").skills, "unpractised sword forms are locked")
	check(battle.end_round().ok and battle.end_round().ok and battle.snapshot().outcome == "defeat", "ignoring the threat loses the basket")
	check(session.finish_sparring(current.run_id, "lose").ok and session.snapshot().slot == before.slot + 1, "defeat consumes exactly one slot")
	check(not session.snapshot().flags.sparring_passed and session.acknowledge_result().ok, "the failed run returns to the mountain without clearing later attempts")
	check(session.select_action(SparringSession.START, "leave").ok and session.battle.abandon().ok, "voluntary exit can also settle")
	check(session.finish_sparring(current.run_id, "leave").ok and session.snapshot().slot == before.slot + 2, "voluntary exit charges only its own slot")


func _check_practised_victory() -> void:
	var session := _mountain()
	for action_id: String in ["listening_rain", "returning_tide"]:
		check(session.select_action(action_id).ok, "the existing sword practice starts")
		var cue := session.pending_presentation()
		check(session.finish_presentation(cue.run_id, cue.operation_id).ok and session.acknowledge_result().ok, "practice settles before the next step")
	var before := session.snapshot()
	check(session.select_action(SparringSession.START, "win").ok, "start the practised board")
	var battle := session.battle
	check("pierce" in battle.unit("jiang").skills and "push" in battle.unit("jiang").skills, "the two specific completed forms unlock their tactical skills")
	check(not battle.preview("jiang", "pierce", [4, 2]).ok, "an attempted diagonal pierce is refused")
	check(battle.move_unit("jiang", [3, 2]).ok, "move to the grid cell next to the attacker")
	var preview := battle.preview("jiang", "push", [4, 2])
	check(preview.ok and preview.push_to == [6, 2], "the learned push previews the exact displacement")
	check(battle.use_skill("jiang", "push", [4, 2]).ok and battle.unit("ram").pos == [6, 2], "using the sword changes the opponent's position")
	check(battle.end_round().ok and battle.end_round().ok and battle.snapshot().outcome == "victory", "displacing the threat buys enough time to defend the basket")
	var result := session.finish_sparring(before.run_id, "win")
	check(result.ok and session.snapshot().flags.sparring_passed and session.snapshot().slot == before.slot + 1, "the terminal board records one real success")
	var settled := session.snapshot()
	check(session.finish_sparring(before.run_id, "win").get("duplicate", false) and session.snapshot() == settled, "a late result callback cannot double-charge")
	var restored := SparringSession.new()
	check(restored.configure(town).ok and restored.restore(settled).ok and restored.snapshot() == settled and restored.battle == null,
		"the settled checkpoint resumes on the mountain with the original receipt")


func _finish() -> void:
	print("CULTIVATION_ENGINE_SPARRING_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
