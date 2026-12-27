extends "res://addons/cultivation_mode/shu_jiuxi_mode_view.gd"
## The Lin'an atlas, waterfront and South Hill share the cultivation Session.

const CITY := "hangzhou_linan"
const JIUXI := "hangzhou_jiuxi"
const CITY_WALK := "hangzhou_lake_street"
const CITY_LAYOUT := "res://assets/data/hangzhou-lake-street-layout.json"
const CITY_GATED_INTERACTIONS := ["linan_song_paper", "linan_song_talk"]
const NORTH_MARKET := "hangzhou_north_market"
const NORTH_LAYOUT := "res://assets/data/hangzhou-beiwa-layout.json"
const NORTH_EVENT := "beiwa_two_shows"
const BeiwaShow := preload("res://addons/cultivation_mode/shu_beiwa_show.gd")
const BeiwaCalls := preload("res://addons/cultivation_mode/shu_beiwa_calls.gd")
const QIANTANG := "hangzhou_qiantang_gate"
const QIANTANG_LAYOUT := "res://assets/data/hangzhou-qiantang-layout.json"
const QIANTANG_EVENT := "qiantang_recognize_basket"
const QIANTANG_GU_GATES := ["qiantang_gu_shoes", "qiantang_gu_talk", "qiantang_gu_finish_measure"]
const RESIDENTS := "res://trunk/hangzhou-residents.json"
const QIANTANG_WATER := preload("res://assets/art/hangzhou_qiantang/lake-mask.png")
const BASKET_ART := preload("res://assets/art/hangzhou_qiantang/baskets.webp")
const QiantangWalker := preload("res://addons/cultivation_mode/shu_qiantang_walker.gd")
const YANGGONG := "hangzhou_yanggong"
const GUOZHUANG := "hangzhou_guozhuang"
const GUOZHUANG_EVENT := "guozhuang_frame"
const DUANQIAO := "hangzhou_duanqiao"
const DUANQIAO_EVENT := "duanqiao_snow"
const LIANGZHU := "hangzhou_liangzhu"
const LIANGZHU_DREAM := "hangzhou_liangzhu_dream"
const LIANGZHU_EVENT := "liangzhu_replica"
const REPLICA_SIDE := preload("res://assets/art/hangzhou_liangzhu/replica-side.webp")
const REPLICA_TOP := preload("res://assets/art/hangzhou_liangzhu/replica-top.webp")
const SNOW_STUDY := preload("res://assets/art/hangzhou_duanqiao/snow-study.webp")
const SNOW_MASK := preload("res://assets/art/hangzhou_duanqiao/snow-mask.png")
const SNOW_SHADER := preload("res://addons/cultivation_mode/shu_duanqiao_snow.gdshader")
const RESIDENT_LANDMARK_INDEX := "res://assets/data/hangzhou-resident-landmarks.json"
const WestBankWalker := preload("res://addons/cultivation_mode/shu_hangzhou_west_bank_walker.gd")
const HUAGANG := "hangzhou_huagang"
const HUAGANG_LAYOUT := "res://assets/data/hangzhou-huagang-layout.json"
const SUDI := "hangzhou_sudi"
const SUDI_LAYOUT := "res://assets/data/hangzhou-sudi-layout.json"
const GUSHAN := "hangzhou_gushan"
const GUSHAN_LAYOUT := "res://assets/data/hangzhou-gushan-layout.json"
const GUSHAN_WATER := preload("res://assets/art/hangzhou_gushan/lake-mask.png")
const GUSHAN_EVENT := "gushan_plum_album"
const GushanAlbum := preload("res://addons/cultivation_mode/shu_gushan_album.gd")
const CHUNXIAO := "hangzhou_sudi_chunxiao"
const CHUNXIAO_LAYOUT := "res://assets/data/hangzhou-sudi-chunxiao-layout.json"
const ChunxiaoWalker := preload("res://addons/cultivation_mode/shu_sudi_chunxiao_walker.gd")
const SudiWalker := preload("res://addons/cultivation_mode/shu_sudi_walker.gd")
const SudiSampan := preload("res://addons/cultivation_mode/shu_sudi_sampan.gd")
const HuagangWalker := preload("res://addons/cultivation_mode/shu_huagang_walker.gd")
const HuagangFish := preload("res://addons/cultivation_mode/shu_huagang_fish.gd")
const MANDARIN_DUCK := preload("res://assets/art/hangzhou_huagang/mandarin.webp")
const StreetWalker := preload("res://addons/cultivation_mode/shu_hangzhou_street_walker.gd")
const StreetSound := preload("res://addons/cultivation_mode/shu_hangzhou_street_sound.gd")
const TeaFlask := preload("res://addons/cultivation_mode/shu_hangzhou_tea_flask.gd")
const LakeLife := preload("res://addons/cultivation_mode/shu_hangzhou_lake_life.gd")
const HangzhouSession := preload("res://addons/cultivation_mode/shu_hangzhou_session.gd")
const STREET_JOURNAL := ["linan_dock", "linan_take_flask", "linan_tea_handoff", "linan_share_album",
	"linan_song_paper", "linan_song_choose_copy", "linan_song_choose_keep"]
const ATLAS_RESOURCE := "res://assets/data/hangzhou-linan-map.json"
const HANGZHOU_TYPEFACE := preload("res://assets/fonts/ShuHangzhouSerif.ttf")
const HangzhouChart := preload("res://addons/cultivation_mode/shu_hangzhou_chart.gd")
const RETURN_TO_GATE := "hangzhou_return_map"
const RETURN_TO_DOCK := "hangzhou_return_dock"

var _atlas: Dictionary
var _resident_landmarks: Dictionary
var _chart: HangzhouChart
var _places: Dictionary = {}
var _selected_place := ""
var _place_name: Label
var _place_description: Label
var _place_status: Label
var _departure: Button
var _atlas_filter := 0
var _atlas_filters: OptionButton
var _atlas_directory: VBoxContainer
var _atlas_scroll: ScrollContainer
var _directory_buttons: Dictionary = {}
var _layouts: Dictionary = {}
var _landmark_visuals: Dictionary = {}
var _last_site := ""
var _street_sound := StreetSound.new()
var _north_calls := BeiwaCalls.new()
var _north_show: BeiwaShow
var _resident_profiles: Dictionary = {}
var _resident_card: PanelContainer
var _landmark_sound := AudioStreamPlayer.new()


