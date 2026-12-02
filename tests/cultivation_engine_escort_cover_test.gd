extends "res://tests/cultivation_engine_journey_home_test.gd"

const CoverSession := preload("res://addons/cultivation_mode/escort_cover_session.gd")
const COVER_MANIFEST := "res://games/shu_escort_cover/game.json"
const COVER_ACTION := "drill_basket_cover"
const OPEN_DRILLS := "open_companion_drills"


func _run() -> void:
	var loaded := LoaderScript.new().load_pack(COVER_MANIFEST)
	var predecessor := LoaderScript.new().load_pack(HOME_MANIFEST)
	check(loaded.ok and predecessor.ok, "the new and previous editions load")
	if loaded.ok and predecessor.ok:
		town = loaded.pack
		_test_lesson_and_crossing()
		_test_legacy_drill_save(predecessor.pack)
		_test_first_hit_and_expiration()
	print("CULTIVATION_ENGINE_ESCORT_COVER_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _cover_session() -> CoverSession:
	var session := CoverSession.new()
	session.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	check(session.configure(town).ok, "the escort cover edition configures")
	return session


func _test_lesson_and_crossing() -> void:
	var session := _cover_session()
	if not _reach_mountain(session):
		check(false, "reach the mountain normally")
		return
	var initial := session.snapshot()
	_rejected(session, session.select_action(COVER_ACTION), initial, "direct calls cannot bypass the authored choice")
	check(session.select_action(OPEN_DRILLS).ok and not session.can_save(), "open the free lesson choice")
	var options: Array = session.event_view().get("options", [])
	check(options.size() == 3, "both lessons and the free exit are offered")
	for option: Dictionary in options:
		if option.id != "drill_later":
			check(option.enabled and option.forecast.stats.energy == -8 and option.forecast.duration == 1,
				"%s previews its exact training cost" % option.id)
	check(session.choose("drill_later").ok and session.continue_event().ok and session.acknowledge_result().ok
		and session.state.stats == initial.stats and session.state.slot == initial.slot,
		"postponing the choice spends no resources")
	if not (session.select_action(OPEN_DRILLS).ok and session.choose("drill_cover", "train-cover").ok):
		check(false, "choose the real cover lesson")
		return
	var trained := session.snapshot()
	check(trained.flags.companion_cover_learned and not trained.flags.companion_swap_learned
		and trained.counts[COVER_ACTION] == 1 and trained.slot == initial.slot + 1
		and trained.stats.energy == initial.stats.energy - 8,
		"cover charges once and grants only the chosen lesson")
	check(session.choose("drill_cover", "train-cover").ok and session.snapshot() == trained,
		"retrying the same selection does not spend resources again")
	check(session.continue_event().ok and session.acknowledge_result().ok and session.select_action(OPEN_DRILLS).ok,
		"reopen the settled lesson")
	var trained_options: Array = session.event_view().options
	check(trained_options[0].enabled and not trained_options[1].enabled, "the learned lesson locks while swap remains available")
	check(session.choose("drill_later").ok and session.continue_event().ok and session.acknowledge_result().ok,
		"leave the other lesson for later")
	var settled := session.snapshot()
	var forged := settled.duplicate(true)
	forged.flags.companion_cover_learned = false
	_rejected(session, session.restore(forged), settled, "a save cannot contradict its training record")
	check(session.select_action(SparringSession.START, "timber").ok, "enter the regular wooden trial")
	check(not session.battle.definition.skills.any(func(skill: Dictionary) -> bool: return skill.id == "cover"),
		"the ordinary wooden trial keeps its original skill list")
	check(session.battle.abandon().ok and session.finish_sparring(session.state.run_id, "timber").ok
		and session.acknowledge_result().ok and session.select_action("return_to_corridor").ok and session.acknowledge_result().ok,
		"return from the trial and descend at the last open time")
	_town_ready(session)
	_at_apprentice(session)
	if not (_interact(session, "su_ahe", "cover-inspection").ok and session.choose("review_baskets").ok
			and session.continue_event().ok and session.acknowledge_result().ok):
		check(false, "inspect the baskets through the actual delivery route")
		return
	check(_move(session, [1010, 560]).ok and _move(session, [940, 599]).ok
		and _interact(session, "bridge_post", "cover-post").ok, "approach the normal dispatch board")
	if not session.select_action(SparringSession.ESCORT_START, "cover-crossing").ok:
		check(false, "start the real first crossing")
		return
	var battle := session.battle
	check("cover" in battle.unit("tinglan").skills and "cover" not in battle.unit("jiang").skills
		and "swap" not in battle.unit("tinglan").skills, "only the trained companion brings cover")
	check(not battle.preview("tinglan", "cover", [2, 2]).ok, "cover needs an adjacent basket")
	check(battle.move_unit("jiang", [1, 3]).ok and battle.move_unit("tinglan", [2, 3]).ok,
		"make room for Tinglan beside the actual basket")
	var before := battle.snapshot()
	check(not battle.use_skill("tinglan", "cover", [3, 3]).ok and battle.snapshot() == before,
		"an empty tile consumes neither a turn nor the skill")
	var forecast := battle.forecast_round("tinglan", "cover", [2, 2])
	check(battle.forecast_round().objective_hp == 6 and forecast.get("objective_hp") == 9 and battle.snapshot() == before,
		"the potential action forecasts 9 durability without mutating the live board")
	check(battle.use_skill("tinglan", "cover", [2, 2]).ok and battle.state.objective.hp == 12
		and battle.state.objective.cover == 3 and battle.unit("tinglan").acted and not session.can_save(),
		"cover consumes Tinglan's action without applying premature damage")
	var result := battle.end_round()
	check(result.ok and battle.state.objective.hp == 9 and not battle.state.objective.has("cover")
		and result.events.any(func(event: Dictionary) -> bool: return event.get("absorbed") == 3),
		"one real blow loses three durability and consumes the shield")
	_test_relay_lesson(session)


func _test_relay_lesson(session: CoverSession) -> void:
	check(session.battle.abandon().ok and session.finish_sparring(session.state.run_id, "cover-crossing").ok
		and session.acknowledge_result().ok, "the first crossing can still end with a withdrawal")
	_leave_town(session)
	check(session.select_action(SparringSession.REPORT_CLOSE).ok and session.acknowledge_result().ok,
		"the original report opens the later relay")
	if session.relay_status(int(session.state.day)) == "wait_day":
		check(session.select_action("rest_practice").ok and session.acknowledge_result().ok,
			"wait for the next possible dispatch")
	_town_ready(session)
	_at_post(session, "cover-relay-post")
	if not session.select_action(SparringSession.RELAY_START, "cover-relay").ok:
		check(false, "the actual relay starts through its own dispatch")
		return
	check(session.battle.state.objective.hp == 8 and "cover" in session.battle.unit("tinglan").skills,
		"Tinglan also brings the lesson to the real lighter relay basket")


func _test_legacy_drill_save(previous_pack: Dictionary) -> void:
	var previous := Home.new()
	previous.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if not (previous.configure(previous_pack).ok and _reach_mountain(previous)
			and previous.select_action("drill_with_tinglan").ok and previous.acknowledge_result().ok):
		check(false, "perform the genuine v32 direct swap lesson")
		return
	var old := previous.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/escort-cover-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var session := _cover_session()
	var expected := old.duplicate(true)
	expected.flags.companion_cover_learned = false
	check(store.save_session(previous).ok and store.describe(session.pack).available and store.load_session(session).ok
		and session.snapshot() == expected, "a learned swap save keeps its exact original action receipt")
	check(session.select_action(OPEN_DRILLS).ok and session.choose("drill_cover").ok
		and session.continue_event().ok and session.acknowledge_result().ok
		and session.state.flags.companion_cover_learned and session.state.flags.companion_swap_learned,
		"the old save can spend another slot to master both skills")
	var current := session.snapshot()
	check(store.save_session(session).ok and store.load_session(session).ok and session.snapshot() == current
		and store.load_session(previous).ok and previous.snapshot() == old,
		"both editions reload their own untouched receipts")


func _test_first_hit_and_expiration() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SparringSession.ESCORT_PATH))
	data.skills.append(town.escort_cover_training.skill)
	data.units[0].pos = [1, 3]
	data.units[1].pos = [2, 3]
	data.units[1].skills.append("cover")
	data.units[3].pos = [0, 2]
	data.units[3].attack = {"effect": "shot", "label": "隔格来势", "range": 2, "move_range": 0,
		"damage": 4, "target": "objective"}
	var rules := SparringSession.Rules.new()
	check(rules.configure(data).ok and rules.use_skill("tinglan", "cover", [2, 2]).ok,
		"set up two hits on the basket in one round")
	var hits: Array = rules.end_round().get("events", []).filter(
		func(event: Dictionary) -> bool: return event.type == "damage" and event.target_id == "objective")
	check(hits.size() == 2 and hits[0].amount == 3 and hits[0].absorbed == 3
		and hits[1].amount == 4 and not hits[1].has("absorbed") and rules.state.objective.hp == 5,
		"only the first actual hit is reduced")
	data.units[2].attack.move_range = 0
	data.units[3].attack.range = 1
	check(rules.configure(data).ok and rules.use_skill("tinglan", "cover", [2, 2]).ok
		and rules.end_round().ok and rules.state.objective.hp == 12 and not rules.state.objective.has("cover"),
		"unused cover expires at the round boundary")
