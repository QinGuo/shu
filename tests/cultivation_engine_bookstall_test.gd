extends "res://tests/cultivation_engine_companion_drill_test.gd"

const BOOKSTALL_MANIFEST := "res://games/shu_bookstall_notes/game.json"
const BOOKSTALL_ENTRY := "open_bookstall_notes"


func _run() -> void:
	var loader := LoaderScript.new()
	var loaded: Dictionary = loader.load_pack(BOOKSTALL_MANIFEST)
	check(loaded.ok, "the integrated bookstall chapter loads: " + str(loaded.get("errors", [])))
	if loaded.ok:
		town = loaded.pack
		_test_offer_contract(loader)
		_test_study(false)
		_test_study(true)
		_test_late_study()
		_test_bookstall_import()
	_finish()


func _walk_to_books(session: SparringSession) -> void:
	check(_move(session, [827, 560]).ok and _move(session, [827, 509]).ok, "walk around the market stall to Liu")


func _open_books(session: SparringSession, operation: String) -> void:
	var opened := _interact(session, "liu_zhiheng", operation)
	check(opened.get("action_id") == BOOKSTALL_ENTRY and opened.get("delta", {}).get("slots") == 0,
		"reaching Liu opens the archive without advancing time")


func _test_offer_contract(loader: RefCounted) -> void:
	for defect: String in ["clock", "paid", "undeclared", "bypass"]:
		var fixture := town.duplicate(true)
		var entry: Dictionary = fixture.walks.scenes.shanxia_town.interactions.liu_zhiheng
		match defect:
			"clock": entry.event_window = {"action": BOOKSTALL_ENTRY, "day": 1, "first_slot": 1, "last_slot": 3, "resolved_flag": "bookstall_studied"}
			"paid": fixture.actions[BOOKSTALL_ENTRY].duration = 1
			"undeclared": entry.event_offer.resolved_flag = "unknown"
			"bypass": fixture.events.bookstall_notes.nodes.check_papers.options[0].action = BOOKSTALL_ENTRY
		check(not loader.validate(fixture).is_empty(), "walk offer rejects: " + defect)


func _test_study(copy: bool) -> void:
	var session := _escort_session()
	_town_ready(session)
	var start := session.snapshot()
	_rejected(session, _interact(session, "liu_zhiheng", "too-far"), start, "examining the bookstall from across town")
	_rejected(session, session.select_action(BOOKSTALL_ENTRY), start, "opening the spatial offer via the menu")
	_walk_to_books(session)
	_open_books(session, "before-leaving")
	check(not session.can_save() and session.event_view().records.size() == 2 and session.state.stats.understanding == 0,
		"both original clues appear before any payment")
	check(session.choose("leave_bookstall").ok and session.continue_event().ok and session.acknowledge_result().ok
		and session.state.slot == 1 and not session.state.flags.bookstall_studied, "leaving the papers is free and allows later study")
	_open_books(session, "studying")
	var option := "copy_bookstall" if copy else "east_to_west"
	var result := session.choose(option, "paid-study")
	var duration := 2 if copy else 1
	var gain := 1 if copy else 2
	check(result.ok and result.delta.slots == duration and result.delta.stats.understanding == gain, "the chosen path gives the authored gain and cost")
	check(session.continue_event().ok and session.snapshot().flags.bookstall_studied, "complete the study and publish only one result")
	var completed := session.snapshot()
	check(session.choose(option, "paid-study").get("duplicate", false) and session.snapshot() == completed, "duplicate callbacks cannot double-charge")
	var restored := _escort_session()
	check(restored.restore(completed).ok and restored.snapshot() == completed and restored.acknowledge_result().ok, "keep both papers and the result through a safe snapshot")
	check(_interact(restored, "liu_zhiheng", "studied-revisit").get("action_id") == "meet_liu_zhiheng" and restored.acknowledge_result().ok,
		"reading the finished bookstall cannot repeat the gain")
	check(not restored.state.flags.mentor_lesson_heard and restored.state.slot == 1 + duration, "the town is a real alternative route to understanding")
	check(_move(restored, [827, 560]).ok, "return to the lane for the existing clues")
	_find_clues(restored)
	_at_apprentice(restored)
	check(_interact(restored, "su_ahe", "scholarly-sort").get("action_id") == "open_herb_delivery"
		and _option_enabled(restored, "sort_baskets"), "study and the two physical clues unlock the unchanged sorting action")
	check(restored.choose("sort_baskets").ok and restored.continue_event().ok and restored.acknowledge_result().ok
		and restored.state.flags.herb_delivery_sorted and restored.state.slot == 1 + duration, "the book route can finish the noon case at its chosen time")


func _test_late_study() -> void:
	var session := _escort_session()
	for _slot in range(6):
		check(session.select_action("rest_practice").ok and session.acknowledge_result().ok, "advance the normal calendar")
	_town_ready(session)
	_walk_to_books(session)
	_open_books(session, "late-books")
	check(session.state.day == 2, "the bookstall is a real option after the medicine deadline")
	var wrong := session.choose("west_to_east")
	check(wrong.ok and wrong.delta.slots == 1 and wrong.delta.stats.is_empty()
		and not session.state.flags.bookstall_studied, "a mistaken direction costs time while the task remains open")
	check(session.continue_event().ok and session.acknowledge_result().ok, "return to the town after a mistaken answer")
	_open_books(session, "second-reading")
	check(session.choose("east_to_west").ok and session.continue_event().ok and session.acknowledge_result().ok
		and session.state.stats.understanding == 2 and session.state.slot == 3, "a corrected second attempt can still earn the insight")
	_at_apprentice(session)
	check(_interact(session, "su_ahe", "closed-market").get("action_id") == "meet_su_ahe", "learning in town does not reopen its expired case")


func _test_bookstall_import() -> void:
	var previous: Dictionary = LoaderScript.new().load_pack(COMPANION_MANIFEST)
	var old := SparringSession.new()
	check(previous.ok and old.configure(previous.pack).ok, "load the previous companion chapter")
	_town_ready(old)
	_walk_to_books(old)
	check(_interact(old, "liu_zhiheng", "old-books").get("action_id") == "meet_liu_zhiheng", "the legacy action has a real walked receipt")
	var original := old.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/bookstall-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	check(store.save_session(old).ok, "write the real previous checkpoint")
	var current := _escort_session()
	check(store.has_save(current.pack) and store.load_session(current).ok, "the new chapter can read the old visit")
	var expected := original.duplicate(true)
	expected.flags.bookstall_studied = false
	check(current.snapshot() == expected and current.acknowledge_result().ok, "import changes only the new flag and the old result stays visible")
	_open_books(current, "new-books")
	check(current.cancel_event().ok, "closing a new book event returns control without a charge")
	check(store.load_session(old).ok and old.snapshot() == original, "the prior checkpoint remains identical")
	var folder := store.base_dir.path_join(old.pack.id)
	DirAccess.remove_absolute(folder.path_join("checkpoint_0.json"))
	DirAccess.remove_absolute(folder)
	DirAccess.remove_absolute(store.base_dir)


func _finish() -> void:
	print("CULTIVATION_ENGINE_BOOKSTALL_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