func _ready() -> void:
	add_child(_street_sound)
	add_child(_north_calls)
	_landmark_sound.volume_db = -9.0
	add_child(_landmark_sound)
	_resident_landmarks = JSON.parse_string(FileAccess.get_file_as_string(RESIDENT_LANDMARK_INDEX))
	_atlas = JSON.parse_string(FileAccess.get_file_as_string(ATLAS_RESOURCE))
	for place: Dictionary in _atlas.places:
		_places[place.id] = place
	_selected_place = _atlas.current
	super._ready()


func _site_id() -> String:
	return "" if _session == null else _session.current_scene_id()


func _on_atlas() -> bool:
	return _view_mode == "game" and _site_id() == CITY


func _at_jiuxi() -> bool:
	return _site_id() == JIUXI


func _at_city_street() -> bool:
	return _site_id() == CITY_WALK


func _at_huagang() -> bool:
	return _site_id() == HUAGANG


func _at_sudi() -> bool:
	return _site_id() == SUDI


func _at_chunxiao() -> bool:
	return _site_id() == CHUNXIAO


func _at_gushan() -> bool:
	return _site_id() == GUSHAN


func _create_session(_pack: Dictionary) -> RefCounted:
	return HangzhouSession.new()


func _town_scene() -> bool:
	return _on_atlas() or super._town_scene()


func _show_walk_controls() -> bool:
	return _town_scene() and not _on_atlas()


func _walk_shortcuts() -> Array:
	return _route.stops + _route.get("hangzhou_stops", [])


func _layout_path() -> String:
	if _resident_landmarks.has(_site_id()):
		return _resident_landmarks[_site_id()].layout
	if _site_id() == NORTH_MARKET:
		return NORTH_LAYOUT
	if _site_id() == QIANTANG:
		return QIANTANG_LAYOUT
	if _at_gushan():
		return GUSHAN_LAYOUT
	if _at_chunxiao():
		return CHUNXIAO_LAYOUT
	if _at_city_street():
		return CITY_LAYOUT
	if _at_huagang():
		return HUAGANG_LAYOUT
	if _at_sudi():
		return SUDI_LAYOUT
	return JIUXI_LAYOUT if _at_jiuxi() else ROUTE


func _typeface() -> Font:
	return HANGZHOU_TYPEFACE


func _journal_actions() -> Array:
	var actions := JOURNAL_ACTIONS + super._journal_actions() + STREET_JOURNAL + [
		"huagang_watch_fish", "sudi_willow", "sudi_tower", "chunxiao_read_stele", "chunxiao_sit",
		"gushan_watch_bridge", "gushan_look_plum", "gushan_album_plum", "gushan_album_bridge",
		"beiwa_dock_look", "beiwa_bridge_look", "beiwa_record_story", "beiwa_record_shadow",
		"qiantang_basket_return", "qiantang_watch_annotate", "qiantang_watch_check",
		"qiantang_gu_shoes", "qiantang_gu_choose_carry", "qiantang_gu_choose_measure", "qiantang_gu_finish_measure",
		"yanggong_wind_reeds", "yanggong_wind_water",
		"guozhuang_look_moon", "guozhuang_look_maple", "guozhuang_take_moon", "guozhuang_take_maple",
		"duanqiao_look_arch", "duanqiao_record_snow", "duanqiao_view_tower",
		"liangzhu_look_terrace", "liangzhu_look_water", "liangzhu_record_replica",
		"liangzhu_dream_watch_water", "liangzhu_dream_keep_bank", "liangzhu_dream_move_rice", "liangzhu_dream_wake",
	]
	for landmark: Dictionary in _resident_landmarks.values():
		actions.append_array(landmark.get("journal", []))
	return actions


func _journal_entries() -> Array:
	var draft: String = _current_pack().actions.gushan_look_plum.result
	return super._journal_entries().filter(func(entry):
		return entry.action_id != "gushan_look_plum" or entry.message != draft)


