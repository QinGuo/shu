class_name XiakeScenicWalkerLayer
extends Control

const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const ActorUtils := preload("res://scripts/chapter1/xiake_character_actor.gd")

signal walk_pos_changed(scene_id: String, norm_pos: Vector2)
signal npc_interact_requested(comp_id: String)
signal walk_started()

const SCENE_WALK_BOUNDS := {
	"tingyu_corridor": Rect2(0.14, 0.88, 0.72, 0.10),
	"mountain_gate": Rect2(0.14, 0.74, 0.72, 0.22),
	"back_mountain": Rect2(0.14, 0.74, 0.72, 0.22),
}

const NPC_NAMES := {
	"tinglan": "沈听岚",
	"xiaotang": "唐小棠",
	"yunzhou": "顾云舟",
	"mentor": "师父叶知闲",
	"guantao": "余观涛",
}

const PAPER_PILL := Color(0.969, 0.941, 0.878, 0.94)
const BORDER_GOLD := Color("#c8933d")
const ACCENT_CRIMSON := Color("#8a3529")
const INK_DARK := Color("#231c16")

var _scene_id: String = "tingyu_corridor"
var _scene_surface: Control
var _backdrop_host: Control
var _floor_catcher: Control
var _locked: bool = false
var _popover_open: bool = false

var _hero_rect: TextureRect
var _hero_btn: Control
var _poke_btn: Control
var _shadow_ctrl: Control
var _hero_anim: Node
var _base_facing_left: bool = true

var _norm_pos: Vector2 = Vector2(0.42, 0.83)
var _target_norm: Vector2 = Vector2(0.42, 0.83)
var _has_init_pos: bool = false
var _pos_synced: bool = false
var _moving: bool = false
var _facing_x: float = 1.0
var _walk_phase: float = 0.0
var _last_step_half: int = 0

var _npc_entries: Array[Dictionary] = []
var _nearest_npc: Dictionary = {}
var _prompt_pill: Button


func _init() -> void:
	name = "XiakeScenicWalkerLayer"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 26


func configure(
	scene_id: String,
	scene_surface: Control,
	backdrop_host: Control,
	saved_pos: Variant,
	locked: bool,
	popover_open: bool
) -> void:
	_scene_id = scene_id
	_scene_surface = scene_surface
	_backdrop_host = backdrop_host
	_locked = locked
	_popover_open = popover_open

	if saved_pos is Vector2:
		_norm_pos = _clamp_norm(saved_pos as Vector2)
		_target_norm = _norm_pos
		_has_init_pos = true

	if is_instance_valid(_backdrop_host) and is_instance_valid(_scene_surface):
		_floor_catcher = Control.new()
		_floor_catcher.name = "XiakeFloorWalkCatcher"
		_floor_catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_floor_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
		_backdrop_host.add_child(_floor_catcher)
		_backdrop_host.move_child(_floor_catcher, 0)
		_floor_catcher.gui_input.connect(_on_floor_gui_input)

		for ch: Node in _scene_surface.get_children():
			if not (ch is TextureRect):
				continue
			var sn := str(ch.name)
			if not sn.begins_with("ActorPortrait_"):
				continue
			var raw_id := sn.trim_prefix("ActorPortrait_")
			if ActorUtils.normalize_char_id(raw_id) == "jiang":
				_hero_rect = ch as TextureRect
				_hero_btn = _scene_surface.get_node_or_null("ActorButton_" + raw_id) as Control
				break
		_poke_btn = _scene_surface.get_node_or_null("StageHeroPokeButton") as Control
		_shadow_ctrl = _scene_surface.get_node_or_null("StageGroundShadow_jiang") as Control
		_hero_anim = _hero_rect.get_node_or_null("XiakeStageActorAnim_jiang") if _hero_rect != null else null
		if _hero_rect != null:
			_base_facing_left = not _hero_rect.flip_h
		if not _scene_surface.resized.is_connected(_sync_initial_layout):
			_scene_surface.resized.connect(_sync_initial_layout)
		_collect_npcs()

	_build_prompt_pill()
	call_deferred("_sync_initial_layout")


