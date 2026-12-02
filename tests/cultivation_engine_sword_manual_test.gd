extends "res://tests/cultivation_engine_formation_trial_test.gd"

const ManualExamples := preload("res://addons/cultivation_mode/sword_manual_examples.gd")
const ManualSession := preload("res://addons/cultivation_mode/evening_tray_session.gd")
const CURRENT_MANIFEST := "res://games/shu_evening_tray/game.json"


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(CURRENT_MANIFEST)
	check(loaded.ok, "the same evening-tray pack loads")
	if loaded.ok:
		var session := ManualSession.new()
		session.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
		if session.configure(loaded.pack).ok:
			_check_examples(session)
			_check_practice(session)
		else:
			check(false, "the actual base and added blade moves configure")
	print("CULTIVATION_ENGINE_SWORD_MANUAL_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _check_examples(session: SparringSession) -> void:
	var before := session.snapshot()
	var techniques := session.sword_techniques()
	check(techniques.size() == 5 and techniques.has_all(["pine_wind", "listening_rain", "returning_tide", "rising_peak", "swift_swallow"]),
		"the five practice IDs come from validated encounter data")
	if techniques.size() != 5:
		return
	var manuals := ManualExamples.new()
	var pine := manuals.show_example("pine_wind", techniques.pine_wind, false)
	check(not pine.is_empty() and pine.incoming == 6 and pine.after == 3 and _damage_in(pine) == 4,
		"Songfeng shows the real damage and guard reduction")
	var pierce := manuals.show_example("listening_rain", techniques.listening_rain, false)
	var stop := manuals.show_example("listening_rain", techniques.listening_rain, true)
	check(not pierce.is_empty() and not stop.is_empty() and pierce.cells.size() == 2 and stop.cells.size() == 1
		and _damage_in(pierce) == 8 and _damage_in(stop) == 4, "a real blocking stone shortens Cloud Piercer's two-cell path")
	var push := manuals.show_example("returning_tide", techniques.returning_tide, false)
	var shorter := manuals.show_example("returning_tide", techniques.returning_tide, true)
	check(_push_in(push) == [4, 2] and _push_in(shorter) == [3, 2],
		"the same obstacle rule moves the displayed knockback landing")
	var peak := manuals.show_example("rising_peak", techniques.rising_peak, false)
	check(not peak.is_empty() and peak.incoming == 6 and peak.after == 0 and _damage_in(peak) == 2,
		"Rising Peak interrupts the real projected strike")
	var sweep := manuals.show_example("swift_swallow", techniques.swift_swallow, false)
	var blocked := manuals.show_example("swift_swallow", techniques.swift_swallow, true)
	check(not sweep.is_empty() and not blocked.is_empty() and sweep.cells.size() == 3 and blocked.cells.size() == 2
		and _damage_in(sweep) == 12 and _damage_in(blocked) == 8, "the actual sweep loses one target when the shoulder cell is blocked")
	check(session.snapshot() == before and session.battle == null, "book examples have zero cost and cannot start a live match")
	techniques.pine_wind.damage = 100
	check(session.sword_techniques().pine_wind.damage == 4, "book details cannot mutate the real skill definition")


func _check_practice(session: SparringSession) -> void:
	if not _reach_mountain(session):
		check(false, "reach the normal training ground")
		return
	var ready := session.snapshot()
	check(int(ready.counts.get("listening_rain", 0)) == 0, "an unread style begins untrained")
	if not _practice(session, "listening_rain"):
		check(false, "complete the ordinary charged practice")
		return
	var trained := session.snapshot()
	check(trained.counts.listening_rain == 1 and trained.stats.energy == ready.stats.energy - 22 and trained.stats.sword == 10,
		"the practice returns the original count and actual effects")
	check(session.select_action(SparringSession.DUEL_START, "manual-check").ok and "pierce" in session.battle.unit("jiang").skills
		and "swift_swallow_sweep" not in session.battle.unit("jiang").skills, "real combat agrees with the displayed learned state")
	check(session.battle.abandon().ok and session.finish_sparring(trained.run_id, "manual-check").ok and session.acknowledge_result().ok,
		"leave the ordinary duel")
	for practice: String in ["pine_wind", "returning_tide", "rising_peak"]:
		check(_practice(session, practice), "use the ordinary action to reduce available energy")
	var tired := session.snapshot()
	var action: Dictionary = session.available_actions(true).filter(func(item: Dictionary) -> bool: return item.id == "swift_swallow").front()
	check(not action.enabled and "精力" in action.reason and tired.stats.energy == 12,
		"the authoritative forecast hides unavailable growth and explains the energy gate")
	_rejected(session, session.select_action("swift_swallow"), tired, "an unavailable style cannot charge or unlock")
	check(session.start_new().ok and session.state.counts.is_empty(), "the book count readback naturally resets with a new run")


func _damage_in(example: Dictionary) -> int:
	var damage := 0
	for event: Dictionary in example.get("events", []):
		if event.type == "damage":
			damage += int(event.amount)
	return damage


func _push_in(example: Dictionary) -> Array:
	for event: Dictionary in example.get("events", []):
		if event.type == "push":
			return event.to
	return []
