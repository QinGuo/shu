extends PanelContainer
class_name CityPackStreamer

## 按需分包加载器（「双城水墨扁舟过渡」）：
##  - 桌面端与测试环境：本地资源齐全，同帧同步无感直进。
##  - Web 端：主包仅含《蜀山三日》与全部 3D 战棋舞台（首屏轻量秒开）；
##    当玩家首次点击「成都城」或「杭州城」时，经由 HTTPRequest 按需流式下载对应分包（.pck），
##    调用 ProjectSettings.load_resource_pack 挂载后无缝入城。

const STREAM_VERSION := "cities13"

const NEW_SCENIC_PLATE_PACK: Dictionary = {
	"stage_shushan_cangjing": {"pack": "sword_arts", "file": "plate_shushan_cangjing.webp"},
	"stage_shushan_jianzhong": {"pack": "sword_arts", "file": "plate_shushan_jianzhong.webp"},
	"stage_shushan_waterfall": {"pack": "sword_arts", "file": "plate_shushan_waterfall.webp"},
	"stage_shushan_snow_peak": {"pack": "sword_arts", "file": "plate_shushan_snow_peak.webp"},
	"stage_shushan_alchemy": {"pack": "sword_arts", "file": "plate_shushan_alchemy.webp"},
	"stage_cangxuan_ruins": {"pack": "sword_arts", "file": "plate_cangxuan_ruins.webp"},
	"stage_tianheng_summit": {"pack": "sword_arts", "file": "plate_tianheng_summit.webp"},
	"stage_north_pass_snow": {"pack": "sword_arts", "file": "plate_north_pass_snow.webp"},
	"stage_autumn_arena": {"pack": "sword_arts", "file": "plate_autumn_arena.webp"},
	"stage_qingcheng_gate": {"pack": "sword_arts", "file": "plate_qingcheng_gate.webp"},
	"stage_century_music_square": {"pack": "sword_arts", "file": "plate_century_music_square.webp"},
	"stage_chengdu_brocade": {"pack": "chengdu", "file": "plate_chengdu_brocade.webp"},
	"stage_chengdu_wuhou": {"pack": "chengdu", "file": "plate_chengdu_wuhou.webp"},
	"stage_chengdu_caotang": {"pack": "chengdu", "file": "plate_chengdu_caotang.webp"},
	"stage_chengdu_qingyang": {"pack": "chengdu", "file": "plate_chengdu_qingyang.webp"},
	"stage_chengdu_xuetao": {"pack": "chengdu", "file": "plate_chengdu_xuetao.webp"},
	"stage_hangzhou_lotus_yard": {"pack": "hangzhou", "file": "plate_hangzhou_lotus_yard.webp"},
	"stage_hangzhou_autumn_moon": {"pack": "hangzhou", "file": "plate_hangzhou_autumn_moon.webp"},
	"stage_hangzhou_huagang": {"pack": "hangzhou", "file": "plate_hangzhou_huagang.webp"},
	"stage_hangzhou_leifeng": {"pack": "hangzhou", "file": "plate_hangzhou_leifeng.webp"},
	"stage_hangzhou_three_pools": {"pack": "hangzhou", "file": "plate_hangzhou_three_pools.webp"},
}

const INK := Color("#2c2924")
const MUTED := Color("#6b6256")
const PAPER := Color("#f6efe1")
const BORDER := Color("#a89370")
const JADE := Color("#2f6356")

static var _current_loader: Control = null
static var _sword_arts_callbacks: Array[Callable] = []

var _city_id: String = ""
var _pck_user_path: String = ""
var _on_ready: Callable
var _on_cancel: Callable
var _http: HTTPRequest
var _bar: ProgressBar
var _status_lbl: Label
var _cancel_btn: Button
var _done := false
var _using_js_fetch := false


static func pack_filename(city_id: String) -> String:
	if city_id == "sword_arts":
		return "sword_arts.pck"
	return "chengdu.pck" if city_id == "chengdu" else "hangzhou.pck"


static func game_manifest_path(city_id: String) -> String:
	return "res://games/" + ("shu_release/game.json" if city_id == "chengdu" else "shu_hangzhou/game.json")


static func host_script_path(city_id: String) -> String:
	# Construct dynamically so core closure scanner never bundles city hosts into index.pck.
	var prefix := "res://scripts/" + "chapter1/"
	var leaf := "chapter1_chengdu_host_view.gd" if city_id == "chengdu" else "chapter1_hangzhou_host_view.gd"
	return prefix + leaf