func _append_journal_entries(body: VBoxContainer, journal: Array) -> void:
	if journal.is_empty():
		super._append_journal_entries(body, journal)
		return
	var scroll := ScrollContainer.new()
	scroll.name = "HangzhouJournalScroll"
	scroll.custom_minimum_size.y = minf(size.y * 0.63, 480.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var pages := VBoxContainer.new()
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages.add_theme_constant_override("separation", 10)
	scroll.add_child(pages)
	for index in range(journal.size() - 1, -1, -1):
		pages.add_child(_make_label(journal[index].message, 18, INK, true))


func _walk_hint() -> String:
	if _on_atlas():
		return "从图钉或地名选去处，滚轮放大，拖动查看。"
	var landmark: Dictionary = _resident_landmarks.get(_site_id(), {})
	if landmark.has("hint"):
		return landmark.hint
	if _site_id() == NORTH_MARKET:
		return "货埠可问绳、鱼签与旧帆。往东到北瓦，听过说书或影戏后可问台前台后。"
	if _site_id() == QIANTANG:
		var flags: Dictionary = _snapshot().flags
		if flags.qiantang_gu_measure:
			return "顾阿霁把尺码留好了。可去墙边请应二泉留一双鞋。"
		if flags.qiantang_basket_returned and not flags.qiantang_gu_done and not flags.qiantang_gu_carry:
			if flags.qingbo_gu_stamp_seen:
				return "清波门认出了信角的戳。回篮摊找顾阿霁商量。"
			if flags.qiantang_gu_shoes_seen:
				return "两只鞋底尺码不同。可以带着来信的线索去清波门找秦霁云。"
			return "香篮已经回到顾阿霁手上。篮摊边可以看看篮里的东西。"
		if not flags.qiantang_watch_story_done and not flags.qiantang_basket_returned:
			return "门洞可看更牌，门外可帮香客认篮。沿湖可去涌金门。"
		if not flags.qiantang_basket_returned:
			return "穿过城门可沿湖去涌金门。门外的香客正在找篮子。"
		if not flags.qiantang_watch_story_done:
			return "回城前可看看门洞的更牌。沿湖向南是涌金门。"
		return "沿湖向南是涌金门。回北瓦可走城内街口。"
	if _at_sudi():
		var flags: Dictionary = _snapshot().flags
		if flags.duanqiao_ren_wedge_seen and not flags.sudi_ren_drain_seen:
			return "拿断桥的桥样比苏堤栏下的旧楔，看看水从哪道缝出去。"
		return "临水可望雷峰。沿堤去春晓碑亭，南埠有船去三潭。"
	if _at_chunxiao():
		return "走近石阶可以读碑。临湖石凳上也能坐一会儿。"

	if _at_gushan():
		var flags: Dictionary = _snapshot().flags
		if flags.linan_qinglu_box_seen and not flags.gushan_qinglu_steps_seen:
			return "听简晴芦说低岸接不上干船板。可到近岸高石阶比一比风和水。"
		return "沿湖岸走。西口去西泠桥，东口去平湖秋月。梅树下可以题画。"
	if _at_huagang():
		return "沿石径走到池边，点「观鱼」停一停。"
	if _site_id() == YANGGONG:
		return "沿湖走到石亭辨风。白墙小门可进园，另一头回花港。"
	if _site_id() == GUOZHUANG:
		return "先到月门和方窗各看一眼，再到池边选一幅景。"
	if _site_id() == DUANQIAO:
		return "先看石拱，再上桥试残雪图。沿白堤可去孤山，北岸小径通北山。"
	if _site_id() == LIANGZHU:
		var flags: Dictionary = _snapshot().flags
		if flags.liangzhu_replica_understood:
			return "棚前可坐下入梦，也可以再翻看仿琮。"
		if flags.liangzhu_terrace_seen:
			return "到棚前可翻看仿琮，比较方壁和孔口。"
		return "沿水边可察土台、望水泽。棚下有一件石制仿琮。"
	if _site_id() == LIANGZHU_DREAM:
		var flags: Dictionary = _snapshot().flags
		if flags.liangzhu_dream_helped:
			return "水缓了。沿土路到棚前可以醒来。"
		if flags.liangzhu_dream_water_seen:
			return "水口旁可以和稻生搭把手。也可走到棚前醒来。"
		return "沿稻田边的土路去察水口。走到棚前可以醒来。"
	if _at_jiuxi():
		return "沿茶坡去瀑布。上游石径接云栖竹林。"
	if _site_id() == "hangzhou_hupao":
		return "山门外可去满觉陇，绕过泉亭可下月轮山到六和塔。"
	if _at_city_street():
		var flags: Dictionary = _snapshot().flags
		if flags.linan_tea_carried:
			return "茶壶在手上。到隔壁纸铺送茶捎话。"
		if flags.linan_qinglu_box_seen and not flags.linan_qinglu_done:
			if flags.gushan_qinglu_steps_seen:
				return "察过背风的高石阶，可回渡口找简晴芦商量。"
			return "从渡口去孤山，看看高石阶能不能干脚靠岸。"
		if flags.north_jian_threads_seen and not flags.linan_jian_mast_seen:
			return "简晴芦在湖埠等旧帆杆。到渡口边问问她如何独自收帆。"
		if flags.linan_tea_delivered and not flags.linan_song_story_done:
			if flags.autumn_moon_compare_seen:
				return "旧校本对上了渡线。到竹尺旁找宋知书商量。"
			if flags.linan_song_paper_seen:
				return "纸背有渡线。可去平湖秋月问书棚里的严背文。"
			return "宋知书在裁纸案旁。可以看看他留在竹尺下的薄纸。"
		if flags.gushan_album_ready and not flags.get("linan_album_shared", false):
			return "带着孤山画页，可以去纸铺给掌柜看。"
		return "渡口可问船路。官巷口的御街南口通朝天门。"
	return "沿林径去泉亭，走近后可点名牌。也可点舆图回杭州城。"


func _next_city_step() -> String:
	if _site_id() == LIANGZHU_DREAM:
		var state := _snapshot()
		var receipt: Dictionary = state.get("last_result", {})
		match receipt.get("action_id", ""):
			"liangzhu_dream_watch_water":
				if not state.flags.liangzhu_dream_helped:
					return str(receipt.message) + " 去找稻生搭把手。"
			"liangzhu_dream_keep_bank", "liangzhu_dream_move_rice":
				return str(receipt.message) + " 棚前可醒来。"
		return _walk_hint()
	if _site_id() == LIANGZHU:
		var state := _snapshot()
		var receipt: Dictionary = state.get("last_result", {})
		if state.phase == "ready" and receipt.get("event_id") == LIANGZHU_EVENT and receipt.get("option_id") == "reversed":
			return str(receipt.message).get_slice("\n", 1)
	return super._next_city_step()


func _build_header() -> PanelContainer:
	var panel := super._build_header()
	if _town_scene() and not _on_atlas() and _site_id() != LIANGZHU_DREAM:
		var row := panel.get_child(0).get_child(0)
		var atlas_button := _make_button("舆图", "HangzhouReturn", _travel.bind(RETURN_TO_GATE),
			_snapshot().phase != "ready")
		row.add_child(atlas_button)
		row.move_child(atlas_button, 1)
		if _site_id() == NORTH_MARKET:
			var voice := _make_button("配音开" if _voice_player.is_voice_enabled() else "配音关",
				"NorthVoice", _toggle_voice)
			row.add_child(voice)
			row.move_child(voice, 2)
		elif not _at_city_street() and _site_id() != QIANTANG:
			var dock_button := _make_button("回湖埠", "HangzhouReturnDock", _travel.bind(RETURN_TO_DOCK),
				_snapshot().phase != "ready")
			row.add_child(dock_button)
			row.move_child(dock_button, 1)
	return panel


func _build_scene_surface(scene_info: Dictionary) -> void:
	var state := _snapshot()
	var previous_site := _last_site
	_last_site = state.scene
	if previous_site != _last_site:
		_landmark_sound.stop()
	if _visual_run != state.run_id:
		_visual_run = state.run_id
		_landmark_visuals.clear()
		previous_site = ""
	if _on_atlas():
		_build_atlas(scene_info)
		return
	if not _landmark_visuals.has(state.scene):
		_landmark_visuals[state.scene] = {"elapsed": 0.0}
	_visual_state = _landmark_visuals[state.scene]
	if _at_chunxiao():
		var sit_count: int = state.counts.get("chunxiao_sit", 0)
		if sit_count > _visual_state.get("sit_count", sit_count):
			_visual_state.seated = true
		_visual_state.sit_count = sit_count
	var path := _layout_path()
	if not _layouts.has(path):
		_layouts[path] = JSON.parse_string(FileAccess.get_file_as_string(path))
	_route = _layouts[path]
	super._build_scene_surface(scene_info)
	if previous_site == LIANGZHU and _last_site == LIANGZHU_DREAM:
		_show_dream_transition("良渚一梦", "晚期新石器时代 · 水泽边")
	elif previous_site == LIANGZHU_DREAM and _last_site == LIANGZHU:
		_show_dream_transition("梦醒", "良渚 · 仿琮案边")


func _show_dream_transition(title: String, subtitle: String) -> void:
	var cover := ColorRect.new()
	cover.color = Color("#1b302c")
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	_scene_surface.add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation", 10)
	center.add_child(lines)
	for label: Label in [_make_label(title, 46, PAPER_LIGHT, false),
			_make_label(subtitle, 19, Color("#d4dfca"), false)]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lines.add_child(label)
	var fade := cover.create_tween()
	fade.tween_interval(0.5)
	fade.tween_property(cover, "modulate:a", 0.0, 0.8)
	fade.tween_callback(cover.queue_free)


func _create_route_walker() -> Control:
	var landmark: Dictionary = _resident_landmarks.get(_site_id(), {})
	var walker = _create_painting_walker(landmark)
	walker.resident_layout = _route.get("residents", {})
	var gates: Array = landmark.get("gated_interactions", [])
	if _site_id() == QIANTANG:
		gates = QIANTANG_GU_GATES
	elif _at_city_street():
		gates = CITY_GATED_INTERACTIONS + gates
	walker.hidden_interactions = _hidden_activities(gates)
	return walker


func _create_painting_walker(landmark: Dictionary) -> Control:
	if _at_gushan():
		var shore := HuagangWalker.new()
		shore.water_mask = GUSHAN_WATER
		return shore
	if _site_id() == QIANTANG:
		var gate := QiantangWalker.new()
		var flags: Dictionary = _snapshot().flags
		gate.water_mask = QIANTANG_WATER
		gate.basket_returned = flags.qiantang_basket_returned
		gate.watch_finished = flags.qiantang_watch_story_done
		gate.player_perspective = _route.player_perspective
		return gate
	if _at_city_street():
		var street := StreetWalker.new()
		var flags: Dictionary = _snapshot().flags
		street.offer_tea = not flags.linan_tea_carried and not flags.linan_tea_delivered
		street.accept_delivery = flags.linan_tea_carried and not flags.linan_tea_delivered
		street.show_album = flags.gushan_album_ready and not flags.linan_tea_carried and not flags.get("linan_album_shared", false)
		return street
	if _at_huagang():
		return HuagangWalker.new()
	if _at_sudi():
		return SudiWalker.new()
	if _at_chunxiao():
		var pavilion := ChunxiaoWalker.new()
		pavilion.layout = _route
		return pavilion
	if _at_jiuxi():
		return super._create_route_walker()
	if _site_id() == "hangzhou_hupao":
		return RouteWalker.new()
	var shore := WestBankWalker.new()
	shore.water_mask = load(landmark.water) as Texture2D
	shore.look_up_at_y = float(_route.get("look_up_at_y", -1.0))
	shore.valley_mist = landmark.get("mist", false)
	if landmark.get("weather", false):
		var flags: Dictionary = _snapshot().flags
		if flags.hubin_clear_seen:
			shore.lakeside_weather = 2.0
		elif flags.hubin_shelter_seen:
			shore.lakeside_weather = 1.0
	return shore


func _hidden_activities(candidates: Array) -> Array[String]:
	var flags: Dictionary = _snapshot().flags
	var unavailable: Array[String] = []
	for interaction: String in candidates:
		var required: Dictionary = _current_pack().actions[interaction].conditions.flags
		for flag: String in required:
			if flags.get(flag) != required[flag]:
				unavailable.append(interaction)
				break
	return unavailable


func _connect_resident_cards(walker: Control, content_path: String) -> void:
	var site := _site_id()
	if not _resident_profiles.has(site):
		var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(content_path))
		_resident_profiles[site] = content.resident_profiles
	walker.resident_spoke.connect(_show_resident.bind(walker))


