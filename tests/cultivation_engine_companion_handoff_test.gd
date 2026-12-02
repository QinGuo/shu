extends "res://tests/cultivation_engine_first_outing_test.gd"

const HandoffLoader := preload("res://addons/cultivation_mode/companion_handoff_pack_loader.gd")
const Handoff := preload("res://addons/cultivation_mode/companion_handoff_session.gd")


func _run() -> void:
	var new_pack := HandoffLoader.new().load_pack(HandoffLoader.HANDOFF_MANIFEST)
	var old_pack := TagLoader.new().load_pack(TagLoader.RIVER_MANIFEST)
	check(new_pack.ok and old_pack.ok, "the new and previous editions load")
	if new_pack.ok and old_pack.ok:
		_test_handoff(new_pack.pack, old_pack.pack, false)
		_test_handoff(new_pack.pack, old_pack.pack, true)
	else:
		print(new_pack.get("errors", []))
	print("CULTIVATION_ENGINE_COMPANION_HANDOFF_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_handoff(pack: Dictionary, predecessor: Dictionary, withdrawn: bool) -> void:
	var old := Training.new()
	old.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	var run := Handoff.new()
	run.swordbook_training = old.swordbook_training
	if not (old.configure(predecessor).ok and run.configure(pack).ok and _reach_mountain(run)):
		check(false, "play the real start in both modes")
		return
	var beginning := run.snapshot()
	check(not run.select_action(Handoff.OPEN_HANDOFF).ok and run.snapshot() == beginning,
		"without a real report and lesson the activity does not open")
	if not (_train(old, ["drill_cover", "drill_swap"]) and _enter_first_crossing(old, "old-handoff")):
		check(false, "get the actual prior training and bridge encounter")
		return
	var old_board := old.battle
	if withdrawn:
		check(old_board.abandon().ok, "withdraw on the actual first bridge")
	else:
		check(old_board.move_unit("jiang", [1, 3]).ok and old_board.move_unit("tinglan", [2, 3]).ok
			and old_board.use_skill("tinglan", "cover", [2, 2]).ok and old_board.end_round().ok
			and old_board.end_round().ok and old_board.state.outcome == "victory", "Tinglan covers a real blow and they deliver the basket")
	if not (old.finish_sparring(old.state.run_id, "old-handoff").ok and old.acknowledge_result().ok):
		check(false, "acknowledge the actual crossing")
		return
	_leave_town(old)
	var report := SparringSession.REPORT_CLOSE if withdrawn else SparringSession.REPORT_PASS
	if not (old.select_action(report).ok and old.acknowledge_result().ok
			and old.select_action("go_to_mountain").ok and old.acknowledge_result().ok):
		check(false, "report and meet the companion in her normal scene")
		return
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/companion-handoff-%d-%d-%s" % [OS.get_process_id(), Time.get_ticks_usec(), "close" if withdrawn else "cover"]
	if not (store.save_session(old).ok and store.describe(run.pack).available and store.load_session(run).ok):
		check(false, "read a genuine previous bridge history")
		return
	var expected := old.snapshot()
	expected.flags.companion_handoff_done = false
	check(run.snapshot() == expected, "all prior facts survive with only an empty new milestone")
	if not run.select_action(Handoff.OPEN_HANDOFF).ok:
		check(false, "a returned player can open the conversation")
		return
	var dialogue := run.event_view()
	check(("撤得及时" if withdrawn else "那一下我接住了") in dialogue.text,
		"the companion remembers the genuine distinct outcome and joint play")
	check(dialogue.options[0].forecast.duration == 1 and dialogue.options[1].forecast.stats.energy == -8,
		"the talk shows the real training cost")
	check(run.choose("handoff_later").ok and run.continue_event().ok and run.acknowledge_result().ok
		and run.state.stats == expected.stats and run.state.slot == expected.slot and not run.state.flags.companion_handoff_done,
		"deferral is free and keeps the conversation open")
	var option := "handoff_swap" if withdrawn else "handoff_cover"
	if not (run.select_action(Handoff.OPEN_HANDOFF).ok and run.choose(option, "take-role").ok
			and run.choose(option, "take-role").get("duplicate", false)
			and run.continue_event().ok and run.acknowledge_result().ok):
		check(false, "settle the chosen activity exactly once")
		return
	check(run.state.flags.companion_handoff_done and run.state.stats.energy == expected.stats.energy - 8
		and not run.select_action(Handoff.OPEN_HANDOFF).ok, "the commitment charges once and the other role stays unchosen")
	var trained := run.snapshot()
	check(store.save_session(run).ok and store.load_session(run).ok and run.snapshot() == trained
		and store.load_session(old).ok and not old.state.flags.has("companion_handoff_done"), "new state persists apart from the untouched old run")
	if not run.select_action(SparringSession.START, "new-handoff").ok:
		check(false, "the new role reaches the actual normal trial")
		return
	_verify_transfer(run, withdrawn)
	if withdrawn:
		_verify_relay_handoff(run, store)


func _verify_transfer(run: Handoff, swap: bool) -> void:
	var board := run.battle
	var role := "swap" if swap else "cover"
	check(role in board.unit("jiang").skills and role not in board.unit("tinglan").skills,
		"responsibility really moves to Jiang")
	if swap:
		check(board.move_unit("jiang", [3, 3]).ok and board.use_skill("jiang", "swap", [3, 4]).ok
			and board.unit("jiang").pos == [3, 4] and board.unit("jiang").guarded,
			"Jiang takes the new position and the guard that follows")
	else:
		check(board.move_unit("tinglan", [3, 3]).ok, "the other partner can still move")
		var before := board.snapshot()
		check(board.forecast_round("jiang", "cover", [2, 2]).objective_hp == 9 and board.snapshot() == before
			and board.use_skill("jiang", "cover", [2, 2]).ok,
			"the genuine new caster can guard the basket and preview does not spend it")
		check(not board.use_skill("tinglan", "swap", [2, 3]).ok and not board.unit("tinglan").acted,
			"a second pairing attempt consumes nothing in the same round")
		check(board.end_round().ok and board.state.objective.hp == 9
			and board.use_skill("tinglan", "swap", [2, 3]).ok, "damage and next-round eligibility match the actual rule")
	if not board.state.phase in ["won", "lost"]:
		check(board.abandon().ok, "settle the real used role as a regular receipt")
	var settled := run.finish_sparring(run.state.run_id, "new-handoff")
	check(settled.ok and "砚秋按约" in settled.message, "the regular battle notice records that Jiang actually used the role")


func _verify_relay_handoff(run: Handoff, store: RelayStore) -> void:
	if not (run.acknowledge_result().ok and run.select_action("return_to_corridor").ok and run.acknowledge_result().ok):
		check(false, "return from the actual trial to the relay route")
		return
	if run.relay_status(int(run.state.day)) == "wait_day":
		if not (run.rest_to_dawn(run.state.run_id, run.state.revision).ok and run.acknowledge_result().ok):
			check(false, "wait for the relay's normal return day")
			return
	_town_ready(run)
	_at_post(run, "handoff-relay-post")
	if not run.select_action(SparringSession.RELAY_START, "handoff-relay").ok:
		check(false, "enter the real relay after the earlier withdrawal")
		return
	var board := run.battle
	check(board.use_skill("jiang", "swap", [3, 3]).ok and not board.use_skill("tinglan", "cover", [2, 2]).ok
		and board.end_round().ok and board.use_skill("tinglan", "cover", [2, 2]).ok and board.end_round().ok,
		"the two people can alternate responsibility between rounds at the real bridge")
	var result := run.finish_sparring(run.state.run_id, "handoff-relay")
	var facts: Dictionary = result.get(Handoff.FACTS, {})
	check(result.ok and facts.get("swaps") == 1 and facts.get("cover_uses") == 1 and "砚秋按约" in result.message,
		"the relay's receipts preserve both the real new role and the original teamwork facts")
	var saved := run.snapshot()
	check(store.save_session(run).ok and store.load_session(run).ok and run.snapshot() == saved,
		"a real relay with the new choreography validates when reloaded")