static func _register_pack_uids() -> void:
	for glb_path: String in [
		"res://assets/art/town_volume_character/jiang-town.glb",
		"res://assets/art/town_volume_cast/tea-seller.glb",
		"res://assets/art/town_volume_cast/tea-patron.glb",
	]:
		if not ResourceLoader.exists(glb_path):
			continue
		for dep_v: Variant in ResourceLoader.get_dependencies(glb_path):
			var parts := str(dep_v).split("::::")
			if parts.size() >= 2 and parts[0].begins_with("uid://"):
				var uid_i := ResourceUID.text_to_id(parts[0])
				if uid_i != ResourceUID.INVALID_ID and not ResourceUID.has_id(uid_i):
					ResourceUID.add_id(uid_i, parts[1])


static func is_city_ready(city_id: String) -> bool:
	return ResourceLoader.exists(game_manifest_path(city_id)) and ResourceLoader.exists(host_script_path(city_id))


static func instantiate_city_host(city_id: String) -> Control:
	if not is_city_ready(city_id):
		return null
	var scr := ResourceLoader.load(host_script_path(city_id)) as Script
	if scr == null:
		return null
	return scr.new() as Control


static func ensure_city_loaded(parent: Node, city_id: String, theme_res: Theme, on_ready: Callable, on_cancel: Callable = Callable()) -> void:
	if is_city_ready(city_id):
		on_ready.call()
		return
	var ram_path := "/tmp/stream_%s_%s.pck" % [city_id, STREAM_VERSION]
	var cached_path := "user://stream_%s_%s.pck" % [city_id, STREAM_VERSION]
	for p_cand: String in [ram_path, cached_path]:
		if FileAccess.file_exists(p_cand):
			if ProjectSettings.load_resource_pack(p_cand, false) and is_city_ready(city_id):
				_register_pack_uids()
				on_ready.call()
				return
	if is_instance_valid(_current_loader):
		return
	var overlay := new()
	overlay.name = "CityPackStreamOverlay"
	if theme_res != null:
		overlay.theme = theme_res
	_current_loader = overlay
	parent.add_child(overlay)
	overlay._begin_stream(city_id, cached_path, on_ready, on_cancel)


static func is_sword_arts_ready() -> bool:
	var extra_probe := "res://assets/art/" + "chapter1_cast/" + "hd2d_poses_heroines.webp"
	return (
		ResourceLoader.exists("res://assets/art/jiang_sword_cycle/action-chuanyun/atlas-00.png")
		and ResourceLoader.exists("res://assets/art/ending_cgs/cg_story_north_pass_snow.webp")
		and ResourceLoader.exists(extra_probe)
	)


static func ensure_sword_arts_loaded(parent: Node, on_ready: Callable) -> void:
	if not OS.has_feature("web") or is_sword_arts_ready():
		if on_ready.is_valid():
			on_ready.call()
		return
	if on_ready.is_valid():
		_sword_arts_callbacks.append(on_ready)
	prefetch_sword_arts_pack(parent)


static func ensure_sword_arts_pack_overlay(parent: Node, theme_res: Theme, on_ready: Callable, on_cancel: Callable = Callable()) -> void:
	if not OS.has_feature("web") or is_sword_arts_ready():
		if on_ready.is_valid():
			on_ready.call()
		return
	var ram_path := "/tmp/stream_sword_arts_%s.pck" % STREAM_VERSION
	if FileAccess.file_exists(ram_path):
		if ProjectSettings.load_resource_pack(ram_path, false) and is_sword_arts_ready():
			_register_pack_uids()
			if on_ready.is_valid():
				on_ready.call()
			return
	if is_instance_valid(_current_loader):
		if on_ready.is_valid():
			_sword_arts_callbacks.append(on_ready)
		return
	var overlay := new()
	overlay.name = "SwordArtsPackStreamOverlay"
	if theme_res != null:
		overlay.theme = theme_res
	_current_loader = overlay
	parent.add_child(overlay)
	overlay._begin_stream("sword_arts", ram_path, on_ready, on_cancel)


static func is_stage_plate_ready(stage_id: String) -> bool:
	if not OS.has_feature("web") or not NEW_SCENIC_PLATE_PACK.has(stage_id):
		return true
	var spec: Dictionary = NEW_SCENIC_PLATE_PACK[stage_id] as Dictionary
	var leaf := str(spec.get("file", ""))
	if leaf.is_empty():
		return true
	# Build path dynamically so core closure scanner never pulls sub-pack plates into index.pck.
	var p := "res://assets/art/" + "battle_plates/" + leaf
	return ResourceLoader.exists(p)


