extends "res://tests/cultivation_engine_bridge_formation_test.gd"

const Relay := preload("res://scripts/formation_skirmish/relay_formation_session.gd")
const DayPlan := preload("res://addons/cultivation_mode/day_plan.gd")
const COVER_STEPS: Array[String] = ["go_to_mountain", "drill_basket_cover", "return_to_corridor"]
const COVER_CELLS: Array[Vector2i] = [Vector2i(2, 3), Vector2i(1, 2)]
const RELAY := SparringSession.RELAY_START
const SECOND_OP := "hex-second-bridge"


func _run() -> void:
	var pack := PackLoader.new().load_pack(PackLoader.PARTNER_MANIFEST)
	check(pack.ok, "load the original shared chapter")
	if pack.ok:
		_verify_relay(pack.pack)
	print("CULTIVATION_ENGINE_RELAY_FORMATION: %d checks, %d failures" % [checks, failures])
	quit(int(failures > 0))


func _verify_relay(pack: Dictionary) -> void:
	var previous := _runner(pack, false)
	if previous == null or not _enter_first_crossing(previous, OP):
		check(false, "reach the first dispatch through normal play")
		return
	var first := previous.bridge_formation
	first.abandon()
	if not (previous.finish_sparring(previous.state.run_id, OP).ok and previous.acknowledge_result().ok):
		check(false, "record a real first retreat")
		return
	var run := Relay.new()
	run.swordbook_training = previous.swordbook_training
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/hex-relay-%d" % OS.get_process_id()
	if not (store.save_session(previous).ok and run.configure(pack).ok and store.load_session(run).ok):
		check(false, "the older chapter's checkpoint restores unchanged")
		return
	check(run.snapshot() == previous.snapshot() and run.relay_day() == 2, "relay carries the original day and first receipt")
	check(run.make_formation_rehearsal(RELAY) == null, "no rehearsal before returning to the mentor")
	_at_post(run, "before-mentor")
	var early := run.snapshot()
	_rejected(run, run.select_action(RELAY), early, "dispatch before the original report")
	check(run.acknowledge_result().ok, "close the premature dispatch notice")
	_leave_town(run)
	if not run.select_action(SparringSession.REPORT_CLOSE).ok:
		check(false, "complete the original withdrawal report")
		return
	var comparison := _compare_lesson(run)
	if comparison.is_empty():
		return
	if not _learn_lesson(run):
		check(false, "learn through the real choice and return to the corridor")
		return
	var learned := run.make_formation_rehearsal(RELAY)
	check(learned != null and learned.units[1].cover and DayPlan.new().rehearsal_after_plan(run, COVER_STEPS, RELAY, _build_trial).is_empty(),
		"the earned lesson appears in the actual practice and the loan ceases")
	if run.relay_status(int(run.state.day)) == "wait_day":
		check(run.rest_to_dawn(run.state.run_id, run.state.revision).ok and run.acknowledge_result().ok, "wait for the actual date")
	_town_ready(run)
	_at_post(run, "real-relay-post")
	var post := run.snapshot()
	if not run.select_action(RELAY, SECOND_OP).ok:
		check(false, "begin the formal auto relay from the actual post")
		return
	var battle := run.bridge_formation
	check(battle != null and run.battle == null and battle.units[1].cell == Vector2i(3, 3)
		and battle.units[4].hp == 8, "formal play uses the same forward ally and light basket")
	check(battle.deploy(1, COVER_CELLS[1]) and not run.can_save(), "same setup as rehearsal with no mid-fight save")
	var forecast := battle.opening_forecast()
	var forecast_hit: Dictionary = forecast[1].actions[0]
	check(forecast[1].after == 5 and forecast_hit.cover == {"name": "听岚", "amount": 3}
		and battle.units[4].hp == 8 and battle.settlement().teamwork.cover_uses == 0,
		"live relay preview marks a real cover without spending the trained ability")
	battle.advance()
	check(forecast_hit in battle.advance() and battle.units[4].hp == 5, "beat two produces exactly the shown cover and durability")
	_play_out(battle)
	check(battle.settlement() == comparison, "the exact forecast reproduces the actual board result after real training")
	var settled := run.finish_sparring(post.run_id, SECOND_OP)
	check(settled.get("action_id") == SparringSession.RELAY_PASS and settled.get("delta", {}).get("slots") == 1
		and settled[Reflection.FACTS].basket_hp == 5 and settled[Reflection.FACTS].absorbed == 3
		and run.state.exploration == post.exploration, "give the common settlement the genuine 5/8 relay result")
	var saved := run.snapshot()
	check(run.finish_sparring(post.run_id, SECOND_OP).get("duplicate", false) and run.snapshot() == saved, "relay charges once")
	check(run.acknowledge_result().ok, "return to the street after delivery")
	_leave_town(run)
	check(run.select_action(SparringSession.RELAY_REPORT_PASS).ok and run.acknowledge_result().ok, "the actual relay report opens")
	check(store.save_session(run).ok and store.load_session(previous).ok and previous.snapshot() == run.snapshot(),
		"earlier builds can read the auto relay and its receipt without a migration")
	_lose_relay(run, post)


