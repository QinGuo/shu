extends SceneTree

## Export exact runtime dialogue lines across the entire game to res://.local/voices/corpus_export.json
## Run: godot --headless --path . -s res://tools/export_voice_corpus.gd

const JourneyDir := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const BashuViews := preload("res://scripts/chapter1/chengdu_bashu_views_director.gd")
const WestLakeViews := preload("res://scripts/chapter1/westlake_ten_views_director.gd")
const StrollCls := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
const RomanceCls := preload("res://scripts/chapter1/shu_romance_state.gd")
const CampCls := preload("res://scripts/chapter1/tianheng_promise_camp_stage.gd")

const OUT_PATH := "res://.local/voices/corpus_export.json"


func _init() -> void:
	call_deferred("_run")


func _add_beat(items: Array, tier: String, scene_id: String, beat_idx: int, speaker: String, kind: String, text: String, clip_id: String = "", spoken_override: String = "") -> void:
	var t := text.strip_edges()
	if t.is_empty():
		return
	var row := {
		"tier": tier,
		"scene_id": scene_id,
		"beat_idx": beat_idx,
		"speaker": speaker,
		"kind": kind,
		"text": t,
	}
	if not clip_id.is_empty():
		row["clip_id"] = clip_id
	if not spoken_override.is_empty():
		row["spoken_override"] = spoken_override
	items.append(row)


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.local/voices"))
	var items: Array = []

	# 1. ShuRomanceState l5_text (all 6 finite combinations)
	var l5_seen := {}
	for h_seal in [false, true]:
		for c_post in [false, true]:
			for c_sw in [false, true]:
				var fl := {"rm_active": true, "rm_h4_seal": h_seal, "rm_c4_post": c_post, "rm_c5_swallow": c_sw}
				var rs := RomanceCls.from_flags(fl)
				var ev: Dictionary = rs.call("evaluate") as Dictionary
				var l5_txt := str(ev.get("l5_text", "")).strip_edges()
				if l5_txt.is_empty() or l5_seen.has(l5_txt):
					continue
				l5_seen[l5_txt] = true
				_add_beat(items, "mainline", "story_ch6_l5_rain_firepit", 3, "沈听岚", "dialogue", l5_txt, "l5_dyn_%02d" % l5_seen.size())

	# 2. story_ch7_three_heroines_eve base + all 7 non-empty cool_notes combinations
	var eve_base := JourneyDir.get_story_scene("story_ch7_three_heroines_eve", {})
	var eb_arr: Array = eve_base.get("beats", []) as Array
	for bi in range(eb_arr.size()):
		var b: Dictionary = eb_arr[bi] as Dictionary
		_add_beat(items, "mainline", "story_ch7_three_heroines_eve", bi, str(b.get("speaker", "")), str(b.get("kind", "dialogue")), str(b.get("text", "")), "ch7_eve_b%02d" % bi)
	var cool_seen := {}
	for l_bad in [false, true]:
		for h_bad in [false, true]:
			for c_bad in [false, true]:
				if not l_bad and not h_bad and not c_bad:
					continue
				var fl_c := {
					"rm_active": true,
					"rm_l5_a": l_bad,
					"rm_h4_seal": h_bad,
					"rm_c4_post": c_bad,
				}
				var sc_c := JourneyDir.get_story_scene("story_ch7_three_heroines_eve", fl_c)
				var bc_arr: Array = sc_c.get("beats", []) as Array
				if bc_arr.size() > eb_arr.size():
					var last_b: Dictionary = bc_arr[bc_arr.size() - 1] as Dictionary
					var ctxt := str(last_b.get("text", "")).strip_edges()
					if not ctxt.is_empty() and not cool_seen.has(ctxt):
						cool_seen[ctxt] = true
						var code := ("L" if l_bad else "") + ("H" if h_bad else "") + ("C" if c_bad else "")
						_add_beat(items, "mainline", "story_ch7_three_heroines_eve", bc_arr.size() - 1, "偏室余响", "dialogue", ctxt, "ch7_eve_cool_" + code)

	# 3. story_ch7_post_resolution (3 fallback summary clips)
	_add_beat(items, "mainline", "story_ch7_post_resolution", 0, "江砚秋", "monologue",
		"当前蒙尘已达六十以上，暗线岔路已然开启；若尚存前过裂痕，仍可于此刻当众补救。", "ch7_post_res_dark")
	_add_beat(items, "mainline", "story_ch7_post_resolution", 0, "江砚秋", "monologue",
		"天衡一战既落，前尘裂痕仍横在眼前；此刻若肯当众认错补救，尚有机会重圆旧诺。", "ch7_post_res_harm")
	_add_beat(items, "mainline", "story_ch7_post_resolution", 0, "江砚秋", "monologue",
		"心尘未染，诸人同心。天衡绝顶风雪渐歇，正是踏向绝顶雪阶立约之时。", "ch7_post_res_clean")

	# 4. story_ch3_north_pass_pre 3 stance echo_lines (legacy 7-ch route + echo)
	var np_stances := [
		["protect_folk", {"sword_heart_stance": "protect_folk"}],
		["break_hypocrisy", {"sword_heart_stance": "break_hypocrisy"}],
		["middle_way", {"sword_heart_stance": "middle_way"}],
	]
	for st_pair: Array in np_stances:
		var st_id := str(st_pair[0])
		var sc_np := JourneyDir.get_story_scene("story_ch3_north_pass_pre", st_pair[1] as Dictionary)
		var b_np: Array = sc_np.get("beats", []) as Array
		if not b_np.is_empty():
			var last_np: Dictionary = b_np[b_np.size() - 1] as Dictionary
			_add_beat(items, "mainline", "story_ch3_north_pass_pre", b_np.size() - 1, str(last_np.get("speaker", "")), str(last_np.get("kind", "dialogue")), str(last_np.get("text", "")), "np_echo_" + st_id)

	# 5. TianhengPromiseCampStage 14 corner dialogues + 4 epilogues
	var camp: Node = CampCls.new()
	var relic_tok := "信物"
	var camp_cases := [
		["camp_dark_locked", "L", false, "none", "none", relic_tok, "iron", "【旁白】", "narration"],
		["camp_L_patched", "L", true, "patched", "none", relic_tok, "righteous", "沈听岚", "dialogue"],
		["camp_L_elig", "L", true, "none", "none", relic_tok, "righteous", "沈听岚", "dialogue"],
		["camp_L_unhealed", "L", false, "unhealed", "none", relic_tok, "righteous", "沈听岚", "dialogue"],
		["camp_L_peer", "L", false, "none", "none", relic_tok, "righteous", "沈听岚", "dialogue"],
		["camp_H_patched", "H", true, "patched", "none", relic_tok, "righteous", "祝红缨", "dialogue"],
		["camp_H_elig", "H", true, "none", "none", relic_tok, "righteous", "祝红缨", "dialogue"],
		["camp_H_unhealed", "H", false, "unhealed", "none", relic_tok, "righteous", "祝红缨", "dialogue"],
		["camp_H_peer", "H", false, "none", "none", relic_tok, "righteous", "祝红缨", "dialogue"],
		["camp_C_patched_ledger", "C", true, "patched", "ledger", relic_tok, "righteous", "林楚汐", "dialogue"],
		["camp_C_patched_miasma", "C", true, "patched", "miasma", relic_tok, "righteous", "林楚汐", "dialogue"],
		["camp_C_elig", "C", true, "none", "none", relic_tok, "righteous", "林楚汐", "dialogue"],
		["camp_C_unhealed", "C", false, "unhealed", "both", relic_tok, "righteous", "林楚汐", "dialogue"],
		["camp_C_peer", "C", false, "none", "none", relic_tok, "righteous", "林楚汐", "dialogue"],
	]
	for cc: Array in camp_cases:
		var dd: Dictionary = camp.call("_build_corner_dialogue_data", cc[1], cc[2], cc[3], cc[4], cc[5], cc[6]) as Dictionary
		var body_c := str(dd.get("body", "")).replace("\n", "")
		_add_beat(items, "mainline", "tianheng_promise_camp", 0, str(cc[7]), str(cc[8]), body_c, str(cc[0]))
	camp.free()

	_add_beat(items, "mainline", "tianheng_promise_camp", 1, "【旁白】", "narration",
		"江砚秋把随身旧物亲手交入沈听岚掌心。雪阶尽头鼓声三通，祝红缨与林楚汐各自利落翻身上马、向此处远远抱拳一笑，只约雁门城头并肩破关！", "camp_ep_L")
	_add_beat(items, "mainline", "tianheng_promise_camp", 1, "【旁白】", "narration",
		"江砚秋把随身旧物亲手交入祝红缨掌心。雪阶尽头鼓声三通，沈听岚与林楚汐各自利落翻身上马、向此处远远抱拳一笑，只约雁门城头并肩破关！", "camp_ep_H")
	_add_beat(items, "mainline", "tianheng_promise_camp", 1, "【旁白】", "narration",
		"江砚秋把随身旧物亲手交入林楚汐掌心。雪阶尽头鼓声三通，沈听岚与祝红缨各自利落翻身上马、向此处远远抱拳一笑，只约雁门城头并肩破关！", "camp_ep_C")
	_add_beat(items, "mainline", "tianheng_promise_camp", 1, "【旁白】", "narration",
		"雪钟催促声中，江砚秋终究把随身旧物贴身收妥。不强求、不误人，三人各自整装上马迎向太行雪幕，雁门北关之战仍全员齐聚、并肩无缺！", "camp_ep_solo")

	# 6. ALL 52 STORY_SCENES in Chapter1FullJourneyDirector (beats + react_beats)
	var ss_keys: Array = (JourneyDir.STORY_SCENES as Dictionary).keys()
	ss_keys.sort()
	for sid_v: Variant in ss_keys:
		var sid := str(sid_v)
		var sc: Dictionary = (JourneyDir.STORY_SCENES[sid] as Dictionary)
		var s_beats: Array = sc.get("beats", []) as Array
		for bi in range(s_beats.size()):
			var b: Dictionary = s_beats[bi] as Dictionary
			_add_beat(items, "all", sid, bi, str(b.get("speaker", "")), str(b.get("kind", "dialogue")), str(b.get("text", "")), "")
		var s_choices: Array = sc.get("choices", []) as Array
		for ci in range(s_choices.size()):
			var cd: Dictionary = s_choices[ci] as Dictionary
			var r_beats: Array = cd.get("react_beats", []) as Array
			for ri in range(r_beats.size()):
				var rb: Dictionary = r_beats[ri] as Dictionary
				_add_beat(items, "all", sid, 100 + ci * 10 + ri, str(rb.get("speaker", "")), str(rb.get("kind", "dialogue")), str(rb.get("text", "")), "")

	# 7. ALL Chengdu Bashu Ten Views (beats + react_beats)
	for v_cd: Dictionary in BashuViews.all_views():
		var sid_cd := str(v_cd.get("story_scene_id", ""))
		var sc_cd := BashuViews.get_story_scene(sid_cd, "", {})
		var b_cd: Array = sc_cd.get("beats", []) as Array
		for bi in range(b_cd.size()):
			var b: Dictionary = b_cd[bi] as Dictionary
			_add_beat(items, "all", sid_cd, bi, str(b.get("speaker", "")), str(b.get("kind", "dialogue")), str(b.get("text", "")), "")
		for ci in range((sc_cd.get("choices", []) as Array).size()):
			var cd: Dictionary = (sc_cd["choices"] as Array)[ci] as Dictionary
			for ri in range((cd.get("react_beats", []) as Array).size()):
				var rb: Dictionary = (cd["react_beats"] as Array)[ri] as Dictionary
				_add_beat(items, "all", sid_cd, 100 + ci * 10 + ri, str(rb.get("speaker", "")), str(rb.get("kind", "dialogue")), str(rb.get("text", "")), "")

	# 8. ALL West Lake Ten Views (beats + react_beats)
	for v_hz: Dictionary in WestLakeViews.all_views():
		var sid_hz := str(v_hz.get("story_scene_id", ""))
		var sc_hz := WestLakeViews.get_story_scene(sid_hz, "", {})
		var b_hz: Array = sc_hz.get("beats", []) as Array
		for bi in range(b_hz.size()):
			var b: Dictionary = b_hz[bi] as Dictionary
			_add_beat(items, "all", sid_hz, bi, str(b.get("speaker", "")), str(b.get("kind", "dialogue")), str(b.get("text", "")), "")
		for ci in range((sc_hz.get("choices", []) as Array).size()):
			var cd: Dictionary = (sc_hz["choices"] as Array)[ci] as Dictionary
			for ri in range((cd.get("react_beats", []) as Array).size()):
				var rb: Dictionary = (cd["react_beats"] as Array)[ri] as Dictionary
				_add_beat(items, "all", sid_hz, 100 + ci * 10 + ri, str(rb.get("speaker", "")), str(rb.get("kind", "dialogue")), str(rb.get("text", "")), "")

	# 9. ALL XiakeStrollEncounters (all encounter arrays + hero_reply lines)
	var enc_lists := [
		StrollCls.ENCOUNTERS,
		StrollCls.SERENDIPITY_ENCOUNTERS,
		StrollCls.CITY_SERENDIPITY_ENCOUNTERS,
		StrollCls.HEROINE_STORY_ENCOUNTERS,
		StrollCls.VILLAIN_STORY_ENCOUNTERS,
		StrollCls.CROSS_CITY_CHAIN_ENCOUNTERS,
	]
	for elist: Array in enc_lists:
		for ev: Variant in elist:
			if not (ev is Dictionary):
				continue
			var enc: Dictionary = ev as Dictionary
			var eid := str(enc.get("id", "stroll"))
			var sbeats: Array = StrollCls.build_dialogue_beats(enc, {"flags": {}, "stats": {}}, true)
			for bi in range(sbeats.size()):
				var sb: Dictionary = sbeats[bi] as Dictionary
				var sspk := str(sb.get("speaker", str(enc.get("speaker", "山门故知"))))
				var skind := "monologue" if sspk == "江砚秋" and str(sb.get("side", "")) == "left" else "dialogue"
				_add_beat(items, "all", "stroll_" + eid, bi, sspk, skind, str(sb.get("text", "")), "")
	# Ensure all 5 fallback hero_reply lines are included
	var hero_replies := [
		"江砚秋颔首一笑：「既有这番机缘，咱们正可趁势详加应对！」",
		"江砚秋耳根微微一热：「多谢照应……有你在旁，确实安心不少。」",
		"江砚秋按住剑柄：「此事竟如此古怪，让我先思量该如何处置！」",
		"江砚秋眼神一凝：「果真有此事？且让我细看清前因后果！」",
		"江砚秋郑重拱手：「你我同门并肩至此，今日便再进一步！」",
	]
	for hi in range(hero_replies.size()):
		_add_beat(items, "all", "stroll_hero_reply", hi, "江砚秋", "dialogue", hero_replies[hi], "stroll_hero_r%02d" % hi)

	var out_doc := {"items": items, "count": items.size()}
	var f := FileAccess.open(OUT_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(out_doc, "\t"))
	f.close()
	print("EXPORTED_VOICE_CORPUS items=%d -> %s" % [items.size(), OUT_PATH])
	quit(0)