func _collect_npcs() -> void:
	_npc_entries.clear()
	if not is_instance_valid(_scene_surface):
		return
	for ch: Node in _scene_surface.get_children():
		if not (ch is TextureRect):
			continue
		var sn := str(ch.name)
		if not sn.begins_with("ActorPortrait_"):
			continue
		var raw_id := sn.trim_prefix("ActorPortrait_")
		var norm_id := ActorUtils.normalize_char_id(raw_id)
		if norm_id == "jiang":
			continue
		var rect := ch as TextureRect
		if not rect.visible:
			continue
		var cid := norm_id
		var disp := str(NPC_NAMES.get(cid, cid))
		var btn := _scene_surface.get_node_or_null("ActorButton_" + raw_id) as Control
		_npc_entries.append({"id": cid, "raw": raw_id, "name": disp, "rect": rect, "btn": btn})


func _build_prompt_pill() -> void:
	_prompt_pill = Button.new()
	_prompt_pill.name = "XiakeNearbyNpcPrompt"
	_prompt_pill.visible = false
	_prompt_pill.focus_mode = Control.FOCUS_NONE
	_prompt_pill.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_prompt_pill.add_theme_font_size_override("font_size", 15)
	_prompt_pill.add_theme_color_override("font_color", INK_DARK)
	_prompt_pill.add_theme_color_override("font_hover_color", ACCENT_CRIMSON)
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER_PILL
	sb.border_color = BORDER_GOLD
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	_prompt_pill.add_theme_stylebox_override("normal", sb)
	var sb_h := sb.duplicate() as StyleBoxFlat
	sb_h.border_color = ACCENT_CRIMSON
	_prompt_pill.add_theme_stylebox_override("hover", sb_h)
	_prompt_pill.pressed.connect(_interact_with_nearest)
	add_child(_prompt_pill)


func _interact_with_nearest() -> void:
	if _locked or _popover_open or _nearest_npc.is_empty():
		return
	var cid := str(_nearest_npc.get("id", ""))
	if cid == "mentor":
		# Use the scene's availability and action binding, including later mentor lessons.
		var button := _nearest_npc.get("btn") as Button
		if is_instance_valid(button) and button.is_visible_in_tree() and not button.disabled:
			button.pressed.emit()
		return
	npc_interact_requested.emit(cid)


func _sync_initial_layout() -> void:
	if not is_instance_valid(_hero_rect) or not is_instance_valid(_scene_surface):
		return
	var s := _scene_surface.size
	if s.x <= 1.0 or s.y <= 1.0 or _hero_rect.size.y <= 4.0:
		return
	if not _has_init_pos:
		var cx := (_hero_rect.position.x + _hero_rect.size.x * 0.5) / s.x
		var by := (_hero_rect.position.y + _hero_rect.size.y) / s.y
		_norm_pos = _clamp_norm(Vector2(cx, by))
		_target_norm = _norm_pos
		_has_init_pos = true
	_pos_synced = true
	_apply_hero_transform(0.0)


func _start_walk_to_screen(pt: Vector2) -> void:
	var s := _scene_surface.size if is_instance_valid(_scene_surface) else size
	if s.x <= 1.0 or s.y <= 1.0:
		return
	var clicked_norm := Vector2(pt.x / s.x, pt.y / s.y)
	_target_norm = _clamp_norm(clicked_norm)
	if _norm_pos.distance_to(_target_norm) > 0.012:
		_moving = true
		walk_started.emit()
		if absf(_target_norm.x - _norm_pos.x) > 0.005:
			_facing_x = signf(_target_norm.x - _norm_pos.x)


func _on_floor_gui_input(event: InputEvent) -> void:
	if _locked or _popover_open or not is_visible_in_tree():
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_start_walk_to_screen(mb.position)
			accept_event()


