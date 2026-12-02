extends "res://tests/cultivation_engine_companion_handoff_test.gd"

const MarkLoader := preload("res://addons/cultivation_mode/tray_mark_pack_loader.gd")
const Mark := preload("res://addons/cultivation_mode/tray_mark_session.gd")


func _run() -> void:
	var current := MarkLoader.new().load_pack(MarkLoader.TRAY_MARK_MANIFEST)
	var old := HandoffLoader.new().load_pack(HandoffLoader.HANDOFF_MANIFEST)
	check(current.ok and old.ok, "the current and previous packages load")
	if current.ok and old.ok:
		var ungated: Dictionary = current.pack.duplicate(true)
		ungated.actions[Mark.BOARD_MARK].conditions.flags.erase("tray_mark_board")
		check(not MarkLoader.new().validate(ungated).is_empty(), "a one-time street clue must require that its own flag is still false")
		_verify_case(current.pack, old.pack, true)
		_verify_case(current.pack, old.pack, false)
	else:
		print(current.get("errors", []))
	print("CULTIVATION_ENGINE_TRAY_MARK_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _visit_late(previous: Handoff, study: bool) -> bool:
	for _step in 3:
		if not (previous.select_action("rest_practice").ok and previous.acknowledge_result().ok):
			return false
	_town_ready(previous)
	_at_apprentice(previous)
	if not (_interact(previous, "su_ahe", "late-tray").action_id == Mark.OPEN_TRAY and previous.choose("take_empty_tray").ok
			and previous.continue_event().ok and previous.acknowledge_result().ok and _move_to_luo(previous)
			and _interact(previous, "luo_songnian", "late-return").ok):
		return false
	var done := previous.choose("learn_tray_knot" if study else "hand_over_tray")
	if not (done.ok and previous.continue_event().ok and (not study or previous.continue_event().ok) and previous.acknowledge_result().ok):
		return false
	_leave_town(previous)
	return _write_entry(previous, Home.OPENINGS[3], Home.EVENTS[3])


func _verify_case(pack: Dictionary, old: Dictionary, study: bool) -> void:
	var previous := Handoff.new()
	previous.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	var run := Mark.new()
	run.swordbook_training = previous.swordbook_training
	if not (run.configure(pack).ok and previous.configure(old).ok and _visit_late(previous, study)):
		check(false, "play the real original late arrival, handoff and mentor inscription")
		return
	check(run.mark_progress().is_empty(), "a new start has no premature tray lead")
	var before := previous.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/tray-mark-%d-%d-%s" % [OS.get_process_id(), Time.get_ticks_usec(), "knot" if study else "plain"]
	if not (store.save_session(previous).ok and store.load_session(run).ok):
		check(false, "continue the exact old late journey")
		return
	var extended := before.duplicate(true)
	for flag: String in run.pack.initial_flags:
		if not extended.flags.has(flag):
			extended.flags[flag] = false
	check(run.snapshot() == extended and run.mark_progress() == "offer", "old story remains intact and lets the player find the new lead")
	_town_ready(run)
	var arrival := run.snapshot()
	_rejected(run, _interact(run, "luo_songnian", "far-away"), arrival, "the new lead still requires walking to Luo")
	if not (_move(run, [338, 562]).ok and _interact(run, "luo_songnian", "new-lead").action_id == Mark.ASK_MARK
			and run.acknowledge_result().ok and _interact(run, "luo_songnian", "early-decision").action_id == "open_tray_mark_verdict"):
		check(false, "the actual stall opens the lead and lets the player consider it")
		return
	check(not run.event_view().options[0].enabled and run.event_view().options[1].enabled,
		"an unsupported explanation is rejected and the cautious outcome remains available")
	if not (run.choose("think_tray_mark").ok and run.continue_event().ok and run.acknowledge_result().ok
			and _move(run, [710, 560]).ok and _interact(run, "street_sign", "mark-board").action_id == Mark.BOARD_MARK
			and run.acknowledge_result().ok):
		check(false, "defer and read the real board")
		return
	check(run.state.stats == arrival.stats and run.state.slot == arrival.slot and run.mark_progress() == "ask_ahe",
		"the lead and physical clue spend no time and change no resources")
	var partial := run.snapshot()
	check(store.save_session(run).ok and store.load_session(run).ok and run.snapshot() == partial,
		"an incomplete investigation survives a reload at the real board")
	_at_apprentice(run)
	if not (_interact(run, "su_ahe", "mark-ahe").action_id == Mark.HEAR_MARK and run.acknowledge_result().ok and _move_to_luo(run)):
		check(false, "compare the second first-hand clue and return to the stall")
		return
	var both_clues := run.snapshot()
	if not _interact(run, "luo_songnian", "mark-choice").action_id == "open_tray_mark_verdict":
		check(false, "the result choice opens at the actual stall")
		return
	var choice: Dictionary = run.event_view().options[0]
	check(choice.enabled == study and run.state.stats.understanding == 0,
		"old knot training supplies expertise without adding a base stat")
	if study:
		check(choice.forecast.duration == 1 and choice.forecast.stats.energy == -8 and choice.forecast.stats.understanding == 2,
			"the paid explanation shows its actual tradeoff")
	else:
		check(choice.reason.contains("理解达到二点"), "hints explain the alternative path through growth")
	var price := int(study)
	var option := Mark.EXPLAIN_MARK if study else Mark.HOLD_MARK
	var result := run.choose(option, "mark-outcome")
	check(result.ok and result.delta.slots == price and run.choose(option, "mark-outcome").duplicate
		and run.continue_event().ok and run.acknowledge_result().ok and run.state.stats.understanding == 2 * price
		and run.state.stats.energy == arrival.stats.energy - 8 * price, "the chosen outcome changes the world once with the predicted price")
	if study:
		_at_apprentice(run)
	var target := "su_ahe" if study else "luo_songnian"
	var response := _interact(run, target, "mark-followup")
	check(response.action_id == (Mark.READ_EXPLAINED if study else Mark.READ_HELD) and run.acknowledge_result().ok
		and run.state.flags.tray_mark_revisited, "each ending has its own physical destination and response")
	var settled := run.snapshot()
	check(store.save_session(run).ok and store.load_session(run).ok and run.snapshot() == settled
		and store.load_session(previous).ok and previous.snapshot() == before, "each settled journey reloads apart from the exact earlier save")
	if not study:
		_prove_bookstall_path(run, both_clues)


func _prove_bookstall_path(run: Mark, before: Dictionary) -> void:
	if not (run.restore(before).ok and _move(run, [827, 560]).ok and _move(run, [827, 509]).ok \
			and _interact(run, "liu_zhiheng", "mark-study").action_id == "open_bookstall_notes" \
			and run.choose("east_to_west").ok and run.continue_event().ok and run.acknowledge_result().ok):
		check(false, "study the actual books while a case is pending")
		return
	check(not run.knows_knot() and run.state.stats.understanding == 2 and run.mark_progress() == "decision",
		"the other real activity supplies understanding and leaves the two clues available")
	check(_move(run, [827, 560]).ok and _move(run, [338, 562]).ok \
		and _interact(run, "luo_songnian", "studied-verdict").ok and run.event_view().options[0].enabled,
		"reading the books enables the same explanation with no knot lesson")
	check(run.choose(Mark.EXPLAIN_MARK).ok and run.continue_event().ok and run.acknowledge_result().ok
		and run.can_read_intent(), "this route genuinely reaches the existing understanding capability")
