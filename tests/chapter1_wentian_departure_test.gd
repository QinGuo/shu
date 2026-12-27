extends SceneTree

## Use an isolated XDG_DATA_HOME. Run once, or in two clean processes sharing
## that directory with -- write, then -- read. Battle victory is a fixture.
const Main := preload("res://scenes/chapter1.tscn")
const Loader := preload("res://addons/cultivation_mode/partner_opening_pack_loader.gd")
const Session := preload("res://scripts/chapter1/chapter1_session.gd")
const Store := preload("res://addons/cultivation_mode/save_store.gd")
const Journey := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
var checks := 0
var failures := 0
var pack: Dictionary


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _settle() -> void:
	for i in 4:
		await process_frame


func _continue_at(dir: String) -> Node:
	var v = Main.instantiate()
	v.save_base_dir = dir
	v.save_slots_dir = dir + "/rolls"
	v.city_save_prefix = dir + "/city"
	v.legacy_path = dir + "/legacy.json"
	root.add_child(v)
	await _settle()
	var btn := v.find_child("ReleaseContinueBtn", true, false) as Button
	_check(btn != null and not btn.disabled, "title can continue " + dir)
	if btn != null:
		btn.pressed.emit()
		await _settle()
	return v


func _write(ten: bool, dir: String) -> void:
	var session := Session.new()
	_check(session.configure(pack).ok, "configure")
	session.enable_journey_mode()
	session.state.scene = "back_mountain"
	session.state.flags.merge({
		"campaign_ten_chapter": ten, "ch0_completed": ten, "journey_initiated": true,
		"courtyard_human_won": true, "ch2_workshop_resolved": ten,
	}, true)
	_check(session.select_action("begin_wentian_boss_trial").ok, "begin formal Wentian trial")
	if not session.is_wentian_boss_active():
		return
	session.wentian_boss_board.outcome = "胜"
	var fact := {"kind": "dodge", "beat": 7, "actor": "江砚秋", "target": "玄霄", "damage": 0}
	_check(session.finish_wentian_boss("", fact).ok and session.acknowledge_result().ok, "settle once")
	var store := Store.new()
	store.base_dir = dir
	_check(store.save_session(session).ok, "checkpoint after victory")
	var silver := int(session.state.stats.silver)
	var expected := ["story_depart_shushan", "story_arrive_chengdu"]
	if ten:
		expected = ["story_ch3_m3_flashback", "story_ch3_l3_departure_tea", "story_ch3_s4_fengliu_knife", "story_ch4_arrive_chengdu"]
	var v = await _continue_at(dir)
	for sid: String in expected:
		var ov = v._story_theatre_overlay
		_check(is_instance_valid(ov) and not is_instance_valid(v._active_city_host), "pending scene " + sid)
		if not is_instance_valid(ov):
			break
		var actual := str(ov._scene_def.get("scene_id", ov._scene_id))
		_check(actual == sid, "expected %s, got %s" % [sid, actual])
		if sid == expected.front():
			var last_line := str(ov._beats.back().text)
			_check("第7拍" in last_line and "江砚秋让开" in last_line, "restored battle witness " + last_line)
			_check(not Journey.apply_story_choice("story_arrive_chengdu", -1, v._session.state).ok, "cannot skip departure")
		if sid == "story_ch3_s4_fengliu_knife":
			_check(Journey.compute_status(v._session.state).chapter == 3, "knife belongs to chapter three")
		if sid == expected.back():
			_check(int(v._session.state.stats.silver) == silver + 120, "exactly 120 travel money")
			_check(not v._session.state.flags.journey_chengdu_arrived, "not arrived before the final line")
		for i in 22:
			if ov._typing_done and ov._beat_idx == ov._beats.size() - 1:
				break
			ov._advance_or_finish_typing()
		await _settle()
		var pick := "StoryChoiceBtn_0" if not ov._scene_def.get("choices", []).is_empty() else "StoryFinishButton"
		var choice := ov.find_child(pick, true, false) as Button
		_check(choice != null and choice.is_visible_in_tree(), "story action " + sid)
		if choice == null:
			break
		choice.pressed.emit()
		var follow = v._story_theatre_overlay
		ov.scene_completed.emit(ov._scene_id, 0)
		_check(v._story_theatre_overlay == follow, "stale click leaves next scene open")
		await _settle()
		var stats: Dictionary = v._session.state.stats.duplicate(true)
		_check(not Journey.apply_story_choice(sid, 0, v._session.state).ok and stats == v._session.state.stats, "reject duplicate " + sid)
		if sid != expected.back():
			var resumed := Session.new()
			resumed.configure(pack)
			_check(store.load_session(resumed).ok and resumed.state.stats == stats, "read back " + sid)
			v._on_save_snapshot_restored(resumed.snapshot(), "临行")
			await _settle()
	_check(v._session.state.flags.journey_in_chengdu and v._session.state.flags.journey_chengdu_arrived, "arrival persisted")
	_check(v._session.state.flags.chengdu_visited == (not ten), "preserve original return reward timing")
	_check(is_instance_valid(v._active_city_host) and v._active_city_id == "chengdu", "arrive directly")
	v.queue_free()
	await _settle()


func _read(ten: bool, dir: String) -> void:
	var v = await _continue_at(dir)
	var host = v._active_city_host
	_check(is_instance_valid(host) and v._active_city_id == "chengdu" and v._story_theatre_overlay == null, "continue on bridge without replay " + dir)
	if is_instance_valid(host):
		var city_snapshot: Dictionary = v._session.snapshot()
		_check(city_snapshot.flags.campaign_ten_chapter == ten, "same route")
		var banner := host.find_child("BannerNextBattleBtn", true, false) as Button
		_check(banner != null and "万里桥护船战" in banner.text, "first objective")
		if ten:
			v._run_chengdu_main_act("cd_main_1")
		elif banner != null:
			banner.pressed.emit()
		await _settle()
		_check(is_instance_valid(v._formation) and v._story_theatre_overlay == null, "first city action enters escort")
		if is_instance_valid(v._formation):
			v._formation.closed.emit()
			await _settle()
		_check(v._session.state.stats == city_snapshot.stats, "arrival not paid twice")
		host.request_exit_host()
		await _settle()
		var expected := int(city_snapshot.stats.silver) + (40 if ten else 0)
		_check(not v._session.state.flags.journey_in_chengdu and v._session.state.stats.silver == expected, "original first city return")
		v._perform_launch(0, "continue")
		await _settle()
		_check(v._active_city_host == null and v._story_theatre_overlay == null and v._session.state.stats.silver == expected, "intentional return persists")
		_check(Journey.compute_status(v._session.state).next_action_id == "_journey_enter_chengdu", "return available")
		v._on_save_snapshot_restored(city_snapshot, "桥畔")
		await _settle()
		_check(is_instance_valid(v._active_city_host) and v._story_theatre_overlay == null, "roll restores city")
	v.queue_free()
	await _settle()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	pack = Loader.new().load_pack("res://games/shu_chapter1/game.json").pack
	for ten: bool in [false, true]:
		var dir := "user://test_runs/wentian_departure_" + ("ten" if ten else "seven")
		if not "read" in args:
			await _write(ten, dir)
		if not "write" in args:
			await _read(ten, dir)
	print("SHU_WENTIAN_DEPARTURE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
