extends Node

## Persistent scene atmosphere, weather, rain audio, and ambient life controller
## for Chapter 1 scenes (tingyu_corridor, mountain_gate, back_mountain).
## Presentation-only: never modifies EngineSession state, clock, or stats.

signal status_hint(text: String)

const WeatherScript := preload("res://scripts/weather.gd")
const TingyuAmbientLifeScript := preload("res://scripts/tingyu_ambient_life.gd")
const CourtyardEnvScript := preload("res://scripts/courtyard_environment.gd")
const CourtyardCatScript := preload("res://scripts/courtyard_cat.gd")
const EnvironmentPresenterScript := preload("res://scripts/environment_presenter.gd")

const WEATHER_ORDER := ["cloudy", "clear", "light_rain"]
const WEATHER_LABELS := {
	"clear": "晴",
	"cloudy": "多云",
	"light_rain": "小雨",
}

const TINGYU_SIZE := Vector2(1416.0, 526.0)
const COURTYARD_SIZE := Vector2(1280.0, 720.0)
const TINGYU_DEFAULT_BACKDROP := "res://assets/art/weather3/tingyu-clean-v3.png"
const SEASON_TINGYU_BACKDROPS := {
	"blossom": "res://assets/art/weather3/seasons/tingyu_spring.webp",
	"firefly": "res://assets/art/weather3/seasons/tingyu_summer.webp",
	"maple": "res://assets/art/weather3/seasons/tingyu_autumn.webp",
	"frost": "res://assets/art/weather3/seasons/tingyu_winter.webp",
}

var weather_id: String = "cloudy"
var dynamic_enabled: bool = true
var audio_enabled: bool = false
var audio_volume: float = 0.45
var current_slot: int = 0
var active_scene_id: String = ""
var active_season_id: String = ""

var _busy_getter: Callable
var _parking: Control

# Tingyu Corridor persistent live stage
var _tingyu_host: Control
var _tingyu_viewport: Control
var _tingyu_backdrop: TextureRect
var _tingyu_weather: Node
var _tingyu_life: Node
var _season_tex_cache: Dictionary = {}

# Mountain Gate Courtyard persistent live stage
var _gate_host: Control
var _gate_world: Node2D
var _gate_env: CourtyardEnvironment
var _gate_cat: CourtyardCat

# Back Mountain subtle atmospheric grading presenter
var _mountain_presenter: EnvironmentPresenter
var _mountain_overlay: ColorRect


func setup(parent: Control, busy_getter: Callable) -> void:
	_busy_getter = busy_getter
	_parking = Control.new()
	_parking.name = "Chapter1AtmosphereParking"
	_parking.visible = false
	_parking.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(_parking)

	_build_tingyu_stage()
	_build_mountain_gate_stage()
	_build_back_mountain_presenter()


func _process(delta: float) -> void:
	var dt := minf(delta, 0.1)
	if active_scene_id == "tingyu_corridor" and _tingyu_life != null:
		_tingyu_life.call("advance", dt)
	elif active_scene_id == "mountain_gate" and _gate_env != null and _gate_cat != null:
		_gate_env.advance(dt, dynamic_enabled)
		var snap := _gate_env.snapshot()
		snap["foreground_busy"] = _is_busy()
		_gate_cat.update_presentation(snap, dynamic_enabled, dt)
	elif active_scene_id == "back_mountain" and _mountain_presenter != null:
		_mountain_presenter.advance(dt)
		_apply_back_mountain_grade()


func weather_label() -> String:
	return str(WEATHER_LABELS.get(weather_id, "多云"))


func cycle_weather() -> String:
	var idx := WEATHER_ORDER.find(weather_id)
	weather_id = WEATHER_ORDER[(idx + 1) % WEATHER_ORDER.size()]
	_sync_all_environments(true)
	return weather_id


