extends RefCounted
class_name WuxiaVoiceStreamer

## 外置流式语音播放器（index.pck 0 KB 增量）：
## - Web 端：经 HTTPRequest 拉取 ./voices/manifest.json 与 ./voices/<clip_id>.ogg，
##           用 AudioStreamOggVorbis.load_from_buffer 解码播放（完全不进 index.pck 与 SW CacheStorage）。
## - 桌面端：同步读取 res://.local/voices/（回退 user://voices/）。
## - Headless 模式：跳过真实音频总线与异步节点，避免污染 UI 审计的孤儿节点计数。

const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")

const STREAM_CACHE_CAP := 48
const PLAYER_NODE_NAME := "WuxiaVoicePlayer"
const MANIFEST_HTTP_NAME := "WuxiaVoiceManifestHttp"

static var _manifest_loaded: bool = false
static var _manifest_loading: bool = false
static var _text_md5_map: Dictionary = {}
static var _clips_meta: Dictionary = {}
static var _stream_cache: Dictionary = {}
static var _cache_order: Array[String] = []
static var _play_seq: int = 0
static var _pending_play: Dictionary = {}
static var _busy_until_msec: int = 0
static var _manifest_waiters: Array[Callable] = []
static var _cdn_disabled: bool = false


static func is_manifest_loaded() -> bool:
	return _manifest_loaded


static func notify_when_manifest_ready(cb: Callable) -> void:
	if not cb.is_valid():
		return
	if _manifest_loaded:
		cb.call()
		return
	if _is_headless():
		return
	_manifest_waiters.append(cb)


static func _is_headless() -> bool:
	return DisplayServer.get_name() == "headless"


static func resolve_voices_root_url(base_href: String, cdn_override: String = "") -> String:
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
	return b + "voices/"


static func _web_voice_cdn_override() -> String:
	if not OS.has_feature("web"):
		return ""
	var has_win := bool(JavaScriptBridge.eval("typeof window !== 'undefined' && window.location ? true : false", true))
	if not has_win:
		return ""
	var raw: Variant = JavaScriptBridge.eval("(function(){try{var p=new URLSearchParams(window.location.search).get('voice_cdn');if(p)return p;if(typeof window.SHU_VOICE_CDN_URL==='string'&&window.SHU_VOICE_CDN_URL)return window.SHU_VOICE_CDN_URL;}catch(_e){}return '';})()", true)
	return str(raw) if raw != null else ""


static func _active_web_voices_root() -> String:
	var ov := "" if _cdn_disabled else _web_voice_cdn_override()
	return resolve_voices_root_url(_web_base_url(), ov)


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


static func text_hash_key(text: String) -> String:
	return text.strip_edges().md5_text().substr(0, 12)


static func _desktop_voice_dir() -> String:
	var local_dir := ProjectSettings.globalize_path("res://.local/voices")
	if FileAccess.file_exists(local_dir.path_join("manifest.json")):
		return local_dir
	var exe_dir := OS.get_executable_path().get_base_dir().path_join("voices")
	if FileAccess.file_exists(exe_dir.path_join("manifest.json")):
		return exe_dir
	var user_dir := ProjectSettings.globalize_path("user://voices")
	if FileAccess.file_exists(user_dir.path_join("manifest.json")):
		return user_dir
	return ""


static func _parse_manifest_text(raw_text: String) -> bool:
	if raw_text.is_empty():
		return false
	var parsed: Variant = JSON.parse_string(raw_text)
	if not (parsed is Dictionary):
		return false
	var doc: Dictionary = parsed as Dictionary
	var m_map: Variant = doc.get("text_md5", {})
	var c_map: Variant = doc.get("clips", {})
	_text_md5_map = (m_map as Dictionary).duplicate() if m_map is Dictionary else {}
	_clips_meta = (c_map as Dictionary).duplicate(true) if c_map is Dictionary else {}
	_manifest_loaded = true
	return true


static func prefetch_manifest(host: Node) -> void:
	if _manifest_loaded or _manifest_loading:
		return
	if not OS.has_feature("web"):
		var vdir := _desktop_voice_dir()
		if vdir.is_empty():
			return
		var raw := FileAccess.get_file_as_string(vdir.path_join("manifest.json"))
		_parse_manifest_text(raw)
		return
	if _is_headless() or host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return
	if host.get_node_or_null(MANIFEST_HTTP_NAME) != null:
		return
	_manifest_loading = true
	var used_cdn := (not _cdn_disabled and not _web_voice_cdn_override().is_empty())
	var http := HTTPRequest.new()
	http.name = MANIFEST_HTTP_NAME
	http.use_threads = false
	http.accept_gzip = false
	http.timeout = 15.0
	var url := "%smanifest.json?v=%d" % [_active_web_voices_root(), int(Time.get_unix_time_from_system())]
	var h_ref: WeakRef = weakref(host)
	http.request_completed.connect(func(result: int, code: int, _hdr: PackedStringArray, body: PackedByteArray) -> void:
		_manifest_loading = false
		if is_instance_valid(http):
			if http.get_parent() != null:
				http.get_parent().remove_child(http)
			http.queue_free()
		if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300 and body.size() > 0:
			_parse_manifest_text(body.get_string_from_utf8())
			_flush_pending_play()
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
				_pending_play.clear()
				_manifest_waiters.clear()
		else:
			_pending_play.clear()
			_manifest_waiters.clear()
	)
	host.add_child(http)
	var err := http.request(url)
	if err != OK:
		_manifest_loading = false
		http.queue_free()