func _compare_lesson(run: Relay) -> Dictionary:
	var stood := run.snapshot()
	var own := run.make_formation_rehearsal(RELAY)
	var projection := DayPlan.new().rehearsal_after_plan(run, COVER_STEPS, RELAY, _build_trial)
	check(own != null and not projection.is_empty(), "preview both the current and projected learned decks after reporting")
	if own == null or projection.is_empty():
		return {}
	var loan: Escort.BridgeFormation = projection.battle
	var cost: Dictionary = projection.rows[1].receipt.delta
	check(own.units[1].cell == Vector2i(3, 3) and loan.units[1].cell == own.units[1].cell and cost.slots == 1
		and cost.stats.energy == -8, "preserve the relay placement and show the actual tuition")
	var current := own.trial_copy(COVER_CELLS) as Escort.BridgeFormation
	var hypothetical := loan.trial_copy(COVER_CELLS) as Escort.BridgeFormation
	var own_opening := current.opening_forecast()
	var earned_opening := hypothetical.opening_forecast()
	check(own_opening[1].after == 2 and earned_opening[1].after == 5
		and not own_opening[1].actions[0].has("cover"), "same relay layout shows why a real learned cover saves three")
	_play_out(current)
	_play_out(hypothetical)
	check(current.units[4].hp == 2 and hypothetical.units[4].hp == 5 and hypothetical.settlement().teamwork.absorbed == 3,
		"with identical placement the learned technique saves three durability")
	check(run.snapshot() == stood and own.tick == 0 and loan.tick == 0, "comparing never advances the real Session or mutates templates")
	return hypothetical.settlement()


func _build_trial(source: Relay, encounter: String) -> RefCounted:
	return source.make_formation_rehearsal(encounter)


func _learn_lesson(run: Relay) -> bool:
	var before := run.snapshot()
	return run.acknowledge_result().ok and run.select_action("go_to_mountain").ok and run.acknowledge_result().ok \
		and run.select_action("open_companion_drills").ok and run.choose("drill_cover").ok \
		and run.continue_event().ok and run.acknowledge_result().ok \
		and run.select_action("return_to_corridor").ok and run.acknowledge_result().ok \
		and run.state.stats.energy == before.stats.energy - 8 and run.state.counts.drill_basket_cover == 1


func _lose_relay(run: Relay, post: Dictionary) -> void:
	if not (run.restore(post).ok and run.select_action(RELAY, SECOND_OP).ok):
		check(false, "replay from the original safe dispatch point")
		return
	var battle := run.bridge_formation
	check(battle.deploy(0, Vector2i(0, 0)) and battle.deploy(1, Vector2i(1, 0)), "leave the light basket exposed")
	_play_out(battle)
	var result := run.finish_sparring(post.run_id, SECOND_OP)
	check(result.get("action_id") == SparringSession.RELAY_CLOSE and result.get("delta", {}).get("slots") == 1
		and result[Reflection.FACTS].outcome == "defeat" and result[Reflection.FACTS].basket_hp == 0,
		"a real defeat keeps the original alternate result")
	check(run.acknowledge_result().ok, "return to the original context after defeat")
	_leave_town(run)
	check(run.select_action(SparringSession.RELAY_REPORT_CLOSE).ok and run.acknowledge_result().ok,
		"report the alternate route")
