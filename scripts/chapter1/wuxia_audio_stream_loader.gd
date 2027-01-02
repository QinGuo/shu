extends RefCounted
class_name WuxiaAudioStreamLoader

## 外置 48kHz 流式民乐 OST（含垂直分层音轨）与多变体真实战斗拟音加载器（index.pck +0 KB）：
## - Web 端：经 HTTPRequest 拉取 ./audio_stream/manifest.json、music/*.ogg 与 foley/*.ogg，
##           用 AudioStreamOggVorbis.load_from_buffer 解码播放，不进入 index.pck 与 SW CacheStorage。
##           支持 ?audio_cdn= / window.SHU_AUDIO_CDN_URL 外置 CDN 并自动回退同源。
## - 桌面端：同步探测 res://.local/audio_stream/ -> <exe_dir>/audio_stream/ -> user://audio_stream/。
## - Headless 模式：可读取 manifest 做静态/逻辑校验，不产生任何异步 HTTP/播放器孤儿节点。

const MANIFEST_HTTP_NAME := "WuxiaAudioStreamManifestHttp"
const MUSIC_CACHE_CAP := 16
const FOLEY_CACHE_CAP := 64

static var _manifest_loaded: bool = false
static var _manifest_loading: bool = false
static var _music_meta: Dictionary = {}
static var _suite_map: Dictionary = {}
static var _foley_meta: Dictionary = {}
static var _music_cache: Dictionary = {}
static var _music_order: Array[String] = []
static var _foley_cache: Dictionary = {}
static var _foley_order: Array[String] = []
static var _inflight: Dictionary = {}
static var _cdn_disabled: bool = false
static var _manifest_waiters: Array[Callable] = []
static var _foley_rr_cursor: Dictionary = {}


static func _is_headless() -> bool:
	return DisplayServer.get_name() == "headless"


static func is_manifest_loaded() -> bool:
	return _manifest_loaded


static func resolve_audio_root_url(base_href: String, cdn_override: String = "") -> String:
	var ov := cdn_override.strip_edges()
	if not ov.is_empty() and (ov.begins_with("http://") or ov.begins_with("https://") or ov.begins_with("/")):
		if not ov.ends_with("/"):
			ov += "/"
		return ov
	var b := base_href.strip_edges()
	if b.is_empty():
		b = "/"
	if not b.ends_with("/"):
		b += "/"
	return b + "audio_stream/"


static func _web_cdn_override() -> String:
	if not OS.has_feature("web"):
		return ""
	var has_win := bool(JavaScriptBridge.eval("typeof window !== 'undefined' && window.location ? true : false", true))
	if not has_win:
		return ""
	var raw: Variant = JavaScriptBridge.eval("(function(){try{var p=new URLSearchParams(window.location.search).get('audio_cdn');if(p)return p;if(typeof window.SHU_AUDIO_CDN_URL==='string'&&window.SHU_AUDIO_CDN_URL)return window.SHU_AUDIO_CDN_URL;}catch(_e){}return '';})()", true)
	return str(raw) if raw != null else ""


static func _web_base_url() -> String:
	if not OS.has_feature("web"):
		return ""
	var has_win := bool(JavaScriptBridge.eval("typeof window !== 'undefined' && window.location ? true : false", true))
	if not has_win:
		return "/"
	var base := str(JavaScriptBridge.eval("new URL('.', window.location.href).href", true))
	if not base.ends_with("/"):
		base += "/"
	return base


static func _active_web_root() -> String:
	var ov := "" if _cdn_disabled else _web_cdn_override()
	return resolve_audio_root_url(_web_base_url(), ov)


static func _desktop_audio_dir() -> String:
	var local_dir := ProjectSettings.globalize_path("res://.local/audio_stream")
	if FileAccess.file_exists(local_dir.path_join("manifest.json")):
		return local_dir
	var exe_dir := OS.get_executable_path().get_base_dir().path_join("audio_stream")
	if FileAccess.file_exists(exe_dir.path_join("manifest.json")):
		return exe_dir
	var user_dir := ProjectSettings.globalize_path("user://audio_stream")
	if FileAccess.file_exists(user_dir.path_join("manifest.json")):
		return user_dir
	return ""