func _input(event: InputEvent) -> void:
	if _locked or _popover_open or not is_visible_in_tree():
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var hov := get_viewport().gui_get_hovered_control()
			if hov != null and (hov is BaseButton or hov == _prompt_pill):
				return
			var local_pt := mb.position - global_position
			if local_pt.y >= 64.0 and local_pt.y <= size.y - 126.0:
				var allowed := hov == null or hov == _floor_catcher or hov == _scene_surface or hov == _backdrop_host or hov == self or str(hov.name).begins_with("Xiake")
				if allowed:
					_start_walk_to_screen(local_pt)


func _unhandled_input(event: InputEvent) -> void:
	if _locked or _popover_open or not is_visible_in_tree():
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode in [KEY_E, KEY_ENTER]:
			if not _nearest_npc.is_empty():
				_interact_with_nearest()
				get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_hero_rect):
		return
	if not _pos_synced:
		_sync_initial_layout()
		if not _pos_synced:
			return

	var wasd := Vector2.ZERO
	if not _locked and not _popover_open:
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			wasd.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			wasd.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			wasd.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			wasd.y += 1.0

	var bounds := _walk_bounds()
	if wasd.length_squared() > 0.0:
		var spd := Vector2(0.24, 0.16)
		var next_norm := _clamp_norm(_norm_pos + wasd.normalized() * spd * delta)
		if absf(wasd.x) > 0.05:
			_facing_x = signf(wasd.x)
		_moving = next_norm.distance_to(_norm_pos) > 0.0005
		if _moving:
			walk_started.emit()
			_norm_pos = next_norm
			_target_norm = next_norm
			_walk_phase += delta * 10.0
			walk_pos_changed.emit(_scene_id, _norm_pos)
	elif _moving:
		var diff := _target_norm - _norm_pos
		var d := diff.length()
		if d <= 0.008:
			_norm_pos = _target_norm
			_moving = false
			walk_pos_changed.emit(_scene_id, _norm_pos)
		else:
			var step := minf(d, 0.25 * delta)
			var next_norm := _clamp_norm(_norm_pos + (diff / d) * step)
			if absf(diff.x) > 0.004:
				_facing_x = signf(diff.x)
			_norm_pos = next_norm
			_walk_phase += delta * 10.0
			walk_pos_changed.emit(_scene_id, _norm_pos)
	else:
		_walk_phase = lerpf(_walk_phase, 0.0, minf(1.0, delta * 9.0))

	if _moving:
		var half := int(floor(_walk_phase / PI))
		if half != _last_step_half:
			_last_step_half = half
			WuxiaUiSfx.play(self, "stone_step", -14.0, 0.14)

	var depth_norm := clampf((_norm_pos.y - bounds.position.y) / maxf(bounds.size.y, 0.01), 0.0, 1.0)
	_apply_hero_transform(depth_norm)
	_update_nearest_npc()


func _apply_hero_transform(depth_t: float) -> void:
	if not is_instance_valid(_hero_rect) or not is_instance_valid(_scene_surface):
		return
	var s := _scene_surface.size
	if s.x <= 1.0 or s.y <= 1.0:
		return
	var w := _hero_rect.size.x
	var h := _hero_rect.size.y
	var bob := -absf(sin(_walk_phase)) * 4.5 if _moving else 0.0
	var cx := _norm_pos.x * s.x
	var by := _norm_pos.y * s.y + bob
	var scale_d := lerpf(0.94, 1.03, depth_t)
	_hero_rect.position = Vector2(cx - w * 0.5, by - h)
	_hero_rect.pivot_offset = Vector2(w * 0.5, h)
	_hero_rect.scale = Vector2(scale_d, scale_d)
	_hero_rect.rotation = sin(_walk_phase) * 0.022 if _moving else 0.0
	if _base_facing_left:
		_hero_rect.flip_h = _facing_x > 0.0
	else:
		_hero_rect.flip_h = _facing_x < 0.0
	if _hero_rect.material is ShaderMaterial:
		(_hero_rect.material as ShaderMaterial).set_shader_parameter("flip_sign", -1.0 if _hero_rect.flip_h else 1.0)
	if is_instance_valid(_hero_btn):
		_hero_btn.position = _hero_rect.position
	if is_instance_valid(_poke_btn):
		_poke_btn.position = _hero_rect.position
	if is_instance_valid(_shadow_ctrl):
		_shadow_ctrl.position = Vector2(cx - _shadow_ctrl.size.x * 0.5, by - _shadow_ctrl.size.y * 0.55)
		_shadow_ctrl.scale = Vector2(scale_d, scale_d)
		_shadow_ctrl.modulate.a = lerpf(0.78, 0.96, depth_t)
	_sync_actor_y_sort(by)
	if is_instance_valid(_hero_anim):
		_hero_anim.set("_base_center_x", cx)
		_hero_anim.set("_base_bottom_y", by)


