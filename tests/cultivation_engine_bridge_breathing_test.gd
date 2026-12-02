extends "res://tests/cultivation_engine_bridge_reflection_test.gd"

const Breathing := preload("res://addons/cultivation_mode/bridge_breathing_session.gd")
const Partner := preload("res://addons/cultivation_mode/partner_opening_session.gd")
const PackLoader := preload("res://addons/cultivation_mode/partner_opening_pack_loader.gd")
const BRIDGE_BLOCK := [4, 3]


func _run() -> void:
	var loaded := PackLoader.new().load_pack(PackLoader.PARTNER_MANIFEST)
	check(loaded.ok, "the shared chapter loads")
	if loaded.ok:
		for paid: bool in [true, false]:
			_play_bridge(loaded.pack, paid)
	print("CULTIVATION_ENGINE_BRIDGE_BREATHING_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _play_bridge(pack: Dictionary, paid: bool) -> void:
	var run := Breathing.new()
	run.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if not (run.configure(pack).ok and run.select_action("talk_mentor").ok):
		check(false, "open the original mentor event")
		return
	for _step in 4:
		check(run.continue_event().ok, "advance the original mentor dialogue")
	check(run.choose("take_lesson" if paid else "return_to_practice").ok, "make the actual teaching choice")
	for _step in 3:
		check(run.continue_event().ok, "close the chosen teaching branch")
	check(run.acknowledge_result().ok and run.state.flags.mentor_lesson_accepted == paid
		and run.state.stats.energy == (92 if paid else 100) and run.state.slot == (1 if paid else 0),
		"derive the effect from the real time and energy settlement")
	check(not run.bridge_breathing_applies(SparringSession.START), "mountain trial retains its own rules")
	if not _enter_first_crossing(run, "breathing-first"):
		check(false, "reach formal dispatch after the real mentor event")
		return
	var first := run.battle
	var standing := first.unit("jiang")
	check(standing.guarded == paid and standing.get("opening_guard_label", "") == ("调息" if paid else "")
		and not first.unit("tinglan").guarded, "only Jiang receives the learned opening guard")
	var projected := first.forecast_round("jiang", "move", BRIDGE_BLOCK)
	check(projected.ok and projected.damage.get("jiang") == (1 if paid else 4)
		and projected.guard_absorbed.get("jiang", 0) == (3 if paid else 0), "preview the same real hit with both mentor choices")
	check(first.move_unit("jiang", BRIDGE_BLOCK).ok and first.end_round().ok
		and first.unit("jiang").hp == (15 if paid else 12) and not first.unit("jiang").guarded,
		"actual damage matches the preview and the guard expires on the next round")
	check(first.abandon().ok and run.finish_sparring(run.state.run_id, "breathing-first").action_id == SparringSession.ESCORT_CLOSE
		and run.acknowledge_result().ok, "the formal retreat settles normally")
	_leave_town(run)
	check(run.select_action(SparringSession.REPORT_CLOSE).ok and run.acknowledge_result().ok, "return to the original mentor report")
	var before := run.snapshot()
	var rehearsal := run.make_bridge_rehearsal(SparringSession.RELAY_START)
	check(rehearsal != null and rehearsal.unit("jiang").guarded == paid and run.snapshot() == before,
		"relay rehearsal applies the effect for free")
	if run.relay_status(int(run.state.day)) == "wait_day":
		check(run.rest_to_dawn(run.state.run_id, run.state.revision).ok and run.acknowledge_result().ok, "wait for the real dispatch date")
	_town_ready(run)
	_at_post(run, "breathing-relay-post")
	var old := Partner.new()
	old.swordbook_training = run.swordbook_training
	check(old.configure(pack).ok and old.restore(run.snapshot()).ok and run.restore(old.snapshot()).ok,
		"previous sessions can read and write the same save format")
	check(run.select_action(SparringSession.RELAY_START, "breathing-relay").ok, "start formal relay via the real post")
	if run.battle == null or rehearsal == null:
		return
	check(run.battle.unit("jiang") == rehearsal.unit("jiang"), "formal relay and rehearsal start with identical Jiang stance")
	check(run.battle.abandon().ok and run.finish_sparring(run.state.run_id, "breathing-relay").delta.slots == 1
		and run.state.flags.breathing_hint == paid, "the relay bills once and retains the original practice bonus")
	check(old.restore(run.snapshot()).ok and old.snapshot() == run.snapshot(), "the older edition can still read the result")
	check(run.start_new().ok and not run.bridge_breathing_applies(SparringSession.RELAY_START), "a new run clears the original learning flag")