func set_season(season_id: String) -> void:
	var norm := season_id if SEASON_TINGYU_BACKDROPS.has(season_id) else ""
	active_season_id = norm
	if not is_instance_valid(_tingyu_backdrop):
		return
	var res_path := str(SEASON_TINGYU_BACKDROPS.get(norm, TINGYU_DEFAULT_BACKDROP))
	if not _season_tex_cache.has(res_path):
		_season_tex_cache[res_path] = load(res_path) as Texture2D
	var tex := _season_tex_cache.get(res_path, null) as Texture2D
	if tex != null:
		_tingyu_backdrop.texture = tex


func toggle_audio() -> bool:
	audio_enabled = not audio_enabled
	_apply_tingyu_audio()
	return audio_enabled


func toggle_dynamic() -> bool:
	dynamic_enabled = not dynamic_enabled
	if _tingyu_weather != null:
		_tingyu_weather.call("set_dynamic", dynamic_enabled)
	return dynamic_enabled


func play_cue(kind: String) -> void:
	if audio_enabled and _tingyu_weather != null and active_scene_id == "tingyu_corridor":
		var audio: Node = _tingyu_weather.get("ambient_audio") as Node
		if audio != null:
			audio.call("play_cue", kind)


func _apply_tingyu_audio() -> void:
	if _tingyu_weather == null:
		return
	var audio: Node = _tingyu_weather.get("ambient_audio") as Node
	if audio != null:
		audio.call("set_enabled", audio_enabled)
		audio.call("set_volume", audio_volume)


func park_stages() -> void:
	active_scene_id = ""
	_mountain_overlay = null
	for host: Control in [_tingyu_host, _gate_host]:
		if is_instance_valid(host) and host.get_parent() != _parking:
			host.reparent(_parking, false)
			host.visible = false


func attach_to_surface(scene_id: String, surface: Control, slot: int) -> void:
	park_stages()
	current_slot = clampi(slot, 0, 5)
	active_scene_id = scene_id
	_sync_all_environments(false)

	if scene_id == "tingyu_corridor" and is_instance_valid(_tingyu_host):
		_tingyu_host.reparent(surface, false)
		surface.move_child(_tingyu_host, 0)
		_tingyu_host.visible = true
		_fit_tingyu_stage(surface)
		if not surface.resized.is_connected(_fit_tingyu_stage.bind(surface)):
			surface.resized.connect(_fit_tingyu_stage.bind(surface))
		# Hide the static duplicated background node so live weather/bamboo/cat take over seamlessly.
		for child: Node in surface.get_children():
			if child != _tingyu_host and child is TextureRect and child.name == "SceneBackground":
				(child as Control).visible = false
	elif scene_id == "mountain_gate" and is_instance_valid(_gate_host):
		_gate_host.reparent(surface, false)
		surface.move_child(_gate_host, 0)
		_gate_host.visible = true
		_fit_gate_stage(surface)
		if not surface.resized.is_connected(_fit_gate_stage.bind(surface)):
			surface.resized.connect(_fit_gate_stage.bind(surface))
		for child: Node in surface.get_children():
			if child != _gate_host and child is TextureRect and child.name == "SceneBackground":
				(child as Control).visible = false
	elif scene_id == "back_mountain":
		_mountain_overlay = ColorRect.new()
		_mountain_overlay.name = "BackMountainAtmosphereTint"
		_mountain_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_mountain_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_mountain_overlay.z_index = 1
		surface.add_child(_mountain_overlay)
		_apply_back_mountain_grade()


func _is_busy() -> bool:
	return _busy_getter.is_valid() and bool(_busy_getter.call())


func _sync_all_environments(smooth: bool) -> void:
	if _tingyu_weather != null:
		_tingyu_weather.call("set_time_index", current_slot, smooth)
		_tingyu_weather.call("set_weather", weather_id, smooth)
		_tingyu_weather.call("set_dynamic", dynamic_enabled)
		_apply_tingyu_audio()
	if _gate_env != null:
		_gate_env.observe(current_slot, weather_id, smooth)
	if _mountain_presenter != null:
		var profiles := EnvironmentPresenterScript.TIME_PROFILE_IDS
		_mountain_presenter.set_time_profile(profiles[clampi(current_slot, 0, profiles.size() - 1)], smooth)
		_mountain_presenter.set_weather(weather_id, smooth)


