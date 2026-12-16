extends "res://addons/cultivation_mode/session.gd"
## Supply new arrival points and observations for previous checkpoints.

const CITY_WALK := "hangzhou_lake_street"
const HUAGANG := "hangzhou_huagang"
const SUDI := "hangzhou_sudi"
const CHUNXIAO := "hangzhou_sudi_chunxiao"
const GUSHAN := "hangzhou_gushan"
const DUANQIAO := "hangzhou_duanqiao"
const LIANGZHU := "hangzhou_liangzhu"
const LIANGZHU_DREAM := "hangzhou_liangzhu_dream"
const NORTH_MARKET := "hangzhou_north_market"
const QIANTANG := "hangzhou_qiantang_gate"
const YANGGONG := "hangzhou_yanggong"
const GUOZHUANG := "hangzhou_guozhuang"

const LAKE_STORY_FLAGS := ["duanqiao_ren_wedge_seen", "sudi_ren_drain_seen", "duanqiao_ren_done",
	"duanqiao_ren_first", "liangzhu_lu_hole_seen", "liangzhu_lu_earth_seen", "liangzhu_lu_done", "liangzhu_lu_first"]

const RIVERSIDE_FLAG_PREFIXES := ["north_heard_", "north_he_", "north_zhou_", "north_jian_", "north_lu_",
	"north_mao_", "linan_jian_", "linan_qinglu_", "gushan_qinglu_"]