func _install_landmark_details(walker: Control, flags: Dictionary) -> void:
	var site := _site_id()
	if _at_city_street():
		LakeLife.new().install(walker, _route.lake_life)
		TeaFlask.new().install(walker, _route.flask.tea_counter, _route.flask.paper_counter, flags)
	elif site == NORTH_MARKET:
		_install_north_show(walker)
	elif _at_gushan() or _at_sudi():
		SudiSampan.new().install(walker, _route.sampan)
	elif _at_jiuxi():
		super._install_landmark_details(walker, flags)
	elif _at_huagang():
		HuagangFish.new().install(walker, _route.fish)
		LakeLife.new().install(walker, _route.waterfowl, MANDARIN_DUCK)
	elif site == "hangzhou_hupao":
		_place_pillar(walker)
		Spring.new().install(walker, _route.water, flags)
	if site == QIANTANG:
		if not _resident_profiles.has(site):
			var profiles := {}
			var roster: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(RESIDENTS))
			for region: Dictionary in roster.regions:
				if region.place == "qiantang_gate":
					for resident: Dictionary in region.people:
						profiles[resident.qiantang_resident] = resident
					break
			_resident_profiles[site] = profiles
		walker.resident_spoke.connect(_show_resident.bind(walker))
	elif _resident_landmarks.has(site):
		_connect_resident_cards(walker, _resident_landmarks[site].content)


func _show_resident(id: String, walker: Control) -> void:
	var profiles: Dictionary = _resident_profiles.get(_site_id(), {})
	if not profiles.has(id):
		walker.end_resident_conversation()
		return
	if is_instance_valid(_resident_card):
		_resident_card.hide()
		_resident_card.queue_free()
	var resident: Dictionary = profiles[id]
	_resident_card = PanelContainer.new()
	_resident_card.name = "GateResidentCard"
	_resident_card.add_theme_stylebox_override("panel", _panel_style(PAPER, BORDER, 7, 1))
	walker.add_child(_resident_card)
	_resident_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_resident_card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var half_width := minf(walker.size.x * 0.43, 275.0)
	_resident_card.offset_left = -half_width
	_resident_card.offset_right = half_width
	_resident_card.offset_bottom = -16.0
	_resident_card.offset_top = -168.0
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	_resident_card.add_child(content)
	var heading := HBoxContainer.new()
	content.add_child(heading)
	var nameplate := _make_label("%s · %s" % [resident.name, resident.role], 20, CINNABAR)
	nameplate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(nameplate)
	var paper := _resident_card
	heading.add_child(_make_button("收起", "GateResidentClose", func() -> void:
		walker.end_resident_conversation()
		paper.queue_free()))
	content.add_child(_make_label("「%s」" % resident.opening_line, 19, INK))
	content.add_child(_make_label(resident.background, 18, MUTED_INK))