func _build_tingyu_stage() -> void:
	# Adapter Control exposing weather & foreground_attention_busy() expected by tingyu_ambient_life.gd.
	var adapter_script := GDScript.new()
	adapter_script.source_code = """extends Control
var weather: Node
var busy_cb: Callable
func foreground_attention_busy() -> bool:
\treturn busy_cb.is_valid() and bool(busy_cb.call())
func scene_life_attention_busy() -> bool:
\treturn foreground_attention_busy()
"""
	adapter_script.reload()

	_tingyu_host = Control.new()
	_tingyu_host.set_script(adapter_script)
	_tingyu_host.name = "TingyuAtmosphereStage"
	_tingyu_host.clip_contents = true
	_tingyu_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tingyu_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_parking.add_child(_tingyu_host)

	_tingyu_viewport = Control.new()
	_tingyu_viewport.name = "TingyuLogicalCanvas"
	_tingyu_viewport.size = TINGYU_SIZE
	_tingyu_viewport.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tingyu_host.add_child(_tingyu_viewport)

	var bg_root := Control.new()
	bg_root.name = "BackgroundRoot"
	bg_root.size = TINGYU_SIZE
	bg_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tingyu_viewport.add_child(bg_root)

	var backdrop := TextureRect.new()
	backdrop.name = "TingyuBackdrop"
	_tingyu_backdrop = backdrop
	backdrop.texture = load(TINGYU_DEFAULT_BACKDROP) as Texture2D
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.size = TINGYU_SIZE
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_root.add_child(backdrop)

	var fg_root := Control.new()
	fg_root.name = "ForegroundRoot"
	fg_root.size = TINGYU_SIZE
	fg_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fg_root.z_index = 4
	_tingyu_viewport.add_child(fg_root)

	# Build AmbientCapabilities markers matching scenes/main.tscn
	var caps := Node2D.new()
	caps.name = "AmbientCapabilities"
	_tingyu_host.add_child(caps)

	var bird_lane := Path2D.new()
	bird_lane.name = "BirdLane"
	var bird_curve := Curve2D.new()
	bird_curve.add_point(Vector2(560, 85), Vector2.ZERO, Vector2(80, -10))
	bird_curve.add_point(Vector2(705, 72), Vector2(-80, 10), Vector2(80, 10))
	bird_curve.add_point(Vector2(850, 88), Vector2(-80, -10), Vector2.ZERO)
	bird_lane.curve = bird_curve
	caps.add_child(bird_lane)

	var cat_walk := Path2D.new()
	cat_walk.name = "CatWalk_Desk"
	var cat_curve := Curve2D.new()
	cat_curve.add_point(Vector2(1228, 472))
	cat_curve.add_point(Vector2(1259, 472))
	cat_curve.add_point(Vector2(1290, 472))
	cat_walk.curve = cat_curve
	cat_walk.set_meta("sheltered", true)
	caps.add_child(cat_walk)

	var spot_sun := Marker2D.new()
	spot_sun.name = "CatSpot_SunnyThreshold"
	spot_sun.position = Vector2(1290, 472)
	spot_sun.set_meta("spot_type", "desk_sunny_edge")
	spot_sun.set_meta("sheltered", true)
	spot_sun.set_meta("sunny", true)
	caps.add_child(spot_sun)

	var spot_eave := Marker2D.new()
	spot_eave.name = "CatSpot_Eave"
	spot_eave.position = Vector2(1228, 472)
	spot_eave.set_meta("spot_type", "desk_sheltered_edge")
	spot_eave.set_meta("sheltered", true)
	spot_eave.set_meta("sunny", false)
	caps.add_child(spot_eave)

	_tingyu_weather = WeatherScript.new()
	_tingyu_weather.name = "TingyuWeather"
	_tingyu_viewport.add_child(_tingyu_weather)
	_tingyu_weather.call("setup", _tingyu_viewport, backdrop, Callable(self, "_is_busy"))
	_apply_tingyu_audio()

	_tingyu_host.set("weather", _tingyu_weather)
	_tingyu_host.set("busy_cb", Callable(self, "_is_busy"))

	_tingyu_life = TingyuAmbientLifeScript.new()
	_tingyu_life.name = "TingyuAmbientLife"
	_tingyu_host.add_child(_tingyu_life)
	_tingyu_life.call("setup", _tingyu_host, _tingyu_viewport, bg_root, fg_root)
	if _tingyu_life.has_signal("cat_petted"):
		_tingyu_life.connect("cat_petted", func() -> void:
			play_cue("pet")
			status_hint.emit("橘猫眯起眼，轻轻蹭了蹭江砚秋的手背。"))
	if _tingyu_life.has_signal("bird_started"):
		_tingyu_life.connect("bird_started", func() -> void:
			play_cue("bird"))