func _sync_actor_y_sort(hero_foot_y: float) -> void:
	if not is_instance_valid(_hero_rect):
		return
	var hero_z := clampi(20 + int(round(hero_foot_y * 0.04)), 10, 48)
	_hero_rect.z_index = hero_z
	if is_instance_valid(_shadow_ctrl):
		_shadow_ctrl.z_index = hero_z - 1
	for entry: Dictionary in _npc_entries:
		var nr: TextureRect = entry.get("rect") as TextureRect
		if not is_instance_valid(nr):
			continue
		var n_foot_y := nr.position.y + nr.size.y
		var nz := clampi(20 + int(round(n_foot_y * 0.04)), 10, 48)
		nr.z_index = nz - 1 if absf(hero_foot_y - n_foot_y) < 1.5 and hero_foot_y >= n_foot_y else nz


func _update_nearest_npc() -> void:
	_nearest_npc = {}
	if not is_instance_valid(_hero_rect) or not is_instance_valid(_scene_surface):
		_prompt_pill.visible = false
		return
	var hero_cx := _hero_rect.position.x + _hero_rect.size.x * 0.5
	var best_dx := 165.0
	for entry: Dictionary in _npc_entries:
		var rect: TextureRect = entry.get("rect") as TextureRect
		if not is_instance_valid(rect) or not rect.visible:
			continue
		if entry.id == "mentor":
			var button := entry.get("btn") as Button
			if not is_instance_valid(button) or not button.is_visible_in_tree() or button.disabled:
				continue
		var n_cx := rect.position.x + rect.size.x * 0.5
		var dx := absf(hero_cx - n_cx)
		if dx < best_dx:
			best_dx = dx
			_nearest_npc = entry
	if _nearest_npc.is_empty() or _popover_open:
		_prompt_pill.visible = false
		return
	var target_rect: TextureRect = _nearest_npc["rect"] as TextureRect
	_prompt_pill.text = "◆ 按 E 与 %s 交谈" % str(_nearest_npc.get("name", "同门"))
	var psz := _prompt_pill.get_combined_minimum_size()
	_prompt_pill.size = psz
	var tx := clampf(target_rect.position.x + target_rect.size.x * 0.5 - psz.x * 0.5, 16.0, maxf(16.0, size.x - psz.x - 16.0))
	var ty := clampf(target_rect.position.y - psz.y - 6.0, 68.0, maxf(68.0, size.y - psz.y - 12.0))
	_prompt_pill.position = Vector2(tx, ty)
	_prompt_pill.visible = true


func _walk_bounds() -> Rect2:
	return SCENE_WALK_BOUNDS.get(_scene_id, Rect2(0.14, 0.74, 0.72, 0.15)) as Rect2


func _clamp_norm(pt: Vector2) -> Vector2:
	var r := _walk_bounds()
	return Vector2(clampf(pt.x, r.position.x, r.end.x), clampf(pt.y, r.position.y, r.end.y))