static func _parse_manifest(raw_text: String) -> bool:
	if raw_text.is_empty():
		return false
	var parsed: Variant = JSON.parse_string(raw_text)
	if not (parsed is Dictionary):
		return false
	var doc: Dictionary = parsed as Dictionary
	var m_m: Variant = doc.get("music", {})
	var s_m: Variant = doc.get("suite_map", {})
	var f_m: Variant = doc.get("foley", {})
	_music_meta = (m_m as Dictionary).duplicate(true) if m_m is Dictionary else {}
	_suite_map = (s_m as Dictionary).duplicate(true) if s_m is Dictionary else {}
	_foley_meta = (f_m as Dictionary).duplicate(true) if f_m is Dictionary else {}
	_manifest_loaded = not _music_meta.is_empty() or not _foley_meta.is_empty()
	return _manifest_loaded


static func ensure_desktop_manifest_loaded() -> bool:
	if _manifest_loaded:
		return true
	if OS.has_feature("web"):
		return false
	var adir := _desktop_audio_dir()
	if adir.is_empty():
		return false
	var raw := FileAccess.get_file_as_string(adir.path_join("manifest.json"))
	return _parse_manifest(raw)


static func prefetch_manifest(host: Node, on_ready: Callable = Callable()) -> void:
	if _manifest_loaded:
		if on_ready.is_valid():
			on_ready.call()
		return
	if not OS.has_feature("web"):
		if ensure_desktop_manifest_loaded() and on_ready.is_valid():
			on_ready.call()
		return
	if on_ready.is_valid() and not _is_headless():
		_manifest_waiters.append(on_ready)
	if _manifest_loading or _is_headless():
		return
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return
	if host.get_node_or_null(MANIFEST_HTTP_NAME) != null:
		return
	_manifest_loading = true
	var used_cdn := (not _cdn_disabled and not _web_cdn_override().is_empty())
	var http := HTTPRequest.new()
	http.name = MANIFEST_HTTP_NAME
	http.use_threads = false
	http.accept_gzip = false
	http.timeout = 15.0
	var url := "%smanifest.json?v=%d" % [_active_web_root(), int(Time.get_unix_time_from_system())]
	var h_ref: WeakRef = weakref(host)
	http.request_completed.connect(func(result: int, code: int, _hdr: PackedStringArray, body: PackedByteArray) -> void:
		_manifest_loading = false
		if is_instance_valid(http):
			if http.get_parent() != null:
				http.get_parent().remove_child(http)
			http.queue_free()
		if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300 and body.size() > 0:
			_parse_manifest(body.get_string_from_utf8())
			var waiters := _manifest_waiters.duplicate()
			_manifest_waiters.clear()
			for cb: Callable in waiters:
				if cb.is_valid():
					cb.call()
		elif used_cdn and not _cdn_disabled:
			_cdn_disabled = true
			var h := h_ref.get_ref() as Node
			if h != null and is_instance_valid(h) and h.is_inside_tree():
				prefetch_manifest(h)
			else:
				_manifest_waiters.clear()
		else:
			_manifest_waiters.clear()
	)
	host.add_child(http)
	var err := http.request(url)
	if err != OK:
		_manifest_loading = false
		if is_instance_valid(http):
			http.queue_free()


static func suite_stem_spec(suite_id: String) -> Dictionary:
	ensure_desktop_manifest_loaded()
	if not _manifest_loaded:
		return {}
	return (_suite_map.get(suite_id, {}) as Dictionary).duplicate()


static func has_music_suite(suite_id: String) -> bool:
	var sp := suite_stem_spec(suite_id)
	var base_id := str(sp.get("base", ""))
	return not base_id.is_empty() and _music_meta.has(base_id)


static func music_track_count() -> int:
	ensure_desktop_manifest_loaded()
	return _music_meta.size()