static func stage_plate_pack_name(stage_id: String) -> String:
	if not NEW_SCENIC_PLATE_PACK.has(stage_id):
		return ""
	return str((NEW_SCENIC_PLATE_PACK[stage_id] as Dictionary).get("pack", ""))


static func stage_id_for_plate_path(res_path: String) -> String:
	if res_path.is_empty():
		return ""
	var leaf := res_path.get_file()
	if leaf.is_empty():
		return ""
	for sid_v: Variant in NEW_SCENIC_PLATE_PACK.keys():
		var spec := NEW_SCENIC_PLATE_PACK[sid_v] as Dictionary
		if str(spec.get("file", "")) == leaf:
			return str(sid_v)
	return ""


static func ensure_stage_plate_loaded(parent: Node, stage_id: String, theme_res: Theme, on_ready: Callable, on_cancel: Callable = Callable()) -> void:
	if is_stage_plate_ready(stage_id):
		if on_ready.is_valid():
			on_ready.call()
		return
	var pk := stage_plate_pack_name(stage_id)
	if pk == "chengdu" or pk == "hangzhou":
		ensure_city_loaded(parent, pk, theme_res, on_ready, on_cancel)
		return
	if pk == "sword_arts":
		var ram_path := "/tmp/stream_sword_arts_%s.pck" % STREAM_VERSION
		if FileAccess.file_exists(ram_path):
			if ProjectSettings.load_resource_pack(ram_path, false) and is_stage_plate_ready(stage_id):
				_register_pack_uids()
				if on_ready.is_valid():
					on_ready.call()
				return
		if is_instance_valid(_current_loader):
			if on_ready.is_valid():
				_sword_arts_callbacks.append(on_ready)
			return
		var overlay := new()
		overlay.name = "SwordArtsPackStreamOverlay"
		if theme_res != null:
			overlay.theme = theme_res
		_current_loader = overlay
		parent.add_child(overlay)
		overlay._begin_stream("sword_arts", ram_path, on_ready, on_cancel)
		return
	if on_ready.is_valid():
		on_ready.call()


static func _flush_sword_arts_callbacks() -> void:
	var cbs := _sword_arts_callbacks.duplicate()
	_sword_arts_callbacks.clear()
	for cb: Callable in cbs:
		if cb.is_valid():
			cb.call()


static func prefetch_sword_arts_pack(parent: Node) -> void:
	if parent == null or not is_instance_valid(parent) or not OS.has_feature("web"):
		return
	if is_sword_arts_ready():
		_flush_sword_arts_callbacks()
		return
	var cached_path := "/tmp/stream_sword_arts_%s.pck" % STREAM_VERSION
	if FileAccess.file_exists(cached_path):
		if ProjectSettings.load_resource_pack(cached_path, false):
			_register_pack_uids()
			_flush_sword_arts_callbacks()
			return
	if parent.get_node_or_null("SwordArtsPrefetchHttp") != null or parent.get_node_or_null("SwordArtsPrefetchPoll") != null:
		return
	var base_url := "/"
	if JavaScriptBridge.eval("typeof window !== 'undefined' && window.location ? true : false", true):
		base_url = str(JavaScriptBridge.eval("new URL('.', window.location.href).href", true))
		if not base_url.ends_with("/"):
			base_url += "/"
	var pack_url := "%ssword_arts.pck?v=%s" % [base_url, STREAM_VERSION]
	var has_bg_fetch := bool(JavaScriptBridge.eval("typeof window.__shuFetchBgPack === 'function'", true))
	if has_bg_fetch:
		JavaScriptBridge.eval("window.__shuBgPackState = { done: false, ok: false, error: '' };", true)
		JavaScriptBridge.eval("window.__shuFetchBgPack(%s, %s)" % [JSON.stringify(pack_url), JSON.stringify(cached_path)], true)
		var poll := Timer.new()
		poll.name = "SwordArtsPrefetchPoll"
		poll.wait_time = 0.2
		poll.autostart = true
		poll.timeout.connect(func() -> void:
			var st_json := str(JavaScriptBridge.eval("JSON.stringify(window.__shuBgPackState || {})", true))
			var parsed: Variant = JSON.parse_string(st_json)
			if parsed is Dictionary and bool((parsed as Dictionary).get("done", false)):
				poll.stop()
				poll.queue_free()
				if bool((parsed as Dictionary).get("ok", false)) and FileAccess.file_exists(cached_path):
					if ProjectSettings.load_resource_pack(cached_path, false):
						_register_pack_uids()
						_flush_sword_arts_callbacks()
		)
		parent.add_child(poll)
		return
	var http := HTTPRequest.new()
	http.name = "SwordArtsPrefetchHttp"
	http.use_threads = false
	http.accept_gzip = false
	http.download_chunk_size = 4194304
	http.download_file = cached_path
	http.timeout = 90.0
	http.request_completed.connect(func(result: int, code: int, _hdr: PackedStringArray, _body: PackedByteArray) -> void:
		if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300 and FileAccess.file_exists(cached_path):
			if ProjectSettings.load_resource_pack(cached_path, false):
				_register_pack_uids()
				_flush_sword_arts_callbacks()
		if is_instance_valid(http):
			http.queue_free()
	)
	parent.add_child(http)
	http.request(pack_url)


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 60
	var backdrop := StyleBoxFlat.new()
	backdrop.bg_color = Color(0.11, 0.12, 0.10, 0.78)
	add_theme_stylebox_override("panel", backdrop)


