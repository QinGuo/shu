extends Control

## 2D 名城暗匣图层（致敬《武林群侠传》翻箱倒柜）+ 申/酉时暖灯夜色。
## 挂在城市 TownWalker 之下：只在主角走近（≤180）时浮现金色暗匣，
## 靠近（≤90）点击即领取钱文/心情；远处点击则沿可行走路线走过去。

const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const TREASURES_PATH := "res://games/shu_chapter1/city_treasures.json"
const SHOW_RADIUS := 180.0
const CLAIM_RADIUS := 90.0

var walker: Control
var city_id := "chengdu"
var session_ref: RefCounted
var free_practice := true
var _entries: Array[Dictionary] = []
var _buttons: Dictionary = {}
var _points: Dictionary = {}
var _toast: Label
var _toast_left := 0.0
var _dusk_mul: ColorRect
var _dusk_glow: ColorRect


static func all_entries(p_city: String) -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(TREASURES_PATH))
	if not (parsed is Dictionary):
		return []
	return (parsed as Dictionary).get(p_city, []) as Array


static func find_entry(entry_id: String) -> Dictionary:
	for c: String in ["chengdu", "hangzhou"]:
		for e: Variant in all_entries(c):
			if str((e as Dictionary).get("id", "")) == entry_id:
				return e as Dictionary
	return {}


static func _flags(p_session: RefCounted, p_free: bool) -> Dictionary:
	if p_free or p_session == null:
		return BuildSystem.get_sandbox_flags()
	var st: Variant = p_session.get("state")
	return (st as Dictionary).get("flags", {}) if st is Dictionary else BuildSystem.get_sandbox_flags()


static func is_claimed(entry: Dictionary, p_session: RefCounted, p_free: bool) -> bool:
	return bool(_flags(p_session, p_free).get(str(entry.get("flag", "")), false))


static func claim(entry: Dictionary, p_session: RefCounted, p_free: bool) -> Dictionary:
	if entry.is_empty():
		return {"ok": false, "message": "这里什么也没有。"}
	if is_claimed(entry, p_session, p_free):
		return {"ok": false, "message": "暗匣已经空了。"}
	var flags := _flags(p_session, p_free)
	flags[str(entry["flag"])] = true
	var state: Dictionary = {}
	if not p_free and p_session != null and p_session.get("state") is Dictionary:
		state = p_session.get("state")
	var rw: Dictionary = entry.get("reward", {})
	var parts: Array[String] = []
	if int(rw.get("silver", 0)) != 0:
		BuildSystem.add_stat(state, "silver", int(rw["silver"]), p_free)
		parts.append("钱文 +%d" % int(rw["silver"]))
	if int(rw.get("mood", 0)) != 0:
		BuildSystem.add_stat(state, "mood", int(rw["mood"]), p_free)
		parts.append("心情 +%d" % int(rw["mood"]))
	return {"ok": true, "message": "寻得「%s」！%s" % [str(entry.get("label", "暗匣")), "、".join(parts)]}


func setup(p_walker: Control, p_city: String, p_session: RefCounted, p_free: bool) -> void:
	walker = p_walker
	city_id = p_city
	session_ref = p_session
	free_practice = p_free
	name = "CityTreasureLayer"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_dusk()
	var scene_id := str(walker.get("scene_id"))
	var defn: Dictionary = walker.get("definition") if walker.get("definition") is Dictionary else {}
	var ints: Dictionary = defn.get("interactions", {})
	for e_v: Variant in all_entries(city_id):
		var e: Dictionary = e_v
		if str(e.get("scene", "")) != scene_id or is_claimed(e, session_ref, free_practice):
			continue
		var anchor: Dictionary = ints.get(str(e.get("anchor", "")), {})
		if anchor.is_empty():
			continue
		var ap := Vector2(float(anchor.position[0]), float(anchor.position[1]))
		var off: Array = e.get("offset", [0, 0])
		var cand := ap + Vector2(float(off[0]), float(off[1]))
		var nav: Variant = walker.get("navigation")
		if nav != null and (nav as Object).has_method("route"):
			var r: Array = (nav as Object).call("route", ap, cand, 0.0)
			if r.is_empty():
				cand = ap
		_points[str(e["id"])] = cand
		_entries.append(e)
		var b := Button.new()
		b.name = "Treasure_" + str(e["id"])
		b.text = "◆ 暗匣"
		b.tooltip_text = str(e.get("label", ""))
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 14)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.36, 0.25, 0.08, 0.88)
		sb.border_color = Color("#ffd978")
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(10)
		sb.set_content_margin_all(5)
		b.add_theme_stylebox_override("normal", sb)
		var sh := sb.duplicate() as StyleBoxFlat
		sh.bg_color = Color(0.5, 0.36, 0.12, 0.95)
		b.add_theme_stylebox_override("hover", sh)
		b.add_theme_color_override("font_color", Color("#fff3c4"))
		b.visible = false
		b.pressed.connect(_on_pressed.bind(str(e["id"])))
		add_child(b)
		_buttons[str(e["id"])] = b
	_toast = Label.new()
	_toast.name = "TreasureToast"
	_toast.add_theme_font_size_override("font_size", 18)
	_toast.add_theme_color_override("font_color", Color("#fff3c4"))
	_toast.add_theme_color_override("font_outline_color", Color("#3a2a10"))
	_toast.add_theme_constant_override("outline_size", 6)
	_toast.visible = false
	_toast.anchor_left = 0.5
	_toast.anchor_right = 0.5
	_toast.offset_left = -260
	_toast.offset_right = 260
	_toast.offset_top = 90
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_toast)


