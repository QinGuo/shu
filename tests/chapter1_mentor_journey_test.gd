extends SceneTree

## Rule and checkpoint tests. Board outcomes here are fixtures. Real input and replay
## are exercised separately in chapter1_battle_review_test and the Web playthrough.
const Loader := preload("res://addons/cultivation_mode/partner_opening_pack_loader.gd")
const Session := preload("res://scripts/chapter1/chapter1_session.gd")
const Store := preload("res://addons/cultivation_mode/save_store.gd")
const Journey := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const Build := preload("res://scripts/chapter1/chapter1_build_system.gd")

var checks := 0
var failures := 0
var pack: Dictionary
var base := "user://mentor_test_%d" % Time.get_ticks_usec()


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _init() -> void:
	var loaded := Loader.new().load_pack("res://games/shu_chapter1/game.json")
	check(loaded.ok, "pack loads")
	if loaded.ok:
		pack = loaded.pack
		for ten: bool in [false, true]:
			for accept: bool in [true, false]:
				_route(ten, accept)
		_facts()
	print("MENTOR_JOURNEY: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _roundtrip(s: Session, node: String) -> Session:
	var store := Store.new()
	store.base_dir = base.path_join(str(checks))
	var expected := Journey.compute_status(s.state)
	check(store.save_session(s).ok, node + " save")
	var resumed := Session.new()
	resumed.configure(pack)
	var read := store.load_session(resumed)
	check(read.ok, "%s restore %s" % [node, read])
	check(Journey.compute_status(resumed.state).next_action_id == expected.next_action_id, node + " next")
	check(resumed.state.stats == s.state.stats and resumed.state.flags == s.state.flags, node + " identical progress")
	return resumed


func _drill(s: Session, action_id: String) -> void:
	var known := Build.snapshot_unlocked_martial_keys(s.state)
	var before: Dictionary = s.state.stats.duplicate()
	var buff := bool(s.state.flags.breathing_hint)
	var r := s.select_action(action_id)
	check(r.ok and int(r.get("delta", {}).get("slots", 0)) == 1, "sword practice one slot")
	Build.sync_newly_unlocked_skills(s.state, known)
	var anim := s.pending_presentation()
	check(s.finish_presentation(s.state.run_id, anim.operation_id).ok, "complete practice")
	check(s.state.stats.energy == before.energy - 22 and s.state.stats.sword == before.sword + 10, "practice cost and sword gain")
	check(s.state.stats.cultivation == before.cultivation + (6 if buff else 0) and not s.state.flags.breathing_hint, "once-only cultivation")
	var summary := Build.trial_practice_summary(s.state, action_id)
	check("已入匣" in summary and "挑月破势" in summary and "松风穿云" in summary, "practice receipt")
	check(s.acknowledge_result().ok, "leave easel")


func _route(ten: bool, accept: bool) -> void:
	var s := Session.new()
	s.configure(pack)
	check(not s.select_action("journey_mentor_tip").ok, "ordinary cultivation unaffected")
	s.enable_journey_mode()
	s.state.flags.campaign_ten_chapter = ten
	s.state.flags.ch0_completed = ten
	check(not s.select_action("journey_mentor_tip").ok, "requires initiation")
	check(Journey.apply_story_choice("story_shushan_initiation", 0 if ten else 3, s.state).ok, "initiation")
	s = _roundtrip(s, "initiation")
	check(s.state.flags.mentor_lesson_heard and not s.state.flags.journey_mentor_seen, "old access preserved")
	var before: Dictionary = s.state.stats.duplicate()
	check(s.select_action("journey_mentor_tip").ok, "optional encounter")
	for i in 12:
		if s.state.phase != "event":
			break
		if s.event_view().type == "choice":
			var r := s.choose("take_lesson" if accept else "return_to_practice")
			check(r.ok and int(r.delta.slots) == (1 if accept else 0), "lesson cost")
		else:
			check(s.continue_event().ok, "mentor dialogue")
	check(s.state.flags.journey_mentor_seen and s.state.flags.breathing_hint == accept, "lesson attendance")
	check(s.state.stats.energy == before.energy - (8 if accept else 0) and s.state.stats.understanding == before.understanding + (1 if accept else 0), "lesson stats")
	check(s.acknowledge_result().ok and not s.select_action("journey_mentor_tip").ok, "cannot repeat lesson")
	check(s.select_action("go_to_mountain").ok and s.acknowledge_result().ok, "travel to practice")
	_drill(s, "pine_wind" if accept else "rising_peak")
	s = _roundtrip(s, "practice")
	_drill(s, "rising_peak" if accept else "pine_wind")
	check(s.select_action("begin_courtyard_human_duel").ok, "formal trial")
	s.courtyard_human_board.outcome = "负"
	check(s.finish_courtyard_human().ok and s.acknowledge_result().ok, "recover after loss")
	check(not s.state.flags.courtyard_story_pending and s.courtyard_review_fact().is_empty() and Journey.compute_status(s.state).next_action_id == "_journey_courtyard_battle", "failed trial may retry")
	check(s.select_action("begin_courtyard_human_duel").ok, "retry")
	s.courtyard_human_board.outcome = "胜"
	var fact := {"kind": "guard", "beat": 4, "actor": "听岚", "target": "砚秋", "partner": "寒山", "damage": 4}
	check(s.finish_courtyard_human("", fact).ok and s.acknowledge_result().ok, "formal victory")
	check(not s.finish_courtyard_human("", fact).ok and not s.wentian_boss_unlocked(), "settle once and wait")
	s = _roundtrip(s, "review pending")
	check(int(s.courtyard_review_fact().get("beat", 0)) == 4 and Journey.compute_status(s.state).next_action_id == "_story_mentor_review", "stored beat")
	var restored_fact := s.courtyard_review_fact()
	var restored_line := str(Journey.get_story_scene("story_ch2_mentor_review", {"_mentor_fact": restored_fact}).beats[1].text)
	check("第4拍" in restored_line and "听岚" in restored_line, "integer beat after JSON save and resume")
	var saved: Dictionary = s.state.stats.duplicate()
	var review := Journey.apply_story_choice("story_ch2_mentor_review", -1, s.state)
	check(review.ok and review.next_action == "story_shushan_after_courtyard", "return to authored branch")
	check(not Journey.apply_story_choice("story_ch2_mentor_review", -1, s.state).ok and saved == s.state.stats, "no bonus for review")
	s = _roundtrip(s, "post review")
	check(Journey.compute_status(s.state).next_action_id == "_story_ch2_after_courtyard", "resume without rewatching")
	var story := Journey.apply_story_choice("story_shushan_after_courtyard", 0, s.state)
	check(story.ok, "existing post-trial choice")
	if ten:
		check(story.next_action == "story_ch2_q_ferry_workshop" and s.state.flags.ch2_wedge_inspected, "iron wedge")
		s = _roundtrip(s, "wedge")
		check(Journey.compute_status(s.state).next_action_id == "_story_workshop", "workshop next")
		check(Journey.apply_story_choice("story_ch2_q_ferry_workshop", 0, s.state).ok, "workshop")
		s = _roundtrip(s, "workshop")
		check(Journey.compute_status(s.state).next_action_id == "_story_slow_half_inch", "return to Tinglan")
		check(Journey.apply_story_choice("story_ch2_l2_slow_half_inch", 1, s.state).ok, "slow half inch")
	else:
		check(s.state.stats.silver == saved.silver + 60 and not s.state.flags.ch2_wedge_inspected, "seven-chapter reward")
	saved = s.state.stats.duplicate()
	check(not Journey.apply_story_choice("story_shushan_after_courtyard", 0, s.state).ok and saved == s.state.stats, "stale post-battle callbacks pay nothing")
	s = _roundtrip(s, "chapter three")
	check(s.wentian_boss_unlocked() and Journey.compute_status(s.state).next_action_id == "_journey_wentian_battle", "both routes reach Wentian")


func _facts() -> void:
	var kinds := {"guard": "护住", "friendly_fire": "自己人", "dodge": "扑了个空", "together": "身边", "flank": "侧背", "gate": "木栅", "neutral": "落在"}
	for kind: String in kinds:
		var flags := {"_mentor_fact": {"kind": kind, "beat": 7, "actor": "甲", "target": "乙", "partner": "丙"}}
		var line := str(Journey.get_story_scene("story_ch2_mentor_review", flags).beats[1].text)
		check("第7拍" in line and "甲" in line and str(kinds[kind]) in line and not "{" in line, "grounded " + kind)
	var fallback := str(Journey.get_story_scene("story_ch2_mentor_review", {}).beats[1].text)
	check(not "第7拍" in fallback and not "破开" in fallback, "missing sidecar uses neutral text")