func _begin_stream(city_id: String, user_path: String, on_ready: Callable, on_cancel: Callable) -> void:
	_city_id = city_id
	_pck_user_path = user_path
	_on_ready = on_ready
	_on_cancel = on_cancel

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(560.0, 230.0)
	var st := WuxiaUiPolish.scroll_panel_style(PAPER, Color("#8b754f"), 9, 2, 24, true)
	card.add_theme_stylebox_override("panel", st)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var city_title := "扁舟顺锦江南下 · 载入成都城长卷" if city_id == "chengdu" else ("剑匣启封 · 载入蜀山秘境画卷" if city_id == "sword_arts" else "画舫东赴钱塘 · 载入杭州城长卷")
	var accent_col := Color("#c87248") if city_id == "chengdu" else (Color("#5e8f8b") if city_id == "sword_arts" else Color("#4a809c"))
	var badge_text := "锦官 · 分卷" if city_id == "chengdu" else ("蜀山 · 秘卷" if city_id == "sword_arts" else "钱塘 · 分卷")
	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 10)
	vb.add_child(hdr_row)
	var badge := Label.new()
	badge.text = badge_text
	badge.add_theme_font_size_override("font_size", 14)
	badge.add_theme_color_override("font_color", Color("#fff9ee"))
	var badge_bg := StyleBoxFlat.new()
	badge_bg.bg_color = accent_col
	badge_bg.border_color = Color("#e8c87e")
	badge_bg.set_border_width_all(1)
	badge_bg.set_corner_radius_all(4)
	badge_bg.content_margin_left = 8
	badge_bg.content_margin_right = 8
	badge_bg.content_margin_top = 2
	badge_bg.content_margin_bottom = 2
	badge.add_theme_stylebox_override("normal", badge_bg)
	hdr_row.add_child(badge)
	var title := Label.new()
	title.text = city_title
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", INK)
	hdr_row.add_child(title)

	var sub := Label.new()
	sub.text = "首次入城按需载入 2D 长卷与坊市风物分包，载入后本次游玩即可随时出入。"
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", MUTED)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(sub)

	_bar = ProgressBar.new()
	_bar.custom_minimum_size.y = 18
	_bar.min_value = 0.0
	_bar.max_value = 100.0
	_bar.value = 0.0
	_bar.show_percentage = false
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color("#dfd2b5")
	bar_bg.border_color = Color("#a98643")
	bar_bg.set_border_width_all(1)
	bar_bg.set_corner_radius_all(5)
	_bar.add_theme_stylebox_override("background", bar_bg)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = JADE
	bar_fill.set_corner_radius_all(4)
	_bar.add_theme_stylebox_override("fill", bar_fill)
	vb.add_child(_bar)

	_status_lbl = Label.new()
	_status_lbl.text = "正在连接分包文件…"
	_status_lbl.add_theme_font_size_override("font_size", 16)
	_status_lbl.add_theme_color_override("font_color", JADE)
	vb.add_child(_status_lbl)

	var hrow := HBoxContainer.new()
	vb.add_child(hrow)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hrow.add_child(sp)
	_cancel_btn = Button.new()
	_cancel_btn.text = "暂且返回"
	_cancel_btn.custom_minimum_size = Vector2(108.0, 32.0)
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color("#e6dcc6")
	bs.border_color = BORDER
	bs.set_border_width_all(1)
	bs.set_corner_radius_all(5)
	_cancel_btn.add_theme_stylebox_override("normal", bs)
	_cancel_btn.add_theme_color_override("font_color", INK)
	_cancel_btn.pressed.connect(_cancel_stream)
	hrow.add_child(_cancel_btn)

	if not OS.has_feature("web"):
		_fail_stream("本地未找到 %s，无法直接加载分包。" % pack_filename(city_id))
		return

	var base_url := str(JavaScriptBridge.eval("new URL('.', window.location.href).href", true))
	if not base_url.ends_with("/"):
		base_url += "/"
	var full_url := "%s%s?v=%s" % [base_url, pack_filename(city_id), STREAM_VERSION]

	var has_fast_fetch := bool(JavaScriptBridge.eval("typeof window.__shuFetchPack === 'function'", true))
	if has_fast_fetch:
		_using_js_fetch = true
		var vfs_path := "/tmp/stream_%s_%s.pck" % [city_id, STREAM_VERSION]
		_pck_user_path = vfs_path
		JavaScriptBridge.eval("window.__shuFetchPack(%s, %s)" % [JSON.stringify(full_url), JSON.stringify(vfs_path)], true)
		return

	_http = HTTPRequest.new()
	_http.use_threads = false
	_http.accept_gzip = false
	_http.download_chunk_size = 4194304
	_http.download_file = _pck_user_path
	add_child(_http)
	_http.request_completed.connect(_on_request_completed)
	var err := _http.request(full_url)
	if err != OK:
		_fail_stream("分包请求启动失败（错误码 %d）。" % err)