static func _flush_pending_play() -> void:
	if _pending_play.is_empty():
		return
	var p := _pending_play.duplicate()
	_pending_play.clear()
	var seq := int(p.get("seq", -1))
	if seq != _play_seq:
		return
	var h_ref: WeakRef = p.get("host_ref") as WeakRef
	if h_ref == null:
		return
	var h := h_ref.get_ref() as Node
	if h == null or not is_instance_valid(h) or not h.is_inside_tree():
		return
	if h is CanvasItem and not (h as CanvasItem).is_visible_in_tree():
		return
	var cid := str(p.get("clip_id", ""))
	if cid.is_empty():
		cid = resolve_clip_id_for_text(str(p.get("text", "")), str(p.get("fallback_id", "")))
	if not cid.is_empty():
		_play_clip_resolved(h, cid, float(p.get("extra_db", 0.0)), seq)


static func has_voice_for_text(text: String, fallback_id: String = "") -> bool:
	if not _manifest_loaded and not OS.has_feature("web"):
		prefetch_manifest(null)
	return not resolve_clip_id_for_text(text, fallback_id).is_empty()


static func resolve_clip_id_for_text(text: String, fallback_id: String = "") -> String:
	if not _manifest_loaded:
		return ""
	if not text.strip_edges().is_empty():
		var hk := text_hash_key(text)
		if _text_md5_map.has(hk):
			var mapped := str(_text_md5_map[hk])
			if _clips_meta.has(mapped):
				return mapped
	if not fallback_id.is_empty() and _clips_meta.has(fallback_id):
		return fallback_id
	return ""


static func _get_or_create_player(host: Node) -> AudioStreamPlayer:
	var pl := host.get_node_or_null(PLAYER_NODE_NAME) as AudioStreamPlayer
	if pl == null:
		pl = AudioStreamPlayer.new()
		pl.name = PLAYER_NODE_NAME
		pl.bus = "Master"
		host.add_child(pl)
	return pl


static func _cache_put(clip_id: String, stream: AudioStreamOggVorbis) -> void:
	if _stream_cache.has(clip_id):
		return
	_stream_cache[clip_id] = stream
	_cache_order.append(clip_id)
	while _cache_order.size() > STREAM_CACHE_CAP:
		var evict := str(_cache_order.pop_front())
		_stream_cache.erase(evict)


static func _play_stream_on(host: Node, stream: AudioStreamOggVorbis, extra_db: float) -> void:
	if host == null or not is_instance_valid(host) or stream == null:
		return
	var pl := _get_or_create_player(host)
	pl.stop()
	pl.stream = stream
	pl.volume_db = SettingsStore.voice_db_offset() + extra_db
	pl.play()
	_busy_until_msec = Time.get_ticks_msec() + maxi(500, int(ceilf(stream.get_length() * 1000.0)))


static func _play_clip_resolved(host: Node, clip_id: String, extra_db: float, my_seq: int) -> bool:
	if not _clips_meta.has(clip_id):
		return false
	if _is_headless():
		return true
	if _stream_cache.has(clip_id):
		_play_stream_on(host, _stream_cache[clip_id] as AudioStreamOggVorbis, extra_db)
		return true
	if not OS.has_feature("web"):
		var vdir := _desktop_voice_dir()
		if vdir.is_empty():
			return false
		var fp := vdir.path_join(clip_id + ".ogg")
		if not FileAccess.file_exists(fp):
			return false
		var bytes := FileAccess.get_file_as_bytes(fp)
		if bytes.is_empty():
			return false
		var st := AudioStreamOggVorbis.load_from_buffer(bytes)
		if st == null:
			return false
		_cache_put(clip_id, st)
		_play_stream_on(host, st, extra_db)
		return true

	# Web streaming via HTTPRequest + AudioStreamOggVorbis.load_from_buffer
	if not host.is_inside_tree():
		return false
	_busy_until_msec = Time.get_ticks_msec() + 3500
	var http := HTTPRequest.new()
	http.name = "WuxiaVoiceFetch_%d" % my_seq
	http.use_threads = false
	http.accept_gzip = false
	http.timeout = 18.0
	var url := "%s%s.ogg" % [_active_web_voices_root(), clip_id]
	var h_ref: WeakRef = weakref(host)
	http.request_completed.connect(func(result: int, code: int, _hdr: PackedStringArray, body: PackedByteArray) -> void:
		if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300 and body.size() > 128:
			var st := AudioStreamOggVorbis.load_from_buffer(body)
			if st != null:
				_cache_put(clip_id, st)
				var h := h_ref.get_ref() as Node
				if my_seq == _play_seq and h != null and is_instance_valid(h) and h.is_inside_tree():
					var vis_ok := true
					if h is CanvasItem:
						vis_ok = (h as CanvasItem).is_visible_in_tree()
					if vis_ok and not SettingsStore.is_voice_muted():
						_play_stream_on(h, st, extra_db)
		elif my_seq == _play_seq:
			_busy_until_msec = 0
		if is_instance_valid(http):
			http.queue_free()
	)
	host.add_child(http)
	var err := http.request(url)
	if err != OK:
		_busy_until_msec = 0
		http.queue_free()
		return false
	return true


