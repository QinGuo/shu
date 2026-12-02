extends "res://tests/cultivation_engine_formation_debrief_test.gd"

const Tray := preload("res://addons/cultivation_mode/evening_tray_session.gd")
const TRAY_MANIFEST := "res://games/shu_evening_tray/game.json"


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(TRAY_MANIFEST)
	var earlier := LoaderScript.new().load_pack(DEBRIEF_MANIFEST)
	check(loaded.ok and earlier.ok, "the prior and new playable packs load")
	if loaded.ok and earlier.ok:
		var session := Tray.new()
		var previous := Debrief.new()
		if session.configure(loaded.pack).ok and previous.configure(earlier.pack).ok:
			_check_entry(session)
			_check_tray(session, previous)
		else:
			check(false, "both actual session packs configure")
	print("CULTIVATION_ENGINE_EVENING_TRAY_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _check_entry(session: Tray) -> void:
	var walks := WalksContract.new()
	var item := walks.interaction(session.pack, "su_ahe")
	for slot in 6:
		var now := {"day": 1, "slot": slot, "flags": session.state.flags}
		var expected := "meet_su_ahe" if slot == 0 else ("open_herb_delivery" if slot <= 3 else Tray.OPEN_TRAY)
		check(walks.action_for(session.pack, now, item) == expected, "preserve ordinary, timely, and late routes for slot %d" % slot)
		check(walks.valid_receipt(session.pack, Tray.OPEN_TRAY, "su_ahe", now) == (slot > 3),
			"only a real post-window receipt is valid for slot %d" % slot)
	var invalid := session.pack.duplicate(true)
	invalid.walks.scenes.shanxia_town.interactions.luo_songnian.after_window_action = Tray.OPEN_TRAY
	check(not LoaderScript.new().validate(invalid).is_empty(), "reject an after-window event at a marker without a window")
	_town_ready(session)
	_at_apprentice(session)
	check(_interact(session, "su_ahe", "timely").action_id == "open_herb_delivery"
		and session.choose("review_baskets").ok and session.continue_event().ok and session.acknowledge_result().ok,
		"the ordinary timely commission still plays and settles")
	check(walks.action_for(session.pack, {"day": 2, "slot": 4, "flags": session.state.flags}, item) != Tray.OPEN_TRAY,
		"a completed inspection cannot later start the missed-inspection branch")


func _check_tray(session: Tray, previous: Debrief) -> void:
	if not _reach_mountain(previous) or not _win_duel(previous) or not _win_formation(previous):
		check(false, "the predecessor reaches its real first formation win")
		return
	if not previous.select_action("return_to_corridor").ok or not previous.acknowledge_result().ok:
		check(false, "return after the victory")
		return
	if (not previous.select_action(Debrief.OPEN_DEBRIEF).ok or not previous.choose("study_team").ok
			or not previous.continue_event().ok or not previous.continue_event().ok or not previous.acknowledge_result().ok):
		check(false, "complete the actual previous mentor review")
		return
	_town_ready(previous)
	var old := previous.snapshot()
	check(old.slot == 4 and old.flags.formation_debrief_done and not old.flags.herb_delivery_done, "the first-day review leads to a genuinely late arrival")
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/evening-tray-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(store.save_session(previous).ok and store.load_session(session).ok, "continue from the most recent chapter")
	var expected := old.duplicate(true)
	expected.flags.merge({"empty_tray_carried": false, "empty_tray_returned": false, "tray_knot_hint": false})
	check(session.snapshot() == expected, "continuation adds exactly the three new false flags")
	check(_interact(session, "su_ahe", "too-far").code == "too_far", "the late offer also requires approaching the real NPC")
	_at_apprentice(session)
	var opened := _interact(session, "su_ahe", "first-offer")
	check(opened.action_id == Tray.OPEN_TRAY and opened.delta.slots == 0 and not session.can_save(),
		"the late offer opens on the street without consuming time")
	check(session.choose("leave_empty_tray").ok and session.continue_event().ok and session.acknowledge_result().ok
		and not session.state.flags.empty_tray_carried, "declining leaves the same late offer available")
	check(_interact(session, "su_ahe", "second-offer").action_id == Tray.OPEN_TRAY
		and session.choose("take_empty_tray", "take").ok and session.continue_event().ok and session.acknowledge_result().ok
		and session.state.flags.empty_tray_carried and not session.state.flags.empty_tray_returned and session.state.slot == old.slot,
		"accepting uses no time and creates an incomplete handoff")
	check(store.save_session(session).ok and store.load_session(session).ok, "keep the pending handoff in a new-edition checkpoint")
	var pending := session.snapshot()
	check(_move_to_luo(session), "walk across town to the new destination")
	check(_interact(session, "luo_songnian", "free-offer").action_id == "open_empty_tray_handoff"
		and session.choose("hand_over_tray").delta.slots == 0 and session.continue_event().ok and session.acknowledge_result().ok
		and session.state.flags.empty_tray_returned and not session.state.flags.tray_knot_hint, "free courtesy finishes without training credit")
	check(store.load_session(session).ok and session.snapshot() == pending, "restore the still-carried tray")
	check(_move(session, [1010, 560]).ok, "carry the tray back to the lane")
	_leave_town(session)
	_town_ready(session)
	check(session.state.day == 2 and session.state.flags.empty_tray_carried and not session.state.flags.empty_tray_returned,
		"leaving and coming back the next day keeps the same unfinished delivery")
	check(_move_to_luo(session) and _interact(session, "luo_songnian", "lesson-offer").action_id == "open_empty_tray_handoff",
		"the next day still opens the actual merchant choice")
	var choices: Array = session.event_view().options
	check(choices[0].forecast.duration == 0 and choices[1].forecast.duration == 1,
		"the branch previews report the real difference in cost")
	var paid := session.choose("learn_tray_knot", "paid")
	check(paid.action_id == Tray.STUDY_KNOT and paid.delta.slots == 1 and session.state.flags.tray_knot_hint,
		"learning writes the actual one-time training flag")
	check(session.choose("learn_tray_knot", "paid").duplicate, "duplicating the choice cannot learn twice")
	check(session.continue_event().ok and session.continue_event().ok and session.acknowledge_result().ok
		and _interact(session, "luo_songnian", "check-repeat").action_id == "meet_luo_songnian" and session.acknowledge_result().ok,
		"the handoff is complete and ordinary street interaction is available again")
	_leave_town(session)
	check(session.select_action("go_to_mountain").ok and session.acknowledge_result().ok, "bring the experience back to regular training")
	var practice: Dictionary = session.available_actions(true).filter(func(action: Dictionary) -> bool: return action.id == "pine_wind").front()
	check(practice.forecast.stats.cultivation == 5, "normal training forecasts the actual bonus")
	var cultivation: int = session.state.stats.cultivation
	check(_practice(session, "pine_wind") and session.state.stats.cultivation == cultivation + 5 and not session.state.flags.tray_knot_hint,
		"the actual first animated activity consumes the lesson once")
	check(session.select_action("pine_wind", "practice-again").ok
		and session.finish_presentation(session.state.run_id, "practice-again").ok and session.acknowledge_result().ok
		and session.state.stats.cultivation == cultivation + 5,
		"another practice gives no extra cultivation from the lesson")
	var settled := session.snapshot()
	var forged := settled.duplicate(true)
	forged.flags.tray_knot_hint = true
	var rejected := session.restore(JSON.parse_string(JSON.stringify(forged)))
	check(not rejected.ok and rejected.reason.contains("扣绳"), "save validation rejects a replenished one-time lesson")
	check(store.save_session(session).ok and store.load_session(session).ok and session.snapshot() == settled,
		"the saved training outcome loads without granting it again")
	check(store.load_session(previous).ok and previous.snapshot() == old, "the old checkpoint remains exact")
	check(session.start_new().ok and not session.state.flags.empty_tray_carried and not session.state.flags.tray_knot_hint,
		"a new run resets the favor and lesson")
	for id: String in [previous.pack.id, session.pack.id]:
		var directory := store.base_dir.path_join(id)
		for index in 2:
			DirAccess.remove_absolute(directory.path_join("checkpoint_%d.json" % index))
		DirAccess.remove_absolute(directory)
	DirAccess.remove_absolute(store.base_dir)


func _move_to_luo(session: Tray) -> bool:
	return _move(session, [1010, 560]).ok and _move(session, [338, 562]).ok