func _process(_delta: float) -> void:
	if _done:
		return
	if _using_js_fetch:
		var st_json := str(JavaScriptBridge.eval("JSON.stringify(window.__shuPackState || {})", true))
		var parsed: Variant = JSON.parse_string(st_json)
		if parsed is Dictionary:
			var d := parsed as Dictionary
			var got := float(d.get("loaded", 0))
			var total := float(d.get("total", 0))
			if total > 0.0:
				var pct := clampf(got / total * 100.0, 0.0, 100.0)
				_bar.value = pct
				_status_lbl.text = "载入进度：%.1f / %.1f MB（%.0f%%）" % [got / 1048576.0, total / 1048576.0, pct]
			elif got > 0.0:
				_status_lbl.text = "已接收 %.1f MB…" % (got / 1048576.0)
			if bool(d.get("done", false)):
				if bool(d.get("ok", false)):
					_on_request_completed(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), PackedByteArray())
				else:
					_fail_stream("分包下载失败（%s）。" % str(d.get("error", "连接异常")))
		return
	if not is_instance_valid(_http):
		return
	var got_h := _http.get_downloaded_bytes()
	var total_h := _http.get_body_size()
	if total_h > 0:
		var pct_h := clampf(float(got_h) / float(total_h) * 100.0, 0.0, 100.0)
		_bar.value = pct_h
		_status_lbl.text = "载入进度：%.1f / %.1f MB（%.0f%%）" % [float(got_h) / 1048576.0, float(total_h) / 1048576.0, pct_h]
	elif got_h > 0:
		_status_lbl.text = "已接收 %.1f MB…" % (float(got_h) / 1048576.0)


func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	if _done:
		return
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		_fail_stream("分包下载失败（HTTP %d / %d）。" % [response_code, result])
		return
	_status_lbl.text = "正在挂载长卷资源…"
	_bar.value = 100.0
	var ok_mount := ProjectSettings.load_resource_pack(_pck_user_path, false)
	var ready_now := is_sword_arts_ready() if _city_id == "sword_arts" else is_city_ready(_city_id)
	if not ok_mount or not ready_now:
		_fail_stream("分包挂载未通过校验，请刷新页面重试。")
		return
	_register_pack_uids()
	_done = true
	if _current_loader == self:
		_current_loader = null
	queue_free()
	if _city_id == "sword_arts":
		_flush_sword_arts_callbacks()
	if _on_ready.is_valid():
		_on_ready.call()


func _fail_stream(msg: String) -> void:
	_done = true
	if is_instance_valid(_status_lbl):
		_status_lbl.text = msg
		_status_lbl.add_theme_color_override("font_color", Color("#8a392c"))
	if is_instance_valid(_cancel_btn):
		_cancel_btn.text = "返回"


func _cancel_stream() -> void:
	_done = true
	if _using_js_fetch and OS.has_feature("web"):
		JavaScriptBridge.eval("if(window.__shuPackAbort){window.__shuPackAbort.abort();}", true)
	if is_instance_valid(_http):
		_http.cancel_request()
	if _current_loader == self:
		_current_loader = null
	queue_free()
	if _on_cancel.is_valid():
		_on_cancel.call()