func _fit_tingyu_stage(surface: Control) -> void:
	if not is_instance_valid(_tingyu_viewport) or not is_instance_valid(surface):
		return
	var target := surface.size
	if target.x <= 1.0 or target.y <= 1.0:
		return
	var sx := target.x / TINGYU_SIZE.x
	var sy := target.y / TINGYU_SIZE.y
	var s := maxf(sx, sy)
	_tingyu_viewport.scale = Vector2(s, s)
	_tingyu_viewport.position = (target - TINGYU_SIZE * s) * 0.5


func _build_mountain_gate_stage() -> void:
	_gate_host = Control.new()
	_gate_host.name = "MountainGateAtmosphereStage"
	_gate_host.clip_contents = true
	_gate_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gate_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_parking.add_child(_gate_host)

	_gate_world = Node2D.new()
	_gate_world.name = "PaintedCourtyardWorld"
	_gate_host.add_child(_gate_world)

	var art := TextureRect.new()
	art.name = "CourtyardBackdrop"
	art.texture = load("res://assets/art/courtyard/mountain-gate-v1.png") as Texture2D
	art.size = COURTYARD_SIZE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gate_world.add_child(art)

	_gate_env = CourtyardEnvScript.new()
	_gate_env.name = "CourtyardEnvironment"
	_gate_host.add_child(_gate_env)
	_gate_env.configure(art, _gate_world)

	var layout_raw := FileAccess.get_file_as_string("res://assets/data/courtyard_layout.json")
	var layout_val: Variant = JSON.parse_string(layout_raw)
	var layout_dict: Dictionary = layout_val if layout_val is Dictionary else {}
	_gate_cat = CourtyardCatScript.new()
	_gate_cat.name = "CourtyardCat"
	_gate_world.add_child(_gate_cat)
	_gate_cat.configure(layout_dict)
	_gate_cat.petted.connect(func() -> void:
		status_hint.emit("山门檐下的橘猫伸了个懒腰，发出轻轻的呼噜声。"))


func _fit_gate_stage(surface: Control) -> void:
	if not is_instance_valid(_gate_world) or not is_instance_valid(surface):
		return
	var target := surface.size
	if target.x <= 1.0 or target.y <= 1.0:
		return
	var s := maxf(target.x / COURTYARD_SIZE.x, target.y / COURTYARD_SIZE.y)
	_gate_world.scale = Vector2(s, s)
	_gate_world.position = (target - COURTYARD_SIZE * s) * 0.5


func _build_back_mountain_presenter() -> void:
	var raw := FileAccess.get_file_as_string("res://assets/data/back_mountain_environment.json")
	var cfg: Variant = JSON.parse_string(raw)
	if cfg is Dictionary:
		_mountain_presenter = EnvironmentPresenterScript.new()
		_mountain_presenter.configure(cfg)


func _apply_back_mountain_grade() -> void:
	if not is_instance_valid(_mountain_overlay) or _mountain_presenter == null:
		return
	var env := _mountain_presenter.get_current_environment()
	var tint: Color = env.get("world_tint", Color.WHITE)
	var brightness := float(env.get("brightness", 1.0))
	var rain := float(env.get("rain_amount", 0.0))
	# Subtle translucent color wash so the 3-layer parallax & sword atlas stay crisp.
	var alpha := clampf((1.0 - brightness) * 0.42 + rain * 0.14, 0.0, 0.32)
	_mountain_overlay.color = Color(tint.r * 0.65, tint.g * 0.68, tint.b * 0.74, alpha)