func _install_north_show(walker: Control) -> void:
	_north_show = null
	if _menu_open or not _confirmation.is_empty():
		return
	var state := _snapshot()
	if state.event.get("id") != NORTH_EVENT:
		return
	var beat: String = state.event.node
	if not (beat.begins_with("story_") or beat.begins_with("shadow_")):
		return
	var clock: Dictionary = walker.visual_state
	var key := "%s:%d:%s" % [state.run_id, state.sequence, beat]
	if beat == "shadow_a" and clock.get("shadow_key", "") != key:
		clock.shadow_key = key
		clock.shadow_elapsed = 0.0
	_north_show = BeiwaShow.new()
	walker.add_child(_north_show)
	_north_show.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_north_show.setup(beat, clock)


func _build_event_content(parent: VBoxContainer, state: Dictionary) -> void:
	var event: Dictionary = _session.event_view()
	if event.get("event_id") == LIANGZHU_EVENT and event.get("type") == "choice":
		_build_replica_study(parent, event)
		return
	if event.get("event_id") == DUANQIAO_EVENT and event.get("type") == "choice":
		_build_snow_study(parent, event)
		return
	if event.get("event_id") == GUOZHUANG_EVENT and event.get("type") == "choice":
		_build_garden_frames(parent, event)
		return
	if event.get("event_id") == QIANTANG_EVENT and event.get("node_id") == "inspect":
		_build_qiantang_baskets(parent, state, event)
		return
	if event.get("event_id") == NORTH_EVENT:
		super._build_event_content(parent, state)
		var beat: String = event.node_id
		var title := parent.get_child(0) as Label
		if beat.begins_with("story_"):
			title.text = "说书 · 雾里三声"
		elif beat.begins_with("shadow_"):
			title.text = "影戏 · 灯下归鸟"
		var proceed := parent.find_child("DialogContinueButton", true, false) as Button
		if proceed != null and event.node_id == "shadow_a" and is_instance_valid(_north_show):
			proceed.text = "看完这一折"
			proceed.disabled = not _north_show.shadow_done()
			if proceed.disabled:
				_north_show.shadow_finished.connect(func(): proceed.disabled = false, CONNECT_ONE_SHOT)
		elif proceed != null:
			proceed.text = "接着听" if event.node_id == "story_a" else "听完了"
		return
	if event.get("event_id") != GUSHAN_EVENT or event.get("type") != "choice":
		super._build_event_content(parent, state)
		return
	var options: Array = event.options
	var heading := HBoxContainer.new()
	parent.add_child(heading)
	var title := _make_label(event.title, 19, CINNABAR, false)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	heading.add_child(_make_label("林逋《山园小梅》", 17, MUTED_INK, false))
	parent.add_child(_make_label(event.text, 19, INK))
	var preview := GushanAlbum.new()
	parent.add_child(preview)
	preview.setup(_theme_resource.default_font, false)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var group := ButtonGroup.new()
	for option: Dictionary in options:
		if option.id == "leave":
			continue
		var tab := _make_button(option.label, "GushanFrame_" + option.id,
			preview.show_frame.bind(str(option.id)), not option.enabled)
		tab.toggle_mode = true
		tab.button_group = group
		tab.button_pressed = option.id == "plum"
		tab.focus_mode = Control.FOCUS_ALL
		if tab.disabled:
			tab.tooltip_text = "到望桥处点「望石桥」，可解锁远景。"
		row.add_child(tab)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	var stamp := _make_button("落款收卷", "GushanStamp", _collect_gushan_album.bind(preview))
	stamp.focus_mode = Control.FOCUS_ALL
	row.add_child(stamp)
	var close := _make_button("先收起", "GushanClose", _choose_gushan_frame.bind("leave"))
	close.focus_mode = Control.FOCUS_ALL
	row.add_child(close)
	if not state.flags.gushan_bridge_seen:
		parent.add_child(_make_label("到望桥处点「望石桥」，可解锁远景。", 16, MUTED_INK))


func _build_replica_study(parent: VBoxContainer, event: Dictionary) -> void:
	parent.add_child(_make_label(event.title, 19, CINNABAR, false))
	parent.add_child(_make_label(event.text, 19, INK))
	var sample := TextureRect.new()
	sample.texture = REPLICA_SIDE
	sample.custom_minimum_size.y = 218.0
	sample.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sample.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sample.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(sample)
	var views := HBoxContainer.new()
	views.add_theme_constant_override("separation", 8)
	parent.add_child(views)
	var group := ButtonGroup.new()
	var side := _make_button("侧视", "LiangzhuReplicaSide")
	var top := _make_button("俯视", "LiangzhuReplicaTop")
	for button: Button in [side, top]:
		button.toggle_mode = true
		button.button_group = group
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_ALL
		views.add_child(button)
	side.set_pressed_no_signal(true)
	side.pressed.connect(func() -> void: sample.texture = REPLICA_SIDE)
	var answers := HBoxContainer.new()
	answers.add_theme_constant_override("separation", 8)
	parent.add_child(answers)
	var waiting: Array[Button] = []
	for option: Dictionary in event.options:
		var compare: bool = option.id != "leave"
		var answer := _make_button(option.label, "LiangzhuAnswer_" + str(option.id),
			_choose_landmark_option.bind(str(option.id)), compare or not option.enabled)
		answer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		answer.focus_mode = Control.FOCUS_ALL
		answers.add_child(answer)
		if compare and option.enabled:
			waiting.append(answer)
	top.pressed.connect(func() -> void:
		sample.texture = REPLICA_TOP
		for answer: Button in waiting:
			answer.disabled = false)


func _build_snow_study(parent: VBoxContainer, event: Dictionary) -> void:
	parent.add_child(_make_label(event.title, 19, CINNABAR, false))
	parent.add_child(_make_label(event.text, 19, INK))
	var study := TextureRect.new()
	study.texture = SNOW_STUDY
	study.custom_minimum_size.y = 184.0
	study.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	study.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	study.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = SNOW_SHADER
	material.set_shader_parameter("snow_mask", SNOW_MASK)
	study.material = material
	parent.add_child(study)
	var times := HBoxContainer.new()
	times.add_theme_constant_override("separation", 8)
	parent.add_child(times)
	var group := ButtonGroup.new()
	var early := _make_button("雪初晴", "DuanqiaoSnowEarly")
	var sun := _make_button("日照后", "DuanqiaoSnowSun")
	for button: Button in [early, sun]:
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_ALL
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		times.add_child(button)
	early.set_pressed_no_signal(true)
	early.pressed.connect(func() -> void: material.set_shader_parameter("thaw", 0.0))
	var answers := HBoxContainer.new()
	answers.add_theme_constant_override("separation", 8)
	parent.add_child(answers)
	var waiting: Array[Button] = []
	for option: Dictionary in event.options:
		var compare: bool = option.id != "leave"
		var answer := _make_button(option.label, "DuanqiaoAnswer_" + str(option.id),
			_choose_landmark_option.bind(str(option.id)), compare or not option.enabled)
		answer.focus_mode = Control.FOCUS_ALL
		answer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		answers.add_child(answer)
		if compare and option.enabled:
			waiting.append(answer)
	sun.pressed.connect(func() -> void:
		material.set_shader_parameter("thaw", 1.0)
		for answer: Button in waiting:
			answer.disabled = false)


