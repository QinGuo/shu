extends "res://tests/cultivation_engine_town_walk_test.gd"

const DELIVERY_MANIFEST := "res://games/shu_town_delivery/game.json"
const WalksContract = preload("res://addons/cultivation_mode/walks_contract.gd")


func _run() -> void:
	var loader = LoaderScript.new()
	var loaded: Dictionary = loader.load_pack(DELIVERY_MANIFEST)
	check(loaded.ok, "the timed town pack loads: " + str(loaded.get("errors", [])))
	if not loaded.ok:
		_finish()
		return
	town = loaded.pack
	base_dir = "user://test_runs/noon-delivery-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	_test_window_contract(loader)
	_test_window_positions()
	_test_review_route()
	_test_trained_route()
	_test_late_arrival()
	_finish()


func _test_window_contract(loader: RefCounted) -> void:
	for defect: String in ["range", "day", "flag", "paid_entry", "choice_bypass"]:
		var fixture: Dictionary = town.duplicate(true)
		var window: Dictionary = fixture.walks.scenes.shanxia_town.interactions.su_ahe.event_window
		match defect:
			"range": window.last_slot = 6
			"day": window.day = 0
			"flag": window.resolved_flag = "undeclared_flag"
			"paid_entry": fixture.actions.open_herb_delivery.duration = 1
			"choice_bypass": fixture.events.herb_delivery.nodes.delivery_choice.options[0].action = "open_herb_delivery"
		check(not loader.validate(fixture).is_empty(), "rejects an invalid window contract: " + defect)


func _test_window_positions() -> void:
	var contract := WalksContract.new()
	var item: Dictionary = contract.interaction(town, "su_ahe")
	var window: Dictionary = item.event_window
	var cases := [
		[1, 0, WalksContract.WindowPosition.BEFORE],
		[1, 1, WalksContract.WindowPosition.OPEN],
		[1, 3, WalksContract.WindowPosition.OPEN],
		[1, 4, WalksContract.WindowPosition.AFTER],
		[2, 1, WalksContract.WindowPosition.AFTER],
	]
	for sample: Array in cases:
		var time := {"day": sample[0], "slot": sample[1], "flags": {}}
		var position := contract.window_position(time, window)
		check(position == sample[2], "journal clock classifies day %d slot %d" % [time.day, time.slot])
		check((contract.action_for(town, time, item) == window.action) == (position == WalksContract.WindowPosition.OPEN),
			"journal clock agrees with actual event routing")


func _test_review_route() -> void:
	var session := _new(town)
	_town_ready(session)
	_find_clues(session)
	_at_apprentice(session)
	var before: Dictionary = session.snapshot()
	var opened: Dictionary = _interact(session, "su_ahe", "first-inspection")
	check(opened.get("action_id", "") == "open_herb_delivery" and opened.get("delta", {}).get("slots") == 0, "the first open slot offers the apprentice event for free")
	check(not session.can_save() and _option_enabled(session, "review_baskets") and not _option_enabled(session, "sort_baskets"), "clues alone leave the trained choice locked")
	var entered: Dictionary = session.snapshot()
	_rejected(session, session.choose("sort_baskets"), entered, "an untrained attempt to sort")
	var answer: Dictionary = session.choose("review_baskets", "review-choice")
	check(answer.get("ok", false) and answer.after.slot == before.slot + 1, "the ordinary route uses one hour")
	check(session.continue_event().ok and session.acknowledge_result().ok, "the ordinary outcome returns control to the town")
	check(session.snapshot().flags.herb_delivery_done and not session.snapshot().flags.herb_delivery_sorted, "ordinary review has its own persistent outcome")
	check(_interact(session, "su_ahe", "visit-after-review").get("action_id", "") == "meet_su_ahe", "an early event cannot repeat after resolution")