func restore_checkpoint(candidate: Dictionary, content_version: String) -> Dictionary:
	if content_version not in ["0.1.0", "0.1.1", "0.1.2", "0.1.3", "0.1.4", "0.1.5", "0.1.6",
			"0.1.7", "0.1.8", "0.1.9", "0.1.10", "0.1.11", "0.1.12", "0.1.13", "0.1.14", "0.1.15", "0.1.16", "0.1.17", "0.1.18",
			"0.1.19", "0.1.20", "0.1.21"]:
		return restore(candidate)
	var upgraded := candidate.duplicate(true)
	var flags: Variant = upgraded.get("flags")
	var exploration: Variant = upgraded.get("exploration")
	if not (flags is Dictionary and exploration is Dictionary and exploration.get("positions") is Dictionary):
		return restore(upgraded)
	_add_landmark_state(exploration.positions, flags, ["three_pools", "ruan_islet", "lake_pavilion"],
		["_markers_seen", "_moon_seen", "_mud_seen", "_channel_seen", "_rope_seen", "_shore_seen"])
	for flag: String in LAKE_STORY_FLAGS:
		if not flags.has(flag):
			flags[flag] = pack.initial_flags[flag]
	if content_version == "0.1.21":
		return restore(upgraded)
	_add_landmark_state(exploration.positions, flags, [
		"santai", "south_peak", "longjing", "meijiawu", "yunqi", "osmanthus", "jade_emperor", "liuhe",
	], ["_ripples_seen", "_step_seen", "_cairn_seen", "_ridge_seen", "_well_seen", "_cups_seen",
		"_fire_seen", "_tray_seen", "_gutter_seen", "_gap_seen", "_stone_seen", "_sieve_seen",
		"_streamer_seen", "_post_seen", "_echo_seen"])
	for flag: String in pack.initial_flags:
		if not flags.has(flag) and RIVERSIDE_FLAG_PREFIXES.any(func(prefix: String): return flag.begins_with(prefix)):
			flags[flag] = pack.initial_flags[flag]
	var old_counts := _dict_or_empty(upgraded.get("counts"))
	flags.north_heard_story = bool(flags.north_heard_story) or int(old_counts.get("beiwa_record_story", 0)) > 0
	flags.north_heard_shadow = bool(flags.north_heard_shadow) or int(old_counts.get("beiwa_record_shadow", 0)) > 0
	if content_version == "0.1.20":
		return restore(upgraded)
	_add_landmark_state(exploration.positions, flags, [
		"hubin", "qian_shrine", "leifeng", "nanping_bell", "wansong", "fenghuang", "wushan",
	], ["_shelter_seen", "_clear_seen", "_brick_seen", "_ledge_seen", "_board_seen", "_shadow_seen",
		"_court_seen", "_wall_seen", "_sheets_seen", "_path_seen", "_peg_seen", "_river_seen",
		"_flags_seen", "_bucket_seen"])
	for flag: String in ["qiantang_gu_shoes_seen", "qiantang_gu_carry", "qiantang_gu_measure", "qiantang_gu_done",
			"qingbo_gu_stamp_seen", "chaotian_lv_board_seen", "deshou_lv_steps_seen", "deshou_lv_upper_seen",
			"deshou_lv_done", "deshou_lv_high"]:
		if not flags.has(flag):
			flags[flag] = pack.initial_flags[flag]
	if content_version == "0.1.19":
		return restore(upgraded)
	_add_landmark_state(exploration.positions, flags, [
		"yue_tomb", "lotus_yard", "twin_peaks", "yellow_dragon", "lingyin", "feilai", "north_peak",
	], ["_paper_seen", "_case_seen", "_leaf_seen", "_vat_seen", "_near_seen", "_far_seen", "_drip_seen",
		"_bowl_seen", "_ribs_seen", "_path_seen", "_leaves_seen", "_relief_seen", "_wind_seen", "_pine_seen"])
	for flag: String in ["yanggong_rough_reeds_seen", "yanggong_reed_shelter_seen", "yanggong_gao_carry",
			"yanggong_gao_done", "guozhuang_shen_compare_seen", "guozhuang_shen_done", "guozhuang_bench_arranged"]:
		if not flags.has(flag):
			flags[flag] = pack.initial_flags[flag]
	if content_version == "0.1.18":
		return restore(upgraded)
	_add_landmark_state(exploration.positions, flags, ["autumn_moon", "xiling", "beishan", "gem_hill", "bao_chu"],
		["_observe_seen", "_compare_seen", "_upstream_seen", "_downstream_seen", "_finish_seen",
			"_shelter_seen", "_gap_seen", "_joint_seen", "_view_seen"])
	for flag: String in ["linan_song_paper_seen", "linan_song_story_done"]:
		if not flags.has(flag):
			flags[flag] = pack.initial_flags[flag]
	if content_version == "0.1.17":
		return restore(upgraded)
	_add_landmark_state(exploration.positions, flags, [
		"fengshan_gate", "qingbo_gate", "willow_orioles", "long_bridge", "baidi",
	], ["_observed", "_story_done", "_letter_inner", "_letter_shore", "_heard_shore", "_heard_shelter",
		"_seen_bridge", "_seen_bank"])
	if content_version == "0.1.16":
		return restore(upgraded)
	_add_landmark_state(exploration.positions, flags, ["chaotian", "imperial_temple", "hening", "deshou"],
		["_observed", "_story_done"])
	if content_version == "0.1.15":
		return restore(upgraded)
	flags["qiantang_watch_story_done"] = false
	if content_version == "0.1.14":
		return restore(upgraded)
	var counts := _dict_or_empty(upgraded.get("counts"))
	flags["liangzhu_replica_understood"] = int(counts.get("liangzhu_record_replica", 0)) > 0
	flags["liangzhu_dream_water_seen"] = false
	flags["liangzhu_dream_helped"] = false
	exploration.positions[LIANGZHU_DREAM] = pack.walks.scenes[LIANGZHU_DREAM].spawn.duplicate()
	if content_version == "0.1.13":
		return restore(upgraded)
	flags["liangzhu_terrace_seen"] = false
	exploration.positions[LIANGZHU] = pack.walks.scenes[LIANGZHU].spawn.duplicate()
	if content_version in ["0.1.11", "0.1.12"]:
		return restore(upgraded)
	flags["duanqiao_arch_seen"] = false
	exploration.positions[DUANQIAO] = pack.walks.scenes[DUANQIAO].spawn.duplicate()
	if content_version == "0.1.10":
		return restore(upgraded)
	flags["guozhuang_moon_seen"] = false
	flags["guozhuang_maple_seen"] = false
	for scene: String in [YANGGONG, GUOZHUANG]:
		exploration.positions[scene] = pack.walks.scenes[scene].spawn.duplicate()
	if content_version == "0.1.9":
		return restore(upgraded)
	flags["qiantang_basket_returned"] = false
	exploration.positions[QIANTANG] = pack.walks.scenes[QIANTANG].spawn.duplicate()
	if content_version == "0.1.8":
		return restore(upgraded)
	if content_version == "0.1.0":
		flags["linan_tea_carried"] = false
		flags["linan_tea_delivered"] = false
		exploration.positions[CITY_WALK] = pack.walks.scenes[CITY_WALK].spawn.duplicate()
	if content_version in ["0.1.0", "0.1.1"]:
		exploration.positions[HUAGANG] = pack.walks.scenes[HUAGANG].spawn.duplicate()
	if content_version in ["0.1.0", "0.1.1", "0.1.2"]:
		exploration.positions[SUDI] = pack.walks.scenes[SUDI].spawn.duplicate()
	if content_version not in ["0.1.4", "0.1.5", "0.1.6", "0.1.7"]:
		exploration.positions[CHUNXIAO] = pack.walks.scenes[CHUNXIAO].spawn.duplicate()
	if content_version not in ["0.1.5", "0.1.6", "0.1.7"]:
		exploration.positions[GUSHAN] = pack.walks.scenes[GUSHAN].spawn.duplicate()
	exploration.positions[NORTH_MARKET] = pack.walks.scenes[NORTH_MARKET].spawn.duplicate()
	flags["gushan_bridge_seen"] = int(counts.get("gushan_watch_bridge", 0)) > 0
	flags["gushan_album_ready"] = int(counts.get("gushan_album_plum", 0)) > 0 or int(counts.get("gushan_album_bridge", 0)) > 0
	return restore(upgraded)


func _add_landmark_state(positions: Dictionary, flags: Dictionary, places: Array, suffixes: Array) -> void:
	for place: String in places:
		var scene := "hangzhou_" + place
		if not positions.has(scene):
			positions[scene] = pack.walks.scenes[scene].spawn.duplicate()
		for suffix: String in suffixes:
			var flag := place + suffix
			if pack.initial_flags.has(flag) and not flags.has(flag):
				flags[flag] = pack.initial_flags[flag]

func current_scene_id() -> String:
	return str(state.get("scene", ""))