func _build_dusk() -> void:
	_dusk_mul = ColorRect.new()
	_dusk_mul.name = "DuskTintMultiply"
	_dusk_mul.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dusk_mul.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mm := CanvasItemMaterial.new()
	mm.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	_dusk_mul.material = mm
	_dusk_mul.color = Color(0.80, 0.66, 0.54, 1.0)
	add_child(_dusk_mul)
	_dusk_glow = ColorRect.new()
	_dusk_glow.name = "DuskLanternGlow"
	_dusk_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dusk_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
render_mode blend_add;
uniform float t = 0.0;
float spot(vec2 uv, vec2 c, float r) { return smoothstep(r, 0.0, distance(uv, c)); }
void fragment() {
	vec2 uv = UV;
	float f = 0.0;
	f += spot(uv, vec2(0.18, 0.34), 0.20);
	f += spot(uv, vec2(0.52, 0.28), 0.16);
	f += spot(uv, vec2(0.84, 0.40), 0.22);
	f += spot(uv, vec2(0.34, 0.72), 0.18);
	f += spot(uv, vec2(0.72, 0.78), 0.20);
	float flick = 0.88 + 0.12 * sin(t * 3.1 + uv.x * 9.0);
	COLOR = vec4(vec3(1.0, 0.55, 0.22) * f * 0.22 * flick, 1.0);
}
"""
	sm.shader = sh
	_dusk_glow.material = sm
	add_child(_dusk_glow)
	_dusk_mul.visible = false
	_dusk_glow.visible = false


func is_dusk() -> bool:
	if walker == null or not is_instance_valid(walker):
		return false
	var s: Variant = walker.get("session")
	if s == null:
		return false
	var snap: Dictionary = (s as Object).call("snapshot")
	return int(snap.get("slot", 0)) >= 4


func _process(delta: float) -> void:
	if walker == null or not is_instance_valid(walker):
		return
	var dusk := is_dusk()
	_dusk_mul.visible = dusk
	_dusk_glow.visible = dusk
	if dusk:
		(_dusk_glow.material as ShaderMaterial).set_shader_parameter("t", Time.get_ticks_msec() / 1000.0)
	var pp: Vector2 = walker.get("player_position")
	for id: String in _buttons:
		var b: Button = _buttons[id]
		var p: Vector2 = _points[id]
		var near := pp.distance_to(p) <= SHOW_RADIUS
		b.visible = near
		if near:
			b.size = b.get_combined_minimum_size()
			b.position = (walker.call("logical_to_local", p) as Vector2) - Vector2(b.size.x * 0.5, b.size.y + 6.0)
	if _toast_left > 0.0:
		_toast_left -= delta
		_toast.visible = _toast_left > 0.0


func _on_pressed(id: String) -> void:
	var p: Vector2 = _points.get(id, Vector2.ZERO)
	var pp: Vector2 = walker.get("player_position")
	if pp.distance_to(p) > CLAIM_RADIUS:
		if walker.has_method("walk_only"):
			walker.call("walk_only", p)
		show_toast("走近些再打开暗匣。")
		return
	claim_by_id(id)


func claim_by_id(id: String) -> Dictionary:
	var entry: Dictionary = {}
	for e: Dictionary in _entries:
		if str(e["id"]) == id:
			entry = e
	var res := claim(entry, session_ref, free_practice)
	show_toast(str(res.get("message", "")))
	if bool(res.get("ok", false)) and _buttons.has(id):
		(_buttons[id] as Button).queue_free()
		_buttons.erase(id)
	return res


func show_toast(msg: String) -> void:
	if _toast == null:
		return
	_toast.text = msg
	_toast.visible = true
	_toast_left = 2.6