static func foley_variant_count(cue_id: String) -> int:
	ensure_desktop_manifest_loaded()
	if not _manifest_loaded or not _foley_meta.has(cue_id):
		return 0
	var arr: Variant = _foley_meta.get(cue_id, [])
	return (arr as Array).size() if arr is Array else 0


static func has_foley_cue(cue_id: String) -> bool:
	return foley_variant_count(cue_id) > 0


static func _cache_put_music(track_id: String, st: AudioStreamOggVorbis) -> void:
	if _music_cache.has(track_id):
		return
	_music_cache[track_id] = st
	_music_order.append(track_id)
	while _music_order.size() > MUSIC_CACHE_CAP:
		var evict := str(_music_order.pop_front())
		_music_cache.erase(evict)


static func _cache_put_foley(key: String, st: AudioStreamOggVorbis) -> void:
	if _foley_cache.has(key):
		return
	_foley_cache[key] = st
	_foley_order.append(key)
	while _foley_order.size() > FOLEY_CACHE_CAP:
		var evict := str(_foley_order.pop_front())
		_foley_cache.erase(evict)


static func fetch_music_track(host: Node, track_id: String, on_loaded: Callable) -> void:
	if track_id.is_empty() or _is_headless():
		return
	if not _manifest_loaded:
		prefetch_manifest(host, func() -> void: fetch_music_track(host, track_id, on_loaded))
		return
	if not _music_meta.has(track_id):
		return
	if _music_cache.has(track_id):
		if on_loaded.is_valid():
			on_loaded.call(track_id, _music_cache[track_id] as AudioStreamOggVorbis)
		return
	var meta: Dictionary = _music_meta[track_id] as Dictionary
	var fname := str(meta.get("file", track_id + ".ogg"))
	if not OS.has_feature("web"):
		var adir := _desktop_audio_dir()
		if adir.is_empty():
			return
		var fp := adir.path_join("music").path_join(fname)
		if not FileAccess.file_exists(fp):
			return
		var bytes := FileAccess.get_file_as_bytes(fp)
		if bytes.is_empty():
			return
		var st := AudioStreamOggVorbis.load_from_buffer(bytes)
		if st != null:
			st.loop = true
			_cache_put_music(track_id, st)
			if on_loaded.is_valid():
				on_loaded.call(track_id, st)
		return

	# Web streaming via HTTPRequest
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return
	var inflight_key := "music:" + track_id
	if _inflight.has(inflight_key):
		var cbs: Array = _inflight[inflight_key] as Array
		if on_loaded.is_valid():
			cbs.append(on_loaded)
		return
	_inflight[inflight_key] = [on_loaded] if on_loaded.is_valid() else []
	var http := HTTPRequest.new()
	http.name = "WuxiaMusicFetch_%s" % track_id
	http.use_threads = false
	http.accept_gzip = false
	http.timeout = 25.0
	var url := "%smusic/%s" % [_active_web_root(), fname]
	http.request_completed.connect(func(result: int, code: int, _hdr: PackedStringArray, body: PackedByteArray) -> void:
		var waiters: Array = (_inflight.get(inflight_key, []) as Array).duplicate()
		_inflight.erase(inflight_key)
		if is_instance_valid(http):
			if http.get_parent() != null:
				http.get_parent().remove_child(http)
			http.queue_free()
		if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300 and body.size() > 256:
			var st := AudioStreamOggVorbis.load_from_buffer(body)
			if st != null:
				st.loop = true
				_cache_put_music(track_id, st)
				for cb_v: Variant in waiters:
					if cb_v is Callable and (cb_v as Callable).is_valid():
						(cb_v as Callable).call(track_id, st)
	)
	host.add_child(http)
	var err := http.request(url)
	if err != OK:
		_inflight.erase(inflight_key)
		if is_instance_valid(http):
			http.queue_free()