static func play_for_text(host: Node, text: String, fallback_id: String = "", extra_db: float = 0.0) -> bool:
	if host == null or not is_instance_valid(host) or SettingsStore.is_voice_muted():
		return false
	if not _manifest_loaded:
		prefetch_manifest(host)
		if not _manifest_loaded:
			if OS.has_feature("web") and not _is_headless():
				_play_seq += 1
				_pending_play = {
					"seq": _play_seq,
					"host_ref": weakref(host),
					"text": text,
					"fallback_id": fallback_id,
					"clip_id": "",
					"extra_db": extra_db,
				}
				return true
			return false
	var cid := resolve_clip_id_for_text(text, fallback_id)
	if cid.is_empty():
		return false
	_play_seq += 1
	var existing_pl := host.get_node_or_null(PLAYER_NODE_NAME) as AudioStreamPlayer
	if existing_pl != null:
		existing_pl.stop()
	return _play_clip_resolved(host, cid, extra_db, _play_seq)


static func play_clip(host: Node, clip_id: String, extra_db: float = 0.0) -> bool:
	if host == null or not is_instance_valid(host) or clip_id.is_empty() or SettingsStore.is_voice_muted():
		return false
	if not _manifest_loaded:
		prefetch_manifest(host)
		if not _manifest_loaded:
			if OS.has_feature("web") and not _is_headless():
				_play_seq += 1
				_pending_play = {
					"seq": _play_seq,
					"host_ref": weakref(host),
					"text": "",
					"fallback_id": "",
					"clip_id": clip_id,
					"extra_db": extra_db,
				}
				return true
			return false
	if not _clips_meta.has(clip_id):
		return false
	_play_seq += 1
	var existing_pl := host.get_node_or_null(PLAYER_NODE_NAME) as AudioStreamPlayer
	if existing_pl != null:
		existing_pl.stop()
	return _play_clip_resolved(host, clip_id, extra_db, _play_seq)


static func refresh_volume_on(host: Node) -> void:
	if host == null or not is_instance_valid(host):
		return
	var pl := host.get_node_or_null(PLAYER_NODE_NAME) as AudioStreamPlayer
	if pl != null:
		if SettingsStore.is_voice_muted():
			pl.stop()
		else:
			pl.volume_db = SettingsStore.voice_db_offset()


static func stop_on(host: Node) -> void:
	_play_seq += 1
	_busy_until_msec = 0
	_pending_play.clear()
	if host == null or not is_instance_valid(host):
		return
	var pl := host.get_node_or_null(PLAYER_NODE_NAME) as AudioStreamPlayer
	if pl != null:
		pl.stop()


static func is_busy_on(host: Node) -> bool:
	if host != null and is_instance_valid(host):
		var pl := host.get_node_or_null(PLAYER_NODE_NAME) as AudioStreamPlayer
		if pl != null and pl.playing:
			return true
	return Time.get_ticks_msec() < _busy_until_msec


static func sample_voice_energy_on(host: Node) -> float:
	if _is_headless() or host == null or not is_instance_valid(host):
		return 0.0
	var pl := host.get_node_or_null(PLAYER_NODE_NAME) as AudioStreamPlayer
	if pl == null or not pl.playing or pl.stream == null:
		return 0.0
	var pos := pl.get_playback_position()
	var dur := pl.stream.get_length()
	var tail_gate := clampf((dur - pos) / 0.16, 0.0, 1.0) if dur > 0.2 else 1.0
	var bus_env := 0.0
	var peak_db := AudioServer.get_bus_peak_volume_left_db(0, 0)
	if is_finite(peak_db) and peak_db > -52.0:
		bus_env = clampf((peak_db + 44.0) / 28.0, 0.0, 1.0)
	var syl_env := clampf(0.48 + 0.34 * sin(pos * 27.0) + 0.26 * sin(pos * 43.0 + 1.1), 0.0, 1.0) * (0.65 + 0.35 * sin(pos * 9.5))
	return clampf(maxf(bus_env, syl_env * 0.82) * tail_gate, 0.0, 1.0)