func _scaled_plate_crop(tex: Texture2D, crop: Array) -> Rect2:
	var sx := 1.0
	var sy := 1.0
	if tex != null:
		var ts := tex.get_size()
		sx = ts.x / 1536.0
		sy = ts.y / 1024.0
	return Rect2(float(crop[0]) * sx, float(crop[1]) * sy, float(crop[2]) * sx, float(crop[3]) * sy)


func _build_garden_frames(parent: VBoxContainer, event: Dictionary) -> void:
	parent.add_child(_make_label(event.title, 19, CINNABAR, false))
	parent.add_child(_make_label(event.text, 20, INK))
	var views := HBoxContainer.new()
	views.add_theme_constant_override("separation", 12)
	parent.add_child(views)
	var painting := load(str(_current_scene().background)) as Texture2D
	for option: Dictionary in event.options:
		if option.id == "leave":
			continue
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		views.add_child(column)
		var crop: Array = _route.frames[option.id]
		var atlas := AtlasTexture.new()
		atlas.atlas = painting
		atlas.region = _scaled_plate_crop(painting, crop)
		atlas.filter_clip = true
		var sample := TextureRect.new()
		sample.texture = atlas
		sample.custom_minimum_size.y = 148.0
		sample.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sample.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		column.add_child(sample)
		column.add_child(_make_button(option.label, "GardenFrame_" + str(option.id),
			_choose_landmark_option.bind(str(option.id)), not option.enabled))
	var close := _make_button("再走走", "GardenFrame_leave", _choose_landmark_option.bind("leave"))
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	parent.add_child(close)


func _choose_landmark_option(option: String) -> void:
	var state := _snapshot()
	var event: Dictionary = _session.event_view()
	_choose_option(option, _choice_operation_id(state.run_id, event.event_id, event.node_id, state.sequence, option))


func _build_qiantang_baskets(parent: VBoxContainer, state: Dictionary, event: Dictionary) -> void:
	parent.add_child(_make_label(event.title, 20, CINNABAR, false))
	parent.add_child(_make_label(event.text, 18, INK))
	var baskets := HBoxContainer.new()
	baskets.add_theme_constant_override("separation", 8)
	parent.add_child(baskets)
	var detail := _make_label("点一只篮子，看看提梁和篮盖。", 18, MUTED_INK)
	parent.add_child(detail)
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	parent.add_child(controls)
	var nodes: Dictionary = _current_pack().events[QIANTANG_EVENT].nodes
	var mismatches := {}
	for option: Dictionary in nodes.inspect.options:
		if option.action.is_empty() and option.id != "leave":
			mismatches[option.id] = nodes[option.next].text
	var selected := {"id": ""}
	var submit := _make_button("把这只递过去", "QiantangReturnBasket", func():
		var id: String = selected.id
		if mismatches.has(id):
			detail.text = mismatches[id]
			return
		var operation := _choice_operation_id(state.run_id, event.event_id, event.node_id, state.sequence, id)
		_choose_option(id, operation), true)
	submit.focus_mode = Control.FOCUS_ALL
	submit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(submit)
	var leave_op := _choice_operation_id(state.run_id, event.event_id, event.node_id, state.sequence, "leave")
	var leave := _make_button("先放回去", "QiantangLeaveBaskets", _choose_option.bind("leave", leave_op))
	leave.focus_mode = Control.FOCUS_ALL
	controls.add_child(leave)
	var group := ButtonGroup.new()
	for option: Dictionary in event.options:
		var id: String = option.id
		if id == "leave":
			continue
		var basket: Dictionary = _route.baskets[id]
		var crop: Array = basket.crop
		var picture := AtlasTexture.new()
		picture.atlas = BASKET_ART
		picture.region = _scaled_plate_crop(BASKET_ART, crop)
		picture.filter_clip = true
		var button := _make_button("", "QiantangBasket_" + id, func():
			selected.id = id
			detail.text = basket.detail
			submit.disabled = false)
		button.icon = picture
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.tooltip_text = option.label
		button.accessibility_name = option.label
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_ALL
		button.custom_minimum_size.y = 168.0
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		baskets.add_child(button)


func _layout_portrait() -> void:
	super._layout_portrait()
	if not is_instance_valid(_portrait_bar):
		return
	var event: Dictionary = _snapshot().get("event", {})
	if event.get("id") == GUSHAN_EVENT:
		_portrait_bar.offset_top = -352
	elif event.get("id") == DUANQIAO_EVENT and event.get("node") == "compare":
		_portrait_bar.offset_top = -412
	elif event.get("id") == LIANGZHU_EVENT and event.get("node") == "inspect":
		_portrait_bar.offset_top = -442
	elif event.get("id") == GUOZHUANG_EVENT and event.get("node") == "choose_view":
		_portrait_bar.offset_top = -372
	elif event.get("id") == QIANTANG_EVENT and event.get("node") == "inspect":
		_portrait_bar.offset_top = -405


func _collect_gushan_album(preview: GushanAlbum) -> void:
	_choose_gushan_frame(preview.frame)


func _choose_gushan_frame(option_id: String) -> void:
	var before := _snapshot()
	var event: Dictionary = _session.event_view()
	var operation := _choice_operation_id(before.run_id, event.event_id, event.node_id, before.sequence, option_id)
	_choose_option(option_id, operation)
	var after := _snapshot()
	if option_id != "leave" and after.phase == "ready" and after.sequence > before.sequence:
		_open_journal()