static func pick_foley_stream(host: Node, cue_id: String) -> AudioStreamOggVorbis:
	if _is_headless() or cue_id.is_empty():
		return null
	if not _manifest_loaded:
		if OS.has_feature("web"):
			prefetch_manifest(host)
			return null
		if not ensure_desktop_manifest_loaded():
			return null
	if not _foley_meta.has(cue_id):
		return null
	var variants: Array = _foley_meta[cue_id] as Array
	if variants.is_empty():
		return null
	var cur := int(_foley_rr_cursor.get(cue_id, 0))
	var v_idx := cur % variants.size()
	_foley_rr_cursor[cue_id] = cur + 1
	var v_meta: Dictionary = variants[v_idx] as Dictionary
	var fname := str(v_meta.get("file", "%s_v%d.ogg" % [cue_id, v_idx]))
	var cache_key := "%s#%d" % [cue_id, v_idx]
	if _foley_cache.has(cache_key):
		return _foley_cache[cache_key] as AudioStreamOggVorbis

	# Also check if any other variant is already cached while we warm this one
	var fallback_cached: AudioStreamOggVorbis = null
	for alt_i in variants.size():
		var alt_k := "%s#%d" % [cue_id, alt_i]
		if _foley_cache.has(alt_k):
			fallback_cached = _foley_cache[alt_k] as AudioStreamOggVorbis
			break

	if not OS.has_feature("web"):
		var adir := _desktop_audio_dir()
		if adir.is_empty():
			return fallback_cached
		var fp := adir.path_join("foley").path_join(fname)
		if not FileAccess.file_exists(fp):
			return fallback_cached
		var bytes := FileAccess.get_file_as_bytes(fp)
		if bytes.is_empty():
			return fallback_cached
		var st := AudioStreamOggVorbis.load_from_buffer(bytes)
		if st != null:
			st.loop = false
			_cache_put_foley(cache_key, st)
			return st
		return fallback_cached

	# Web: warm asynchronously so next hit uses the crisp streamed Ogg sample!
	_prefetch_foley_variant_web(host, cache_key, fname)
	return fallback_cached


static func prewarm_core_foley(host: Node, cue_ids: Array[String]) -> void:
	if _is_headless() or host == null or not is_instance_valid(host):
		return
	if not _manifest_loaded:
		prefetch_manifest(host, func() -> void: prewarm_core_foley(host, cue_ids))
		return
	if not OS.has_feature("web"):
		return
	for cid: String in cue_ids:
		if not _foley_meta.has(cid):
			continue
		var variants: Array = _foley_meta[cid] as Array
		if variants.is_empty():
			continue
		# Warm v0 immediately for zero-latency first strike; v1/v2 warm on demand
		var fname := str((variants[0] as Dictionary).get("file", "%s_v0.ogg" % cid))
		_prefetch_foley_variant_web(host, "%s#0" % cid, fname)


static func _prefetch_foley_variant_web(host: Node, cache_key: String, fname: String) -> void:
	if _foley_cache.has(cache_key) or _inflight.has("foley:" + cache_key):
		return
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return
	_inflight["foley:" + cache_key] = true
	var http := HTTPRequest.new()
	http.name = "WuxiaFoleyFetch_%s" % cache_key.replace("#", "_")
	http.use_threads = false
	http.accept_gzip = false
	http.timeout = 18.0
	var url := "%sfoley/%s" % [_active_web_root(), fname]
	http.request_completed.connect(func(result: int, code: int, _hdr: PackedStringArray, body: PackedByteArray) -> void:
		_inflight.erase("foley:" + cache_key)
		if is_instance_valid(http):
			if http.get_parent() != null:
				http.get_parent().remove_child(http)
			http.queue_free()
		if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300 and body.size() > 128:
			var st := AudioStreamOggVorbis.load_from_buffer(body)
			if st != null:
				st.loop = false
				_cache_put_foley(cache_key, st)
	)
	host.add_child(http)
	var err := http.request(url)
	if err != OK:
		_inflight.erase("foley:" + cache_key)
		if is_instance_valid(http):
			http.queue_free()
