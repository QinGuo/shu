extends "res://tests/cultivation_engine_town_delivery_test.gd"

const SparringSession = preload("res://addons/cultivation_mode/sparring_session.gd")
const BRIDGE_MANIFEST := "res://games/shu_bridge_escort/game.json"


func _run() -> void:
	var loaded: Dictionary = LoaderScript.new().load_pack(BRIDGE_MANIFEST)
	check(loaded.ok, "bridge pack loads: " + str(loaded.get("errors", [])))
	if loaded.ok:
		town = loaded.pack
		_test_escort(false)
		_test_escort(true)
	_finish()


func _escort_session() -> SparringSession:
	var session := SparringSession.new()
	var configured := session.configure(town)
	check(configured.ok, "escort uses the existing cultivation session: " + str(configured.get("reason", "")))
	return session


func _test_escort(trained: bool) -> void:
	var session := _escort_session()
	if trained:
		check(session.select_action("talk_mentor").ok, "open the mentor conversation")
		for _line in range(4):
			check(session.continue_event().ok, "continue to the mentor choice")
		check(session.choose("take_lesson").ok, "obtain the understanding needed to sort by marks")
		for _line in range(3):
			check(session.continue_event().ok, "finish the lesson dialogue")
		check(session.acknowledge_result().ok, "close the lesson")
		check(session.select_action("go_to_mountain").ok and session.acknowledge_result().ok, "visit the training ground for an existing sword form")
		check(session.select_action("returning_tide").ok, "practise the pushing form")
		var cue := session.pending_presentation()
		check(session.finish_presentation(cue.run_id, cue.operation_id).ok and session.acknowledge_result().ok, "the form completes before leaving")
		check(session.select_action("return_to_corridor").ok and session.acknowledge_result().ok, "return to the corridor to leave for town")
	_town_ready(session)
	check(session.available_actions().all(func(action: Dictionary) -> bool: return action.id != SparringSession.ESCORT_START), "the bridge does not appear as a generic menu action")
	var before := session.snapshot()
	_rejected(session, session.select_action(SparringSession.ESCORT_START), before, "starting the escort away from the post")
	check(_move(session, [940, 599]).ok and _interact(session, "bridge_post", "read-before").ok, "walk over and read the post before inspection")
	before = session.snapshot()
	_rejected(session, session.select_action(SparringSession.ESCORT_START), before, "dispatching an uninspected basket")
	check(session.acknowledge_result().ok, "close the post notice")
	_find_clues(session)
	_at_apprentice(session)
	check(_interact(session, "su_ahe", "delivery").get("action_id") == "open_herb_delivery", "the actual timed inspection has opened")
	var choice := "sort_baskets" if trained else "review_baskets"
	check(session.choose(choice).ok and session.continue_event().ok and session.acknowledge_result().ok, "complete the chosen inspection")
	if not session.snapshot().flags.herb_delivery_done:
		return
	check(_move(session, [1010, 560]).ok and _move(session, [940, 599]).ok, "follow the lane to the dispatch post")
	check(_interact(session, "bridge_post", "read-later").ok and session.acknowledge_result().ok, "the offer can be postponed")
	before = session.snapshot()
	_rejected(session, session.select_action(SparringSession.ESCORT_START), before, "starting after closing the notice")
	check(_interact(session, "bridge_post", "read-for-dispatch").ok, "read the notice again")
	before = session.snapshot()
	_rejected(session, session.select_action(SparringSession.ESCORT_PASS), before, "bypassing the encounter with a direct settlement")
	check(session.select_action(SparringSession.ESCORT_START, "dispatch").ok and session.battle != null, "enter the bridge straight from the post")
	if session.battle == null:
		return
	var active := session.snapshot()
	check(active.slot == before.slot and active.stats == before.stats and active.journal == before.journal, "crossing begins without a clock change or fabricated receipt")
	check(not session.can_save() and not session.restore(before).ok, "keep the in-progress board out of the checkpoint")
	_rejected(session, session.finish_sparring(active.run_id, "dispatch"), active, "settling the unfinished board")
	var battle := session.battle
	var expected_position := [1, 2] if trained else [2, 2]
	check(battle.snapshot().objective.pos == expected_position, "inspection choice changes the protected basket position")
	check(([2, 2] in battle.definition.obstacles) == trained, "the sheltered route has an extra stone railing")
	check(("push" in battle.unit("jiang").skills) == trained, "the town board inherits the completed mountain practice")
	if trained:
		check(battle.end_round().ok and battle.snapshot().objective.hp == 12, "the railing buys one round before the attacker can reach the basket")
		check(battle.end_round().ok and battle.snapshot().phase == "won", "the sheltered basket endures the crossing")
	else:
		check(battle.end_round().ok and battle.end_round().ok and battle.snapshot().phase == "lost", "an undefended basket on the open bridge can be lost")
	var result := session.finish_sparring(before.run_id, "dispatch")
	var expected_action := SparringSession.ESCORT_PASS if trained else SparringSession.ESCORT_CLOSE
	var settled := session.snapshot()
	check(result.get("action_id") == expected_action and result.get("delta", {}).get("slots") == 1, "exactly one hour settles the correct story result")
	check(settled.scene == "shanxia_town" and settled.exploration == before.exploration, "settlement returns to the same physical point")
	check(settled.flags.escort_resolved and settled.flags.escort_delivered == trained and not settled.flags.sparring_passed, "the town outcome persists without awarding mountain practice")
	check(session.finish_sparring(before.run_id, "dispatch").get("duplicate", false) and session.snapshot() == settled, "replaying the completion does not double-charge")
	var restored := _escort_session()
	check(restored.restore(settled).ok and restored.snapshot() == settled and restored.battle == null, "checkpoint validation round-trips the settled crossing")
	check(restored.acknowledge_result().ok and _interact(restored, "bridge_post", "return-to-post").ok, "the same post stays readable after reload")
	before = restored.snapshot()
	_rejected(restored, restored.select_action(SparringSession.ESCORT_START), before, "taking a second basket after settlement")
	check(restored.acknowledge_result().ok and _move(restored, [160, 560]).ok and _move(restored, [160, 260]).ok, "cross back to the town exit")
	check(_interact(restored, "mountain_exit", "return-to-mountain").ok and restored.acknowledge_result().ok, "use the normal walk-out to the corridor")
	var reports := restored.available_actions().filter(func(action: Dictionary) -> bool: return str(action.id).begins_with("escort_report_"))
	var report := SparringSession.REPORT_PASS if trained else SparringSession.REPORT_CLOSE
	check(reports.size() == 1 and reports[0].id == report and reports[0].enabled, "only the recorded outcome can be reported")
	var reported := restored.select_action(report)
	check(reported.get("delta", {}).get("slots") == 0 and restored.snapshot().flags.escort_reported, "report back for free using the original session")
	check(restored.acknowledge_result().ok and restored.available_actions().all(func(action: Dictionary) -> bool: return not str(action.id).begins_with("escort_report_")), "a completed report does not occupy the action list")


func _finish() -> void:
	print("CULTIVATION_ENGINE_BRIDGE_ESCORT_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