func _build_city_menu() -> void:
	super._build_city_menu()
	if not _journal_open:
		return
	var journal: Array = _snapshot().journal
	var finished := {}
	for index in range(journal.size() - 1, -1, -1):
		var entry: Dictionary = journal[index]
		if entry.action_id in ["gushan_album_plum", "gushan_album_bridge"] and not finished.has(entry.option_id):
			finished[entry.option_id] = entry.action_label
		if finished.size() == 2:
			break
	if finished.is_empty():
		return
	var latest: String = finished.keys()[0]
	var content := _panel_body(_screen.find_child("HupaoJournal", true, false) as PanelContainer)
	var leaf := VBoxContainer.new()
	content.add_child(leaf)
	content.move_child(leaf, 1)
	var heading := HBoxContainer.new()
	leaf.add_child(heading)
	var album := GushanAlbum.new()
	var title := _make_label("孤山题梅", 19, CINNABAR, false)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	var group := ButtonGroup.new()
	for frame: String in finished:
		var tab := _make_button(finished[frame], "GushanJournal_" + frame, album.show_frame.bind(frame))
		tab.toggle_mode = true
		tab.button_group = group
		tab.button_pressed = frame == latest
		tab.focus_mode = Control.FOCUS_ALL
		heading.add_child(tab)
	leaf.add_child(album)
	album.setup(_theme_resource.default_font, true)
	album.show_frame(latest)


func _build_atlas(scene_info: Dictionary) -> void:
	var columns := BoxContainer.new()
	columns.name = "HangzhouAtlasColumns"
	columns.add_theme_constant_override("separation", 1)
	_scene_surface.add_child(columns)
	columns.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var map_column := VBoxContainer.new()
	map_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_column.add_theme_constant_override("separation", 0)
	columns.add_child(map_column)
	_chart = HangzhouChart.new()
	_chart.name = "HangzhouAtlas"
	_chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chart.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_column.add_child(_chart)
	_chart.setup(_atlas, load(str(scene_info.background)), _theme_resource.default_font, _make_atlas_marker)
	var tools := HBoxContainer.new()
	tools.name = "HangzhouMapControls"
	tools.add_theme_constant_override("separation", 6)
	map_column.add_child(tools)
	for item: Array in [
		["全图", "HangzhouMapReset", _chart.reset_view],
		["缩小", "HangzhouMapZoomOut", _chart.zoom_step.bind(-1.0)],
		["放大", "HangzhouMapZoomIn", _chart.zoom_step.bind(1.0)],
		["城湖图", "HangzhouMapCity", _select_atlas_sheet.bind(str(_atlas.current))],
		["北郊图", "HangzhouMapOutskirts", _select_atlas_sheet.bind("liangzhu")],
	]:
		var button := _make_button(item[0], item[1], item[2])
		button.focus_mode = Control.FOCUS_ALL
		button.custom_minimum_size.y = 32.0
		tools.add_child(button)
	var attribution := _make_label("地理数据 © OpenStreetMap", 14, MUTED_INK, false)
	attribution.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	attribution.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	attribution.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tools.add_child(attribution)

	var directory := PanelContainer.new()
	directory.name = "HangzhouRouteDirectory"
	directory.custom_minimum_size.x = 305.0
	directory.add_theme_stylebox_override("panel", _panel_style(PAPER_LIGHT, BORDER, 5, 1, 14))
	columns.add_child(directory)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	directory.add_child(body)

	_place_name = _make_label("", 23, INK)
	body.add_child(_place_name)
	_place_status = _make_label("", 16, TEAL, false)
	body.add_child(_place_status)
	_place_description = _make_label("", 18, MUTED_INK)
	body.add_child(_place_description)
	_departure = _make_button("", "HangzhouDepart", _depart_selected_place)
	_departure.focus_mode = Control.FOCUS_ALL
	body.add_child(_departure)
	body.add_child(HSeparator.new())

	var filters := OptionButton.new()
	_atlas_filters = filters
	filters.name = "HangzhouMapFilter"
	filters.add_theme_font_size_override("font_size", 18)
	filters.add_theme_color_override("font_color", INK)
	filters.add_theme_color_override("font_hover_color", INK)
	filters.add_theme_color_override("font_pressed_color", INK)
	filters.add_theme_stylebox_override("normal", _panel_style(PAPER_DEEP, BORDER, 5, 1, 7))
	filters.add_theme_stylebox_override("hover", _panel_style(PAPER_LIGHT, TEAL, 5, 1, 7))
	filters.add_theme_stylebox_override("pressed", _panel_style(PAPER_DEEP, TEAL, 5, 1, 7))
	var popup := filters.get_popup()
	popup.add_theme_color_override("font_color", INK)
	popup.add_theme_color_override("font_hover_color", INK)
	popup.add_theme_color_override("font_pressed_color", INK)
	popup.add_theme_stylebox_override("panel", _panel_style(PAPER_LIGHT, BORDER, 5, 1, 7))
	popup.add_theme_stylebox_override("hover", _panel_style(PAPER_DEEP, TEAL, 3, 1, 5))
	popup.add_theme_constant_override("v_separation", 9)
	filters.custom_minimum_size.y = 34.0
	filters.add_item("全部去处")
	filters.add_item("已开放")
	for group: Dictionary in _atlas.excursions:
		filters.add_item(group.label)
	filters.select(_atlas_filter)
	filters.item_selected.connect(_set_atlas_filter)
	body.add_child(filters)

	_atlas_scroll = ScrollContainer.new()
	_atlas_scroll.name = "HangzhouAtlasList"
	_atlas_scroll.follow_focus = true
	_atlas_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_atlas_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(_atlas_scroll)
	_atlas_directory = VBoxContainer.new()
	_atlas_directory.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_atlas_directory.add_theme_constant_override("separation", 7)
	_atlas_scroll.add_child(_atlas_directory)

	var legend := HFlowContainer.new()
	legend.add_theme_constant_override("h_separation", 11)
	body.add_child(legend)
	for item: Array in [[HangzhouChart.OPEN_ROAD, "可游览"], [HangzhouChart.PIN_INK, "地标"],
			[HangzhouChart.CITY_ROAD, "城内步行"], [HangzhouChart.OPEN_WATER, "渡船"]]:
		var key := HBoxContainer.new()
		legend.add_child(key)
		var swatch := ColorRect.new()
		swatch.color = item[0]
		swatch.custom_minimum_size = Vector2(12, 3)
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		key.add_child(swatch)
		key.add_child(_make_label(item[1], 15, MUTED_INK, false))
	_rebuild_atlas_directory()


func _set_atlas_filter(index: int) -> void:
	_atlas_filter = index
	_chart.reset_view()
	_rebuild_atlas_directory()


func _select_atlas_sheet(id: String) -> void:
	_chart.reset_view()
	_select_place(id)