func _test_trained_route() -> void:
	var session := _new(town)
	check(session.select_action("talk_mentor").ok, "start the original mentor scene")
	for opening_line: int in range(4):
		check(session.continue_event().ok, "advance mentor line %d" % opening_line)
	check(session.choose("take_lesson").ok, "existing lesson grants the understanding required by the market")
	for lesson_line: int in range(3):
		check(session.continue_event().ok, "finish mentor line %d" % lesson_line)
	check(session.acknowledge_result().ok and session.select_action("rest_practice").ok and session.acknowledge_result().ok, "another mountain activity uses the second slot")
	_town_ready(session)
	check(session.snapshot().slot == 3, "the last valid arrival is noon")
	_at_apprentice(session)
	var before: Dictionary = session.snapshot()
	_rejected(session, session.select_action("open_herb_delivery"), before, "the menu cannot start a spatial event")
	check(_interact(session, "su_ahe", "noon-opening").ok and not _option_enabled(session, "sort_baskets"), "the apprentice opens at noon while understanding alone leaves the trained choice locked")
	check(session.choose("visit_street").ok and session.continue_event().ok and session.acknowledge_result().ok, "leaving the choice returns to the street")
	check(not session.snapshot().flags.herb_delivery_done and session.snapshot().slot == 3, "leaving early sets no resolution and takes no time")
	check(_move(session, [1010, 560]).ok, "return to the open main lane")
	_find_clues(session)
	_at_apprentice(session)
	check(_interact(session, "su_ahe", "noon-reopened").ok and _option_enabled(session, "sort_baskets"), "both clues and understanding unlock the extra choice")
	var sorted: Dictionary = session.choose("sort_baskets", "sort-choice")
	check(sorted.get("ok", false) and sorted.get("delta", {}).get("slots") == 0, "sorting by the marks can finish before the window closes")
	check(session.continue_event().ok, "the merchant takes back his basket in the narrated outcome")
	var resolution: Dictionary = session.snapshot()
	check(resolution.flags.herb_delivery_done and resolution.flags.herb_delivery_sorted and resolution.slot == 3, "the trained outcome is recorded once")
	check(session.choose("sort_baskets", "sort-choice").get("duplicate", false) and session.snapshot() == resolution, "replaying the effect does not settle a second time")
	var store = StoreScript.new()
	store.base_dir = base_dir
	var restored := _new(town)
	check(store.save_session(session).ok and store.load_session(restored).ok and restored.snapshot() == resolution, "save and load preserve clues, outcome, time and location")
	check(restored.acknowledge_result().ok and _interact(restored, "su_ahe", "visit-after-sort").get("action_id", "") == "meet_su_ahe", "no repeat reward is possible after a reload")
	var forged: Dictionary = resolution.duplicate(true)
	forged.receipts["noon-opening"].result.before.slot = 4
	_rejected(restored, restored.restore(forged), restored.snapshot(), "a receipt for opening after noon is invalid")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(base_dir.path_join(town.id).path_join("checkpoint_0.json")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(base_dir.path_join(town.id)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(base_dir))


func _test_late_arrival() -> void:
	var session := _new(town)
	for _slot: int in range(3):
		check(session.select_action("rest_practice").ok and session.acknowledge_result().ok, "rest advances one mountain slot before travel")
	_town_ready(session)
	_at_apprentice(session)
	var before: Dictionary = session.snapshot()
	var response := _interact(session, "su_ahe", "late-visit")
	check(before.slot == 4 and response.get("action_id", "") == "meet_su_ahe" and "已经收簿" in response.get("message", ""), "arriving after noon finds the market closed without blocking ordinary street play")
	check(session.acknowledge_result().ok and _move(session, [1010, 560]).ok and _move(session, [160, 560]).ok and _move(session, [160, 260]).ok, "a late arrival can still walk to the exit")
	check(_interact(session, "mountain_exit", "late-return").ok and session.snapshot().scene == "tingyu_corridor", "the original return loop remains available")


func _find_clues(session: RefCounted) -> void:
	check(_move(session, [338, 562]).ok and _interact(session, "luo_songnian", "basket-clue").get("delta", {}).get("slots", -1) == 0 and session.acknowledge_result().ok, "observing the merchant's basket costs no time")
	check(_move(session, [710, 560]).ok and _interact(session, "street_sign", "sign-clue").get("delta", {}).get("slots", -1) == 0 and session.acknowledge_result().ok, "reading the notice costs no time")


func _at_apprentice(session: RefCounted) -> void:
	check(_move(session, [1010, 560]).ok and _move(session, [1085, 530]).ok, "walk to the apprentice around the stalls")


func _option_enabled(session: RefCounted, id: String) -> bool:
	for option: Dictionary in session.event_view().get("options", []):
		if option.id == id:
			return option.enabled
	return false


func _finish() -> void:
	print("CULTIVATION_ENGINE_TOWN_DELIVERY_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
