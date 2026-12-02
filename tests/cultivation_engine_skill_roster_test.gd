extends "res://tests/cultivation_engine_knot_practice_test.gd"

const Roster := preload("res://addons/cultivation_mode/skill_roster_session.gd")


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(REFLECTION_MANIFEST)
	check(loaded.ok, "the current journey pack opens")
	if loaded.ok:
		town = loaded.pack
		_test_skill_roster()
	print("CULTIVATION_ENGINE_SKILL_ROSTER_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _test_skill_roster() -> void:
	var previous := _knot_session()
	if not (_reach_mountain(previous) and _practice(previous, "pine_wind")):
		check(false, "prepare an actual v38 checkpoint with a settled sword lesson")
		return
	var run := Roster.new()
	run.swordbook_training = previous.swordbook_training
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/skill-roster-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not (run.configure(town).ok and store.save_session(previous).ok and store.load_session(run).ok):
		check(false, "read the previous edition through the shared store")
		return
	var before := run.snapshot()
	var pages := run.skill_roster()
	check(before == previous.snapshot() and run.snapshot() == before and run.battle == null,
		"inspection preserves the exact v38 checkpoint and starts no battle")
	check(pages.size() == 3, "unknown formation and relay stay outside the opening roster")
	if pages.size() != 3:
		return
	check(pages[2].id == SparringSession.DUEL_START and pages[2].members.size() == 1,
		"only Jiang joins the duel on the player side")
	var trial: Dictionary = pages[0]
	var escort: Dictionary = pages[1]
	check("松风剑" in trial.members[0].known and "松风剑" in pages[2].members[0].known,
		"settled sword practice already changes both lineups")
	check(_find_lesson(trial.members[1], "drill_basket_cover").is_empty(),
		"cover is outside the regular wooden trial")
	var cover := _find_lesson(escort.members[1], "drill_basket_cover")
	check(cover.get("costs", {}).get("energy") == 8 and cover.get("duration") == 1,
		"the escort lesson advertises its real cost")
	var known_before: Array = trial.members[0].known.duplicate()
	trial.members[0].known.clear()
	check(run.skill_roster()[0].members[0].known == known_before,
		"returned display data cannot alter the current skill list")
	if not (run.select_action("open_companion_drills").ok and run.choose("drill_cover").ok
			and run.continue_event().ok and run.acknowledge_result().ok):
		check(false, "choose the actual cover lesson")
		return
	pages = run.skill_roster()
	check("护篓" in pages[1].members[1].known and _find_lesson(pages[1].members[1], "drill_basket_cover").is_empty()
		and "护篓" not in pages[0].members[1].known and not run.state.flags.companion_swap_learned,
		"the receipt moves only the trained move to the relevant active lineup")
	var trained := run.snapshot()
	check(store.save_session(run).ok and store.load_session(previous).ok and previous.snapshot() == trained,
		"v38 reads the exact updated checkpoint")
	check(run.select_action(SparringSession.START, "roster-trial").ok,
		"start the normal trial with the projected skills")
	if run.battle != null:
		for member: Dictionary in pages[0].members:
			var names: Array = run.battle.definition.skills.filter(
				func(skill: Dictionary) -> bool: return skill.id in run.battle.unit(member.id).skills).map(
				func(skill: Dictionary) -> String: return skill.label)
			check(member.known == names, "the projected member list equals the actual loaded battle")


func _find_lesson(member: Dictionary, practice: String) -> Dictionary:
	for lesson: Dictionary in member.lessons:
		if lesson.id == practice:
			return lesson
	return {}