func _rebuild_atlas_directory() -> void:
	for child: Node in _atlas_directory.get_children():
		_atlas_directory.remove_child(child)
		child.queue_free()
	_directory_buttons.clear()
	var shown := {}
	for index in range(_atlas.excursions.size()):
		if _atlas_filter >= 2 and _atlas_filter != index + 2:
			continue
		var group: Dictionary = _atlas.excursions[index]
		var ids: Array = group.places.filter(func(id: String) -> bool:
			return _atlas_filter != 1 or _places[id].has("action"))
		if ids.is_empty():
			continue
		_atlas_directory.add_child(_make_label(group.label, 17, TEAL, false))
		var row := HFlowContainer.new()
		row.add_theme_constant_override("h_separation", 6)
		row.add_theme_constant_override("v_separation", 5)
		_atlas_directory.add_child(row)
		for id: String in ids:
			var place: Dictionary = _places[id]
			var button := _make_button(str(place.get("directory_label", place.short)),
				"HangzhouRoute_" + id, _select_place.bind(id))
			button.custom_minimum_size.y = 32.0
			button.focus_mode = Control.FOCUS_ALL
			row.add_child(button)
			_directory_buttons[id] = button
			shown[id] = true
	_atlas_scroll.scroll_vertical = 0
	_chart.show_places(shown)
	_select_place(_selected_place if shown.has(_selected_place) else str(shown.keys().front()))


func _make_atlas_marker(place: Dictionary) -> Button:
	var marker := _make_button(str(place.short), "HangzhouPin_" + str(place.id), _select_place.bind(place.id))
	marker.focus_mode = Control.FOCUS_ALL
	marker.custom_minimum_size.y = 26.0
	marker.add_theme_font_size_override("font_size", 16)
	marker.add_theme_color_override("font_color", Color("#833b28") if place.has("action") else MUTED_INK)
	marker.tooltip_text = str(place.name)
	return marker


func _select_place(id: String) -> void:
	_selected_place = id
	if not _directory_buttons.has(id):
		_atlas_filter = 0
		_atlas_filters.select(0)
		_rebuild_atlas_directory()
		return
	var place: Dictionary = _places[id]
	_chart.select_place(place, true)
	_place_name.text = str(place.name)
	_place_description.text = str(place.detail)
	_departure.visible = place.has("action")
	_departure.text = str(place.get("travel_label", ""))
	_place_status.text = "可游览" if place.has("action") else "地图地标"
	if place.get("precision") == "historical_approximate":
		_place_status.text += " · 历史约址"
	elif place.get("precision") == "area_anchor":
		_place_status.text += " · 景区代表点"
	if place.get("region") == "outskirts":
		_place_status.text += " · 行路示意"
	for key: String in _directory_buttons:
		_directory_buttons[key].modulate = Color("#f0d3a9") if key == id else Color.WHITE


func _depart_selected_place() -> void:
	var action: String = _places[_selected_place].get("action", "")
	if not action.is_empty():
		_travel(action)


func _atlas_place_for_scene(scene: String) -> String:
	if scene == CITY_WALK:
		return _atlas.current
	if scene == NORTH_MARKET:
		return "north_vaudeville"
	for place: Dictionary in _atlas.places:
		if place.get("scene") == scene:
			return place.id
	return _atlas.current


func _travel(action: String) -> void:
	if _session == null or _menu_open or not _confirmation.is_empty() or _snapshot().phase != "ready":
		return
	if action == RETURN_TO_GATE:
		_selected_place = _atlas_place_for_scene(_site_id())
		_atlas_filter = 0
	_run_action(action)


func _on_town_interaction(id: String, captured_run_id: String, captured_revision: int) -> void:
	if id == "linan_open_ferry":
		_selected_place = _atlas.ferry_default
		_atlas_filter = 0
	elif id == "guozhuang_open_frame":
		var flags: Dictionary = _snapshot().flags
		if not (flags.guozhuang_moon_seen and flags.guozhuang_maple_seen):
			_on_town_feedback("先到月门望湖、方窗看枫，再来借景。")
			return
	elif id == "duanqiao_open_snow" and not _snapshot().flags.duanqiao_arch_seen:
		_on_town_feedback("先从北岸看过石拱，再上桥试残雪图。")
		return
	elif id == "liangzhu_enter_dream" and not _snapshot().flags.liangzhu_replica_understood:
		_on_town_feedback("先辨清棚前仿琮的器形。")
		return
	elif id == "liangzhu_dream_open_task":
		var flags: Dictionary = _snapshot().flags
		if flags.liangzhu_dream_helped:
			_on_town_feedback("堤脚的水已经缓了。沿土路到棚前可以醒来。")
			return
		if not flags.liangzhu_dream_water_seen:
			_on_town_feedback("先到堤边察水口，看看水从哪里漫上来的。")
			return
	var revision: int = _snapshot().get("revision", -1)
	super._on_town_interaction(id, captured_run_id, captured_revision)
	var after := _snapshot()
	if after.get("revision", -1) == revision or after.get("last_result", {}).get("action_id") != id:
		return
	if id == "hubin_clear":
		_landmark_sound.stop()
	var landmark: Dictionary = _resident_landmarks.get(_site_id(), {})
	var clip: String = landmark.get("sounds", {}).get(id, "")
	if not clip.is_empty():
		_landmark_sound.stream = load(clip) as AudioStream
		_landmark_sound.play()


func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
		or event is InputEventScreenTouch and event.pressed
		or event is InputEventKey and event.pressed and not event.echo):
		_street_sound.unlock()
	super._input(event)


func _process(delta: float) -> void:
	var scene := _site_id()
	var street := scene in [CITY_WALK, NORTH_MARKET, QIANTANG] and is_instance_valid(_town_walker)
	if scene in [CITY, CITY_WALK, NORTH_MARKET, QIANTANG, HUAGANG, SUDI, CHUNXIAO, GUSHAN] or _resident_landmarks.has(scene):
		_water_audio.volume_db = move_toward(_water_audio.volume_db, -60.0, delta * 48.0)
	else:
		super._process(delta)
	if street:
		var foot_x: float = _town_walker.player_position.x
		var strolling: bool = _town_walker._current()
		_street_sound.blend(delta, true, foot_x, _route.sound, strolling)
		_north_calls.update(scene == NORTH_MARKET, strolling, foot_x, _route.sound.get("calls", []))
	else:
		_street_sound.blend(delta, false, 0.0, {}, false)
		_north_calls.update(false, false, 0.0, [])
