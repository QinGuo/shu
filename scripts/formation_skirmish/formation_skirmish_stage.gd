extends Control

signal tile_pressed(cell: Vector2i)
signal deployment_dropped(index: int, cell: Vector2i)
signal deployment_picked(index: int)
signal deployment_start_requested
signal battle_entrance_finished
signal impact_visible
signal exchange_cue(events: Array[Dictionary], landed: bool)
signal beat_finished
signal review_attack_finished

const Rules := preload("res://scripts/formation_skirmish/formation_skirmish.gd")
const FormationAudio := preload("res://scripts/formation_skirmish/formation_audio.gd")
const ContactEffects := preload("res://scripts/formation_skirmish/formation_contact_effects.gd")
const FormationReview := preload("res://scripts/formation_skirmish/formation_review.gd")
const JiangMotion := preload("res://scripts/formation_skirmish/jiang_combat_motion.gd")
const BladeTrail := preload("res://scripts/formation_skirmish/jiang_blade_trail.gd")
const WuxiaSettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const VALLEY := preload("res://assets/art/back_mountain_training/far.png")
const VALLEY_MID := preload("res://assets/art/back_mountain_training/mid.png")
const STONE_SHADER := preload("res://scripts/formation_skirmish/courtyard_stone.gdshader")
const HEX_RADIUS := 0.70
const HEX_WIDTH := HEX_RADIUS * 1.7320508
const ALLY := Color("#79b7a0")
const ENEMY := Color("#d88960")
const SHORT_NAMES := ["砚秋", "护阵", "冲阵", "截路"]
const STRIKE_TIME := 0.61
const EXCHANGE_WINDUP := 0.14
const PUSH_CONTACT := 0.16
const PUSH_TRAVEL := 0.26
const PUSH_STOP_PAUSE := 0.16
const PUSH_LANDING_INK := Color("#b9f1db")
const LIGHT_IMPACT_HOLD := 0.045
const STRONG_IMPACT_HOLD := 0.075
const FORM_LIGHT := Color("#aee7d7")
const BLOCK_LIGHT := Color("#edbf79")
const STEP_INK := Color("#f3d18c")
const HIT_INK := Color("#f3aa88")
const THREAT_INK := Color("#d8c8aa")
const STOP_INK := Color("#c7dfc4")
const THRUST_INK := Color("#bfeafa")
const SWEEP_INK := Color("#ead5fa")
const GUARD_INK := Color("#a8e0b4")
const CONTACT_LOG_LIMIT := 3
const NO_CELL := Vector2i(-1, -1)
const DRAG_THRESHOLD := 9.0
const TOUCH_DRAG_THRESHOLD := 17.0
const REVIEW_RATE := 0.65
const BATTLE_ENTRANCE_SECONDS := 0.38
const ENTRANCE_MAX_FRAME_SECONDS := 1.0 / 30.0

var jiang_battle_model: PackedScene

var _viewport: SubViewport
var _world: Node3D
var _camera: Camera3D
var _wide_camera_transform: Transform3D
var _live_battle := false
var _entrance_camera_from: Dictionary
var _entrance_camera_to: Dictionary
var _entrance_camera_progress := 0.0
var _entrance_waiting_for_draw := false
var _grid: MeshInstance3D
var _ground_action: ImmediateMesh
var _ground_action_ink: StandardMaterial3D
var _contact_effects: ContactEffects
var _actors: Array[Node3D] = []
var _figures: Array[Node3D] = []
var _tags: Array[Label] = []
var _health_bars: Array[ProgressBar] = []
var _motions: Array[Tween] = []
var _jiang_action: AnimationPlayer
var _jiang_motion: JiangMotion
var _blade_trail: BladeTrail
var _battle: Rules
var _selected := -1
var _deploying := true
var _strike_marks: Array[Dictionary] = []
var _support_cue: Dictionary
var _mark_time := 0.0
var _opening: Dictionary
var _review_frame: Dictionary
var _review_close_up := false
var _review_contact_pose := false
var _review_replay_return: Dictionary
var _review_replay_poses: Dictionary[Node3D, Transform3D] = {}
var _strike_layer: Control
var readable_grid := false
var subtle_ground_grid := false
var live_stone_grid := false
var grounded_steps := false
var show_ground_actions := false
var show_push_landings := false
var push_landing_pause := PUSH_STOP_PAUSE
var paved_courtyard := false
var show_contact_effects := false
var impact_feedback := false
var clarify_staged_exchanges := false
var focus_exchange_nameplates := false
var _cargo_nameplate_index := -1
var animate_companion_guard := false
var allow_deployment_drag := false
var drag_visible_fighter_first := false
var native_deployment_touch := false
var keyboard_deployment := false
var staged_exchanges := false
var use_jiang_motion := false
var show_blade_trails := false
var use_battle_audio := false
var show_contact_log := false
var live_attack_captions := true
var live_edge_hud := false
var live_camera_pullback := 1.0
var battle_audio_enabled := true
var _battle_audio: FormationAudio
var _visible_health := PackedInt32Array()
var _attack_landed := false
var _anticipating_strike := false
var _playback_rate := 0.5
var _playback_paused := false
var _presentation_tweens: Array[Tween] = []
var _paused_motion_tweens: Array[Tween] = []
var _beat_sequence: Tween
var _holding_impact := false
var _contact_log: Array[Dictionary] = []
var _pending_push_log: Dictionary
var _push_settled := false
var _pressed_cell := NO_CELL
var _pressed_index := -1
var _frame_caption_keys: Array[String] = []
var _pointer_origin := Vector2.ZERO
var _pointer_position := Vector2.ZERO
var _drag_index := -1
var _drag_origin := NO_CELL
var _drag_target := NO_CELL
var _deployment_touch_index := -1
var _keyboard_cell := NO_CELL
var _web_touch_canvas: JavaScriptObject
var _web_touch_cancel: JavaScriptObject


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	if use_battle_audio:
		_battle_audio = _make_battle_audio()
		_battle_audio.name = "FormationAudio"
		add_child(_battle_audio)
		_battle_audio.set_enabled(battle_audio_enabled)
	for texture: Texture2D in _backdrops():
		var painting := TextureRect.new()
		painting.texture = texture
		painting.modulate = _backdrop_tint()
		painting.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		painting.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		painting.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		painting.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(painting)
		_configure_backdrop(painting)

	var frame := TextureRect.new()
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(frame)
	_viewport = SubViewport.new()
	_viewport.transparent_bg = true
	_viewport.own_world_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_viewport.msaa_3d = Viewport.MSAA_2X
	add_child(_viewport)
	frame.texture = _viewport.get_texture()
	_world = Node3D.new()
	_viewport.add_child(_world)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_world.add_child(_camera)
	_aim_camera()
	_wide_camera_transform = _camera.transform
	_camera.current = true
	var sun := DirectionalLight3D.new()
	var light := WorldEnvironment.new()
	var site_light := Environment.new()
	_configure_lighting(sun, site_light)
	_world.add_child(sun)
	light.environment = site_light
	_world.add_child(light)

	_build_courtyard()
	_grid = MeshInstance3D.new()
	_grid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(_grid)
	if keyboard_deployment:
		accessibility_name = "布阵棋盘"
		focus_entered.connect(_focus_deployment_cursor)
		focus_exited.connect(_clear_deployment_cursor)
		_grid.visibility_changed.connect(_sync_deployment_focus)
	if show_ground_actions:
		_ground_action = ImmediateMesh.new()
		_ground_action_ink = _grid_material()
		_ground_action_ink.render_priority = 1
		var markers := MeshInstance3D.new()
		markers.name = "GroundAction"
		markers.mesh = _ground_action
		markers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(markers)
	if show_contact_effects:
		_contact_effects = ContactEffects.new()
		_contact_effects.name = "ContactEffects"
		var material := _grid_material()
		material.render_priority = 2
		_contact_effects.setup(_camera, material)
		_world.add_child(_contact_effects)
	for index in _battle.units.size():
		_add_fighter(index)
	if show_blade_trails and _jiang_motion != null:
		_blade_trail = BladeTrail.new()
		_blade_trail.name = "JiangBladeTrail"
		_world.add_child(_blade_trail)
	var ink := Control.new()
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ink.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ink.draw.connect(_draw_stage.bind(ink))
	add_child(ink)
	_strike_layer = ink
	if allow_deployment_drag:
		get_window().focus_exited.connect(cancel_deployment_drag)
		if native_deployment_touch and OS.has_feature("web"):
			var document := JavaScriptBridge.get_interface("document")
			_web_touch_canvas = document.getElementById("canvas")
			if _web_touch_canvas != null:
				# The Web input backend forwards touchcancel as a normal release.
				_web_touch_cancel = JavaScriptBridge.create_callback(_cancel_web_touch)
				_web_touch_canvas.addEventListener("touchcancel", _web_touch_cancel, true)
	resized.connect(_fit)
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_fit):
		get_viewport().size_changed.connect(_fit)
	_fit()


func _exit_tree() -> void:
	if _web_touch_canvas != null:
		_web_touch_canvas.removeEventListener("touchcancel", _web_touch_cancel, true)
		_web_touch_canvas = null
		_web_touch_cancel = null


func _make_battle_audio() -> FormationAudio:
	return FormationAudio.new()


func _backdrops() -> Array[Texture2D]:
	return [VALLEY, VALLEY_MID]


func _backdrop_tint() -> Color:
	return Color("#d3ded2")


func _configure_backdrop(_painting: TextureRect) -> void:
	pass


func _configure_lighting(sun: DirectionalLight3D, ambient: Environment) -> void:
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.light_color = Color("#ffecd1")
	sun.light_energy = 0.67
	sun.shadow_enabled = true
	ambient.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambient.ambient_light_color = Color("#e1eadf")
	ambient.ambient_light_energy = 0.53


func _aim_camera() -> void:
	_camera.position = Vector3(3.4, 8.3, 9.6)
	_camera.look_at(Vector3(0, 0, -0.10))


func setup(battle: Rules) -> void:
	_battle = battle
	_cargo_nameplate_index = battle.units.find_custom(_friendly_cargo) if focus_exchange_nameplates else -1
	_sync_visible_health()


func display_health(index: int) -> int:
	if not _review_frame.is_empty() and not is_replaying_review():
		return _review_frame.units[index].hp
	return _visible_health[index] if staged_exchanges else _battle.units[index].hp


func _sync_visible_health() -> void:
	if not staged_exchanges:
		return
	_visible_health.resize(_battle.units.size())
	for index in _battle.units.size():
		_visible_health[index] = _battle.units[index].hp


func set_playback_rate(rate: float) -> void:
	_playback_rate = rate
	for motion: Tween in _presentation_tweens:
		if motion.is_valid():
			motion.set_speed_scale(rate)
	if _jiang_action != null and not (_playback_paused or _holding_impact):
		_jiang_action.speed_scale = rate


func set_playback_paused(paused: bool) -> void:
	_playback_paused = paused
	_sync_motion_pause()
	if _battle_audio != null:
		_battle_audio.set_paused(paused)


func _sync_motion_pause() -> void:
	for motion: Tween in _presentation_tweens:
		if not motion.is_valid():
			_paused_motion_tweens.erase(motion)
			continue
		var should_pause := _playback_paused or (_holding_impact and motion != _beat_sequence)
		if should_pause:
			if motion.is_running():
				motion.pause()
				_paused_motion_tweens.append(motion)
		elif motion in _paused_motion_tweens:
			_paused_motion_tweens.erase(motion)
			motion.play()
	if _jiang_action != null:
		_jiang_action.speed_scale = 0.0 if _playback_paused or _holding_impact else _playback_rate


func _presentation_tween() -> Tween:
	_presentation_tweens = _presentation_tweens.filter(func(motion: Tween) -> bool: return motion.is_valid())
	var motion := create_tween().set_speed_scale(_motion_rate())
	_presentation_tweens.append(motion)
	if _playback_paused or _holding_impact:
		motion.pause()
		_paused_motion_tweens.append(motion)
	return motion


func _motion_rate() -> float:
	return REVIEW_RATE if is_replaying_review() else _playback_rate


func _desired_viewport_render_scale() -> float:
	if size.x < 2.0 or size.y < 2.0:
		return 1.0
	var base_scale := 1.0
	if is_inside_tree() and get_viewport() != null:
		var xf_scale := get_viewport().get_final_transform().get_scale()
		base_scale = maxf(1.0, maxf(xf_scale.x, xf_scale.y))
	var is_web := OS.has_feature("web")
	var cap := WuxiaSettingsStore.current_battle_vp_scale_cap()
	var floor_s := minf(1.35 if is_web else 1.5, cap)
	var max_s := minf(1.75 if is_web else 2.0, cap)
	var max_dim := 2304.0 if is_web else 2880.0
	if cap <= 1.05:
		max_dim = 1600.0 if is_web else 1920.0
	elif cap <= 1.40:
		max_dim = 1920.0 if is_web else 2304.0
	var target := clampf(minf(maxf(base_scale, floor_s), cap), 1.0, max_s)
	var max_side := maxf(size.x, size.y)
	if max_side * target > max_dim:
		target = maxf(1.0, max_dim / max_side)
	return target


func _desired_viewport_size() -> Vector2i:
	var s := _desired_viewport_render_scale()
	return Vector2i(maxi(2, roundi(size.x * s)), maxi(2, roundi(size.y * s)))


func _unproject_to_stage(world_pos: Vector3) -> Vector2:
	var vp_pt := _camera.unproject_position(world_pos)
	if _viewport != null and _viewport.size.x > 0 and _viewport.size.y > 0 and size.x > 0.0 and size.y > 0.0:
		return Vector2(vp_pt.x * (size.x / float(_viewport.size.x)), vp_pt.y * (size.y / float(_viewport.size.y)))
	return vp_pt


func _stage_to_viewport_point(stage_pos: Vector2) -> Vector2:
	if _viewport != null and _viewport.size.x > 0 and _viewport.size.y > 0 and size.x > 0.0 and size.y > 0.0:
		return Vector2(stage_pos.x * (float(_viewport.size.x) / size.x), stage_pos.y * (float(_viewport.size.y) / size.y))
	return stage_pos


func _fit() -> void:
	_viewport.size = _desired_viewport_size()
	_fit_camera()
	if not _entrance_camera_from.is_empty():
		_update_entrance_camera()
	_update_tags()
	_strike_layer.queue_redraw()


func _wide_camera_size() -> float:
	var extra_row := float(_battle.board_size.y - Rules.SIZE.y)
	return maxf(6.55 + extra_row * 0.82, (11.1 + extra_row * 1.22) * size.y / maxf(size.x, 1.0))


func deployment_camera_pose() -> Dictionary:
	return {"position": _camera.position, "center": get_global_rect().get_center(),
		"scale": _camera.size / maxf(1.0, size.y)}


func set_live_battle(active: bool, deployment_pose: Dictionary = {}) -> void:
	if _live_battle == active:
		return
	_clear_entrance_camera()
	_live_battle = active
	_fit_camera()
	if active and not deployment_pose.is_empty():
		_entrance_camera_from = deployment_pose
		_entrance_camera_progress = 0.0
		_update_entrance_camera()
		_entrance_waiting_for_draw = DisplayServer.get_name() != "headless"
		if _entrance_waiting_for_draw and not RenderingServer.frame_post_draw.is_connected(_entrance_frame_drawn):
			RenderingServer.frame_post_draw.connect(_entrance_frame_drawn, CONNECT_ONE_SHOT)
	_update_tags()
	_strike_layer.queue_redraw()


func _update_entrance_camera() -> void:
	_entrance_camera_to = {"position": _camera.position, "size": _camera.size}
	_blend_entrance_camera()


func _entrance_frame_drawn() -> void:
	_entrance_waiting_for_draw = false


func _advance_entrance_camera(delta: float) -> void:
	if _entrance_waiting_for_draw:
		return
	# A slow first frame should not skip the visible camera movement.
	var elapsed := minf(delta, ENTRANCE_MAX_FRAME_SECONDS) * _playback_rate
	_entrance_camera_progress = minf(1.0, _entrance_camera_progress + elapsed / BATTLE_ENTRANCE_SECONDS)
	_blend_entrance_camera()
	if _entrance_camera_progress == 1.0:
		_clear_entrance_camera()
		battle_entrance_finished.emit()


func _blend_entrance_camera() -> void:
	var progress := (1.0 - cos(_entrance_camera_progress * PI)) * 0.5
	var shift: Vector2 = get_global_rect().get_center() - _entrance_camera_from.center
	var origin: Vector3 = _entrance_camera_from.position
	var scale: float = _entrance_camera_from.scale
	# Keep the projected feet where they were when the panel expands.
	origin += (_camera.basis.x * shift.x - _camera.basis.y * shift.y) * scale
	_camera.position = origin.lerp(_entrance_camera_to.position, progress)
	_camera.size = lerpf(scale * maxf(1.0, size.y), _entrance_camera_to.size, progress)
	_update_tags()
	_strike_layer.queue_redraw()


func _clear_entrance_camera() -> void:
	_entrance_waiting_for_draw = false
	_entrance_camera_from.clear()
	_entrance_camera_to.clear()


func _fit_camera() -> void:
	_camera.transform = _wide_camera_transform
	var wide := _wide_camera_size()
	_camera.size = wide
	if _review_frame.is_empty():
		if _live_battle:
			if live_edge_hud:
				_frame_live_board(Vector2(80, 170), -8.0)
			else:
				_fit_live_camera()
		return
	var action: Dictionary = _review_frame.get("action", {})
	if not _review_close_up or action.is_empty():
		return
	var cells := _review_focus_cells(action)
	var bounds := Rect2(_camera_plane(_world_position(cells[0])), Vector2.ZERO)
	for cell: Vector2i in cells:
		for corner in 6:
			bounds = bounds.expand(_camera_plane(_hex_point(cell, corner)))
		bounds = bounds.expand(_camera_plane(_world_position(cell) + Vector3.UP * 1.85))
	var aspect := float(_viewport.size.x) / _viewport.size.y
	_camera.size = maxf(wide * 0.61, maxf(bounds.size.y, bounds.size.x / aspect) * 1.36)
	_center_camera(bounds.get_center())


func _fit_live_camera() -> void:
	pass


func _frame_live_board(padding: Vector2, upper_room := 0.0) -> void:
	var viewport_size := size
	var available := viewport_size - padding
	if available.x <= 0.0 or available.y <= 0.0:
		return
	var bounds := Rect2(_camera_plane(_world_position(Vector2i.ZERO)), Vector2.ZERO)
	for row in _battle.board_size.y:
		for column in _battle.board_size.x:
			var cell := Vector2i(column, row)
			for corner in 6:
				bounds = bounds.expand(_camera_plane(_hex_point(cell, corner)))
			bounds = bounds.expand(_camera_plane(_world_position(cell) + Vector3.UP * 1.70))
	var units_per_pixel := maxf(bounds.size.x / available.x, bounds.size.y / available.y) * live_camera_pullback
	_camera.size = viewport_size.y * units_per_pixel
	_center_camera(bounds.get_center() + Vector2(0, upper_room * units_per_pixel))


func _center_camera(center: Vector2) -> void:
	var offset := center - _camera_plane(_wide_camera_transform.origin)
	_camera.position += _wide_camera_transform.basis.x * offset.x + _wide_camera_transform.basis.y * offset.y


func _camera_plane(point: Vector3) -> Vector2:
	return Vector2(_wide_camera_transform.basis.x.dot(point), _wide_camera_transform.basis.y.dot(point))


func _review_focus_cells(action: Dictionary) -> Array[Vector2i]:
	var cells: Array[Vector2i] = [action.from, action.to]
	cells.append_array(action.get("sweep_cells", []))
	var push: Dictionary = action.get("push", {})
	if not push.is_empty():
		cells.append(push.landing)
		if push.has("blocked_cell"):
			cells.append(push.blocked_cell)
	if action.has("follow_step"):
		cells.append(action.follow_step)
	var cover: Dictionary = action.get("cover", {})
	if not cover.is_empty():
		for unit: Dictionary in _review_frame.units:
			if unit.team == 0 and unit.short_name == cover.name:
				cells.append(cover.get("cell", unit.cell))
				break
	return cells


func set_review_close_up(enabled: bool) -> void:
	_review_close_up = enabled
	_update_review_pose()
	_fit()


func _update_review_pose() -> void:
	if _jiang_motion == null:
		return
	var action: Dictionary = _review_frame.get("action", {})
	var show_contact: bool = _review_close_up and not is_replaying_review() and action.get("type") == "hit" and action.index == 0
	if show_contact:
		_jiang_motion.show_contact_pose(_review_effect(action), _figures[0], PUSH_CONTACT)
	elif _review_contact_pose:
		_figures[0].position.z = 0.0
		_pose_jiang()
	_review_contact_pose = show_contact


func _review_effect(action: Dictionary) -> String:
	return str(action.get("effect", "sweep" if action.get("sweep_followup", false) else "strike"))


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	var update_grid := deploying or _deploying != deploying
	if deploying and not _deploying:
		_stop_presentation_tweens()
	_battle = battle
	_sync_visible_health()
	_selected = selected
	_deploying = deploying
	_set_ground_action({})
	if _contact_effects != null:
		_contact_effects.clear()
	if not deploying:
		cancel_deployment_drag()
	if deploying:
		_contact_log.clear()
	_strike_marks.clear()
	_support_cue.clear()
	var pushes := {}
	for event: Dictionary in events:
		if event.has("push"):
			pushes[event.target] = event.push
	_mark_time = STRIKE_TIME if not events.is_empty() else 0.0
	for index in _actors.size():
		var unit: Dictionary = battle.units[index]
		var actor := _actors[index]
		var figure := _figures[index]
		var to := _world_position(unit.cell)
		var push: Dictionary = pushes.get(index, {})
		var pushed := int(push.get("steps", 0)) > 0
		var motion: Tween = _motions[index]
		if motion != null and motion.is_valid():
			motion.kill()
		figure.position = Vector3.ZERO
		if deploying:
			figure.rotation = Vector3.ZERO
		actor.visible = _unit_model_visible(index, unit.hp) or pushed
		if events.is_empty():
			actor.position = to
			_face(actor, Vector3.RIGHT if unit.team == 0 else Vector3.LEFT)
			if index == 0:
				_pose_jiang()
		else:
			var shift := to - actor.position
			if pushed:
				_face(actor, -shift)
				var recoil := _presentation_tween()
				_motions[index] = recoil
				recoil.tween_property(actor, "position", to, PUSH_TRAVEL).set_delay(PUSH_CONTACT).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				if unit.hp == 0:
					recoil.tween_callback(actor.hide)
			elif shift.length_squared() > 0.001:
				_face(actor, shift)
				var delay := 0.0 if push.is_empty() else PUSH_CONTACT + 0.07
				_motions[index] = _presentation_tween().set_parallel(true)
				_motions[index].tween_property(actor, "position", to, 0.27).set_delay(delay).set_trans(Tween.TRANS_SINE)
				_motions[index].tween_property(figure, "position:y", 0.08, 0.12).set_delay(delay).set_trans(Tween.TRANS_SINE)
				_motions[index].chain().tween_property(figure, "position:y", 0.0, 0.14).set_trans(Tween.TRANS_SINE)
	var strikers := {}
	for event: Dictionary in events:
		if event.type != "hit":
			continue
		_strike_marks.append(event)
		if not strikers.has(event.index):
			_strike(event)
			strikers[event.index] = true
	if update_grid:
		_rebuild_grid()
	_sync_deployment_focus()
	_update_tags()
	_strike_layer.queue_redraw()


func _unit_model_visible(_index: int, health: int) -> bool:
	return health > 0


func _keep_defeated_fighter(_index: int) -> bool:
	return false


func _stop_presentation_tweens() -> void:
	_clear_entrance_camera()
	if _blade_trail != null:
		_blade_trail.clear()
	for motion: Tween in _presentation_tweens:
		if motion.is_valid():
			motion.kill()
	_presentation_tweens.clear()
	_paused_motion_tweens.clear()
	_beat_sequence = null
	_holding_impact = false
	_anticipating_strike = false


func play_beat(events: Array[Dictionary]) -> bool:
	if events.is_empty():
		return false
	var sequence := _presentation_tween()
	_beat_sequence = sequence
	var attack: Array[Dictionary] = []
	for event: Dictionary in events:
		if event.get("sweep_followup", false):
			attack.append(event)
			continue
		if not attack.is_empty():
			_queue_attack(sequence, attack)
			attack = []
		match str(event.type):
			"hit":
				attack.append(event)
			"move":
				_queue_step(sequence, event.index, event.to, 0.19, 0.01)
			"repair", "check_step", "swap", "hold":
				_queue_support(sequence, event)
	if not attack.is_empty():
		_queue_attack(sequence, attack)
	sequence.tween_callback(_finish_staged_beat)
	return true


func _queue_support(sequence: Tween, event: Dictionary) -> void:
	sequence.tween_callback(_begin_support.bind(event))
	sequence.tween_interval(0.31)


func _queue_attack(sequence: Tween, attack: Array[Dictionary]) -> void:
	var lead := attack[0]
	var shove: Dictionary = lead.get("push", {})
	var travel := int(shove.get("steps", 0)) > 0
	var impact_hold := _impact_hold_duration(attack)
	var windup := _attack_has_windup(lead)
	sequence.tween_callback(_begin_staged_attack.bind(attack, windup))
	if windup:
		sequence.tween_interval(EXCHANGE_WINDUP)
		sequence.tween_callback(_release_staged_attack.bind(lead))
	sequence.tween_interval(PUSH_CONTACT)
	sequence.tween_callback(_present_impact.bind(attack, impact_hold > 0.0))
	if impact_hold > 0.0:
		sequence.tween_interval(impact_hold)
		sequence.tween_callback(_release_impact_hold)
	if show_push_landings and not shove.is_empty():
		sequence.tween_interval(_push_travel_time(lead) if travel else 0.07)
		sequence.tween_callback(_settle_staged_push.bind(shove))
		sequence.tween_interval(push_landing_pause)
	else:
		sequence.tween_interval(0.28 if travel else 0.24)
	if lead.has("follow_step"):
		_queue_step(sequence, lead.index, lead.follow_step, 0.16, 0.02)


func _attack_has_windup(lead: Dictionary) -> bool:
	return clarify_staged_exchanges and not lead.has("charge")


func _absorbed_damage(hit: Dictionary) -> int:
	return int(hit.get("guarded", 0)) + int(hit.get("cover", {}).get("amount", 0))


func _impact_hold_duration(attack: Array[Dictionary]) -> float:
	if not impact_feedback:
		return 0.0
	var contacts := 0
	for hit: Dictionary in attack:
		var displaced := int(hit.get("push", {}).get("steps", 0)) > 0
		if _absorbed_damage(hit) > 0 or displaced or int(hit.damage) >= 5:
			return STRONG_IMPACT_HOLD
		contacts += int(int(hit.damage) > 0)
	if contacts > 1 or (contacts == 1 and attack[0].get("charge") == "release"):
		return STRONG_IMPACT_HOLD
	return LIGHT_IMPACT_HOLD if contacts == 1 else 0.0


func _push_travel_time(_hit: Dictionary) -> float:
	return PUSH_TRAVEL


func _present_impact(attack: Array[Dictionary], hold: bool) -> void:
	if hold:
		_holding_impact = true
		_sync_motion_pause()
	_land_staged_attack(attack)


func _release_impact_hold() -> void:
	_holding_impact = false
	_sync_motion_pause()


func _has_grounded_step(index: int) -> bool:
	return grounded_steps and index == 0 and _jiang_motion != null


func _queue_step(sequence: Tween, index: int, cell: Vector2i, duration: float, pause: float) -> void:
	var paced := duration + 0.14 if _has_grounded_step(index) else duration
	sequence.tween_callback(_play_step.bind(index, cell, paced))
	sequence.tween_interval(paced + pause)


func _play_step(index: int, cell: Vector2i, duration: float) -> void:
	var actor := _actors[index]
	var to := _world_position(cell)
	if show_ground_actions:
		_show_step_ground(index, cell)
	_face(actor, to - actor.position)
	var pace := _presentation_tween().set_parallel(true)
	pace.tween_property(actor, "position", to, duration).set_trans(Tween.TRANS_SINE)
	# Both live play and review use the same lead for a recorded landing hex.
	var lead := 1.0 if (cell.x + cell.y) % 2 == 0 else -1.0
	_animate_step(index, duration, pace, lead, to)
	if _battle_audio != null:
		pace.chain().tween_callback(_battle_audio.footstep.bind(cell))


func _show_step_ground(index: int, cell: Vector2i) -> void:
	_set_ground_action({cell: _step_ink(index)})


func _show_step_arrow(index: int, cell: Vector2i, ink: Color, nearby: Dictionary = {}) -> void:
	_strike_marks.clear()
	_strike_layer.queue_redraw()
	var markers := {cell: ink}
	markers.merge(nearby)
	_set_ground_action(markers)
	var actor := _actors[index].position
	_append_ground_arrow(Vector3(actor.x, 0, actor.z), _world_position(cell), ink)


func _step_ink(index: int) -> Color:
	return HIT_INK if _battle.units[index].get("advances", false) else FORM_LIGHT


func _animate_step(index: int, duration: float, pace: Tween, lead: float, _destination: Vector3) -> void:
	if _has_grounded_step(index):
		_jiang_motion.step(_figures[index], duration, pace, lead)
		return
	pace.tween_property(_figures[index], "position:y", 0.08, duration * 0.5)
	pace.chain().tween_property(_figures[index], "position:y", 0.0, duration * 0.5)


func _begin_staged_attack(attack: Array[Dictionary], windup: bool) -> void:
	var lead := attack[0]
	if _blade_trail != null:
		_blade_trail.clear()
	_support_cue.clear()
	if _contact_effects != null:
		_contact_effects.clear()
	_strike_marks.assign(attack)
	_attack_landed = false
	_anticipating_strike = windup
	_push_settled = false
	_pending_push_log = {}
	if show_ground_actions:
		var threats: Array[Dictionary] = []
		if windup or (clarify_staged_exchanges and is_replaying_review()):
			threats = attack
		_set_ground_action({lead.from: STEP_INK}, threats)
	_mark_time = STRIKE_TIME
	if windup:
		_face(_actors[lead.index], _world_position(lead.to) - _world_position(lead.from))
		_brace_for_attack(lead)
	else:
		_release_staged_attack(lead)
	if focus_exchange_nameplates:
		_update_tags()
	if not is_replaying_review():
		exchange_cue.emit(attack, false)
	_strike_layer.queue_redraw()


func _brace_for_attack(lead: Dictionary) -> void:
	var brace := _presentation_tween()
	brace.tween_property(_figures[lead.index], "position:z", -0.09, 0.085).set_trans(Tween.TRANS_SINE)
	brace.tween_property(_figures[lead.index], "position:z", 0.0, EXCHANGE_WINDUP - 0.085)


func _release_staged_attack(lead: Dictionary) -> void:
	_anticipating_strike = false
	_mark_time = STRIKE_TIME
	_strike(lead)
	if _battle_audio != null:
		_battle_audio.windup(lead)
	_strike_layer.queue_redraw()


func _begin_support(event: Dictionary) -> void:
	_strike_marks.clear()
	if _contact_effects != null:
		_contact_effects.clear()
	_set_ground_action({})
	_support_cue = event.duplicate()
	_mark_time = STRIKE_TIME
	match str(event.type):
		"repair":
			var previous := _visible_health[event.target]
			_visible_health[int(event.target)] += int(event.amount)
			_record_contact(event, previous, _visible_health[event.target])
			_update_tags()
			impact_visible.emit()
			var repaired: Array[Dictionary] = [event]
			exchange_cue.emit(repaired, true)
		"swap":
			_play_step(event.index, event.to, 0.24)
			_play_step(event.target, event.from, 0.24)
			_record_contact(event)
		"check_step":
			_record_contact(event)
	if focus_exchange_nameplates:
		_update_tags()
	_strike_layer.queue_redraw()


func _land_staged_attack(attack: Array[Dictionary]) -> void:
	if _jiang_motion != null and attack[0].index == 0:
		_jiang_motion.contact(PUSH_CONTACT)
		_sample_blade_trail(true)
	_attack_landed = true
	if show_ground_actions:
		var cells := {attack[0].from: STEP_INK}
		for hit: Dictionary in attack:
			if hit.damage > 0:
				cells[hit.to] = HIT_INK
			elif impact_feedback and _absorbed_damage(hit) > 0:
				cells[hit.to] = GUARD_INK
			if impact_feedback and hit.get("cover", {}).has("cell"):
				cells[hit.cover.cell] = GUARD_INK
		_set_ground_action(cells)
	var sweep_label := FormationReview.attack_name(attack[0])
	var contacts: Array[Dictionary] = []
	for hit: Dictionary in attack:
		var index: int = hit.target
		var damage: int = hit.damage
		var previous := _visible_health[index]
		_visible_health[index] = maxi(0, previous - damage)
		_record_contact(hit, previous, _visible_health[index], sweep_label)
		_play_hit_reaction(hit, _visible_health[index])
		if _contact_effects != null:
			var cue := _contact_effect(hit, str(attack[0].get("effect", "")), _visible_health[index])
			if not cue.is_empty():
				contacts.append(cue)
	if _contact_effects != null:
		_contact_effects.play(contacts)
	if _battle_audio != null:
		_battle_audio.contact(attack, _battle.units, _visible_health)
	_update_tags()
	_strike_layer.queue_redraw()
	if not is_replaying_review():
		impact_visible.emit()
		exchange_cue.emit(attack, true)


func _settle_staged_push(shove: Dictionary) -> void:
	_push_settled = true
	if not _pending_push_log.is_empty():
		_pending_push_log.text = _pending_push_log.resolved_text
		_pending_push_log = {}
	if shove.has("blocked_cell"):
		var landing := _world_position(shove.landing)
		var barrier := _world_position(shove.blocked_cell)
		var occupied := str(shove.blocker) == "退路被占"
		if _contact_effects != null:
			_contact_effects.play_stop(landing.lerp(barrier, 0.5), (barrier - landing).normalized(), occupied)
		if _battle_audio != null:
			_battle_audio.shove_stopped(occupied)
	_strike_layer.queue_redraw()


func _contact_effect(hit: Dictionary, form: String, remaining: int) -> Dictionary:
	var guarded := _absorbed_damage(hit) > 0
	var push: Dictionary = hit.get("push", {})
	var pushed := int(push.get("steps", 0)) > 0
	if int(hit.damage) <= 0 and not guarded and not pushed:
		return {}
	var target: Dictionary = _battle.units[hit.target]
	var origin := _world_position(hit.to)
	var cargo: bool = target.get("cargo", false)
	var broken_gate: bool = target.get("id") == "pine_gate" and remaining == 0
	var tint := HIT_INK if _battle.units[hit.index].team == 1 else BLOCK_LIGHT
	match form:
		"pierce":
			tint = THRUST_INK
		"sweep":
			tint = SWEEP_INK
	if broken_gate:
		tint = Color("#f4c483")
	return {"origin": origin, "direction": (origin - _world_position(hit.from)).normalized(),
		"height": 0.49 if cargo else 0.82, "damage": int(hit.damage), "guarded": guarded,
		"landing": _world_position(push.landing) if pushed else origin, "travel_time": _push_travel_time(hit),
		"tint": tint, "broken_gate": broken_gate}


func _play_hit_reaction(hit: Dictionary, remaining: int) -> void:
	var shove: Dictionary = hit.get("push", {})
	var pushed := int(shove.get("steps", 0)) > 0
	if hit.damage <= 0 and not pushed:
		return
	var index: int = hit.target
	var actor := _actors[index]
	var figure := _figures[index]
	var falls := remaining == 0 and not _keep_defeated_fighter(index)
	var reaction := _presentation_tween().set_parallel(true)
	if pushed:
		var landing := _world_position(shove.landing)
		_face(actor, actor.position - landing)
		reaction.tween_property(actor, "position", landing, PUSH_TRAVEL).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var directional: bool = clarify_staged_exchanges and not _battle.units[index].get("cargo", false)
	if directional:
		var away := actor.basis.inverse() * (_world_position(hit.to) - _world_position(hit.from)).normalized()
		var lean := Vector3(away.z, 0.0, -away.x)
		figure.rotation = lean * (0.42 if hit.get("charge") == "release" else 0.31)
		reaction.tween_property(figure, "rotation", lean * 1.09 if falls else Vector3.ZERO, 0.19) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if falls:
		if not directional:
			reaction.tween_property(figure, "rotation:z", 1.09, 0.19).set_trans(Tween.TRANS_QUAD)
		if show_push_landings and pushed:
			reaction.tween_interval(PUSH_TRAVEL)
		reaction.chain().tween_callback(actor.hide)
	elif not directional:
		reaction.tween_property(figure, "rotation:z", 0.15, 0.055)
		reaction.chain().tween_property(figure, "rotation:z", 0.0, 0.12).set_trans(Tween.TRANS_SINE)


func contact_snapshot() -> Array[Dictionary]:
	return _contact_log.duplicate(true)


func restore_contacts(rows: Array) -> void:
	_contact_log.assign(rows.duplicate(true))
	_pending_push_log = {}
	_strike_layer.queue_redraw()


func _record_contact(event: Dictionary, previous := 0, remaining := 0, sweep_label := "") -> void:
	if not show_contact_log or is_replaying_review():
		return
	var copy := FormationReview.describe(event, _battle.units, previous, remaining, sweep_label)
	var ink := HIT_INK if _battle.units[event.index].team == 1 else GUARD_INK
	var prefix := "第 %d 拍 · " % int(event.get("review_beat", _battle.tick))
	var row := {"text": prefix + copy, "ink": ink, "beat": int(event.get("review_beat", 0)), "action": int(event.get("review_action", -1))}
	if show_push_landings and event.has("push"):
		row.resolved_text = row.text
		row.text = prefix + FormationReview.describe(event, _battle.units, previous, remaining, sweep_label, false)
		_pending_push_log = row
	_contact_log.push_front(row)
	if _contact_log.size() > CONTACT_LOG_LIMIT:
		_contact_log.pop_back()
	_strike_layer.queue_redraw()


func set_battle_audio_enabled(enabled: bool) -> void:
	battle_audio_enabled = enabled
	if _battle_audio != null:
		_battle_audio.set_enabled(enabled)


func _finish_staged_beat() -> void:
	_beat_sequence = null
	if _blade_trail != null:
		_blade_trail.clear()
	_set_ground_action({})
	if _contact_effects != null:
		_contact_effects.clear()
	for index in _actors.size():
		_actors[index].position = _world_position(_battle.units[index].cell)
		_actors[index].visible = _unit_model_visible(index, _battle.units[index].hp)
	_sync_visible_health()
	_strike_marks.clear()
	_support_cue.clear()
	_mark_time = 0.0
	_update_tags()
	_strike_layer.queue_redraw()
	beat_finished.emit()


func _process(delta: float) -> void:
	if _playback_paused or _holding_impact:
		return
	if not _entrance_camera_from.is_empty():
		_advance_entrance_camera(delta)
		return
	_sample_blade_trail()
	if _contact_effects != null:
		_contact_effects.advance(delta * _motion_rate())
	if _mark_time > 0.0:
		_mark_time = maxf(0.0, _mark_time - delta * _motion_rate())
		_strike_layer.queue_redraw()
	if _battle != null and not _deploying:
		_update_tags()


func _face(actor: Node3D, direction: Vector3) -> void:
	actor.rotation.y = atan2(direction.x, direction.z)


func _strike(event: Dictionary) -> void:
	var attacker := _actors[int(event.index)]
	var from := _world_position(event.from)
	var to := _world_position(event.to)
	var direction := (to - from).normalized()
	_face(attacker, direction)
	var fighter := _figures[int(event.index)]
	if event.index == 0 and _jiang_motion != null:
		var effect := str(event.get("effect", "strike"))
		_jiang_motion.strike(effect, fighter, _presentation_tween(), PUSH_CONTACT)
		if _blade_trail != null:
			_blade_trail.start(effect)
		return
	var strike := _presentation_tween()
	strike.tween_property(fighter, "position:z", 0.25, 0.13).set_trans(Tween.TRANS_QUAD)
	strike.tween_property(fighter, "position:z", 0.0, 0.22).set_trans(Tween.TRANS_SINE)
	if event.index == 0 and _jiang_action != null:
		_jiang_action.play("SwordStudy", 0.08, 1.6)
		_jiang_action.seek(1.20, true)
		strike.tween_callback(_pose_jiang)


func _sample_blade_trail(at_contact := false) -> void:
	if _blade_trail != null and _blade_trail.is_active():
		_blade_trail.sample(_jiang_motion.phase(), _jiang_motion.blade_point(false),
			_jiang_motion.blade_point(true), at_contact)


func _pose_jiang() -> void:
	if _jiang_action != null:
		_jiang_action.play("SwordStudy")
		_jiang_action.seek(0.15, true)
		_jiang_action.pause()


func _update_tags() -> void:
	if _battle == null:
		return
	var compact := focus_exchange_nameplates and (_live_battle
		or (_cargo_nameplate_index >= 0 and is_replaying_review()))
	var focus := _exchange_nameplates() if compact else {}
	var order := focus.keys()
	if _cargo_nameplate_index >= 0 and not _deploying and not focus.has(_cargo_nameplate_index):
		order.append(_cargo_nameplate_index)
	for index in _tags.size():
		if index not in order:
			order.append(index)
	var occupied_tags: Array[Rect2] = []
	for index: int in order:
		var unit: Dictionary = _battle.units[index]
		var tag := _tags[index]
		var health := _health_bars[index]
		var hp := display_health(index)
		var marked := focus.has(index)
		var objective := index == _cargo_nameplate_index and not _deploying
		tag.visible = objective or (hp > 0 and not compact) or marked
		health.visible = hp > 0 or objective or marked
		if not health.visible:
			continue
		var label_height := 1.65 if index == 0 else (0.90 if unit.get("cargo", false) else 1.28)
		label_height = float(_figures[index].get_meta("tag_height", label_height))
		label_height *= _figures[index].scale.y
		var screen := _unproject_to_stage(_actors[index].position + Vector3.UP * label_height)
		var plate_size := Vector2(44.0, 0.0)
		if tag.visible:
			var short_name: String = unit.short_name if unit.has("short_name") else SHORT_NAMES[index]
			tag.text = "%s  %d/%d" % [short_name, hp, unit.max_hp] if objective else "%s  %d" % [short_name, hp]
			tag.reset_size()
			plate_size = tag.size
			if focus_exchange_nameplates:
				var paper := tag.get_theme_stylebox("normal") as StyleBoxFlat
				var side := HIT_INK if hp == 0 else BLOCK_LIGHT
				if not objective:
					side = ALLY if unit.team == 0 else ENEMY
				var ink: Color = focus.get(index, side)
				if paper.border_color != ink:
					paper.border_color = ink
		var bounds := Rect2(screen - Vector2(plate_size.x * 0.5, plate_size.y), plate_size + Vector2(0, 5))
		if compact or objective:
			bounds.position.x = clampf(bounds.position.x, 5.0, maxf(5.0, size.x - bounds.size.x - 5.0))
		for earlier: Rect2 in occupied_tags:
			if bounds.intersects(earlier):
				bounds.position.y = earlier.position.y - bounds.size.y
		occupied_tags.append(bounds)
		occupied_tags.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.position.y > b.position.y)
		if tag.visible:
			tag.position = bounds.position
		health.position = bounds.position + Vector2(0, plate_size.y)
		health.size.x = plate_size.x
		health.max_value = unit.max_hp
		health.value = hp


func _friendly_cargo(unit: Dictionary) -> bool:
	return unit.team == 0 and bool(unit.get("cargo", false))


func _exchange_nameplates() -> Dictionary:
	if _mark_time <= 0.0:
		return {}
	if not _strike_marks.is_empty():
		var roles := {_strike_marks[0].index: STEP_INK}
		for hit: Dictionary in _strike_marks:
			var ink := THREAT_INK
			if _attack_landed:
				if hit.damage > 0:
					ink = HIT_INK
				elif _absorbed_damage(hit) > 0:
					ink = GUARD_INK
			roles[hit.target] = ink
			if _attack_landed and hit.has("cover"):
				var protector := _battle.units.find_custom(func(unit: Dictionary) -> bool:
					return unit.team == 0 and unit.short_name == hit.cover.name)
				if protector >= 0:
					roles[protector] = GUARD_INK
		return roles
	if _support_cue.get("charge", "") in ["prepare", "miss"]:
		return {_support_cue.index: STEP_INK}
	match str(_support_cue.get("type", "")):
		"repair", "swap":
			return {_support_cue.index: GUARD_INK, _support_cue.target: GUARD_INK}
		"check_step":
			return {_support_cue.index: GUARD_INK, _support_cue.target: THREAT_INK}
	return {}


func show_opening(row: Dictionary) -> void:
	_opening = row
	_strike_layer.queue_redraw()


func show_review(frame: Dictionary) -> void:
	var stopped := is_replaying_review()
	if stopped:
		_clear_review_attack()
	_review_frame = frame
	if frame.is_empty():
		_update_review_pose()
		_fit_camera()
		present(_battle, false, -1)
		if stopped:
			review_attack_finished.emit()
		return
	_sync_deployment_focus()
	for index in _actors.size():
		var unit: Dictionary = frame.units[index]
		var actor := _actors[index]
		actor.position = _world_position(unit.cell)
		actor.visible = _unit_model_visible(index, unit.hp)
		_figures[index].position = Vector3.ZERO
		_figures[index].rotation = Vector3.ZERO
		_face(actor, Vector3.RIGHT if unit.team == 0 else Vector3.LEFT)
	if not frame.action.is_empty():
		var act: Dictionary = frame.action
		_face(_actors[act.index], _world_position(act.to) - _world_position(act.from))
	_update_review_pose()
	_fit_camera()
	_update_tags()
	_strike_layer.queue_redraw()
	if stopped:
		review_attack_finished.emit()


func is_replaying_review() -> bool:
	return not _review_replay_return.is_empty()


func can_replay_support(_event: Dictionary) -> bool:
	return false


func can_replay_step(event: Dictionary) -> bool:
	return event.get("type") == "move" and _has_grounded_step(event.index)


func play_review_attack(frame: Dictionary, attack: Array[Dictionary]) -> bool:
	if _review_frame.is_empty() or is_replaying_review() or attack.is_empty():
		return false
	var selected := _review_frame
	_stop_presentation_tweens()
	show_review(frame)
	_review_replay_return = selected
	for figure: Node3D in _figures:
		_review_replay_poses[figure] = figure.transform
		for part: Node3D in figure.find_children("*", "Node3D", true, false):
			_review_replay_poses[part] = part.transform
	for index in frame.units.size():
		_visible_health[index] = frame.units[index].hp
	_prepare_review_attack()
	var sequence := _presentation_tween()
	_beat_sequence = sequence
	if can_replay_support(attack[0]):
		_queue_support(sequence, attack[0])
	elif can_replay_step(attack[0]):
		_queue_step(sequence, attack[0].index, attack[0].to, 0.19, 0.01)
	else:
		_queue_attack(sequence, attack)
	sequence.tween_interval(0.33)
	sequence.tween_callback(_finish_review_attack)
	return true


func _prepare_review_attack() -> void:
	_pose_jiang()
	_update_review_pose()
	_update_tags()
	_strike_layer.queue_redraw()


func stop_review_attack() -> void:
	if is_replaying_review():
		show_review(_review_replay_return)


func _finish_review_attack() -> void:
	_presentation_tweens.erase(_beat_sequence)
	_beat_sequence = null
	stop_review_attack()


func _clear_review_attack() -> void:
	_review_replay_return = {}
	_stop_presentation_tweens()
	_sync_motion_pause()
	for part: Node3D in _review_replay_poses:
		part.transform = _review_replay_poses[part]
	_review_replay_poses.clear()
	_sync_visible_health()
	_pose_jiang()
	_mark_time = 0.0
	_strike_marks.clear()
	_pending_push_log = {}
	_set_ground_action({})
	if _contact_effects != null:
		_contact_effects.clear()
	if _battle_audio != null:
		_battle_audio.stop()


func _draw_review(canvas: Control) -> void:
	var act: Dictionary = _review_frame.action
	if act.is_empty():
		return
	var ink := FORM_LIGHT if _review_frame.units[act.index].team == 0 else HIT_INK
	match str(act.type):
		"hit":
			var targets: Array[Vector2i] = [act.to]
			if _review_close_up and act.has("sweep_cells"):
				targets.assign(act.sweep_cells)
			for cell: Vector2i in targets:
				var rim := cell_polygon(cell)
				canvas.draw_colored_polygon(rim, Color(HIT_INK, 0.27))
				rim.append(rim[0])
				canvas.draw_polyline(rim, Color("#5e2b24"), 5.0, true)
				canvas.draw_polyline(rim, HIT_INK, 2.4, true)
			_draw_forecast_arrow(canvas, act.from, act.to, ink, false, 4.0)
			if _review_contact_pose:
				_draw_jiang_blade(canvas, PUSH_CONTACT, _review_effect(act))
			if act.get("cover", {}).has("cell"):
				_draw_cover_contact(canvas, act.cover.cell, act.to, GUARD_INK)
			if act.has("push"):
				if show_push_landings:
					_draw_push(canvas, act, act.push.has("blocked_cell"), PUSH_LANDING_INK)
				elif act.push.steps > 0:
					_draw_forecast_arrow(canvas, act.to, act.push.landing, STEP_INK, true)
			if act.has("follow_step"):
				_draw_forecast_arrow(canvas, act.from, act.follow_step, STEP_INK, true)
		"move":
			_draw_forecast_arrow(canvas, act.from, act.to, ink, true)
		"hold":
			_draw_guard(canvas, act.index, GUARD_INK)
		"swap":
			_draw_forecast_arrow(canvas, act.from, act.to, GUARD_INK, true, 5.0)
			_draw_forecast_arrow(canvas, act.to, act.from, GUARD_INK, true, 5.0)
		"repair", "check_step":
			_draw_forecast_arrow(canvas, act.from, act.to, GUARD_INK, false)
			canvas.draw_arc(_project_cell(act.to, 0.12), 13.0, 0.0, TAU, 22, GUARD_INK, 2.4, true)


func _draw_opening(canvas: Control) -> void:
	if _opening.is_empty():
		return
	if _opening.has("health"):
		_draw_duel_opening(canvas)
		return
	var line := 0
	for act: Dictionary in _opening.actions:
		var actor: Dictionary = _battle.units[act.index]
		var target: Dictionary = _battle.units[act.target]
		var position := Vector2(26, 34 + line * 29)
		line += 1
		if not _actors[act.index].position.is_equal_approx(_world_position(act.from)):
			canvas.draw_arc(_project_cell(act.from, 0.12), 8.0, 0.0, TAU, 18,
				HIT_INK if act.type == "hit" else STEP_INK, 2.1, true)
		if act.type == "move":
			var ink := GUARD_INK if act.get("approach_basket", false) else STEP_INK
			_draw_forecast_arrow(canvas, act.from, act.to, ink, true)
			var copy := "%s · 向%s移步" % [actor.short_name, target.short_name]
			_draw_field_caption(canvas, position, copy, ink)
		elif act.type == "hold":
			canvas.draw_arc(_project_cell(act.from, 0.12), 10.0, 0.0, TAU, 24, GUARD_INK, 2.4, true)
			var copy := "%s · %s" % [actor.short_name, act.get("label", "留守篓旁" if act.adjacent else "回护受阻")]
			_draw_field_caption(canvas, position, copy, GUARD_INK)
		elif act.type == "hit":
			var rim := cell_polygon(act.to)
			canvas.draw_colored_polygon(rim, Color(HIT_INK, 0.28))
			rim.append(rim[0])
			canvas.draw_polyline(rim, Color("#5e2b24"), 6.0, true)
			canvas.draw_polyline(rim, HIT_INK, 2.6, true)
			_draw_forecast_arrow(canvas, act.from, act.to, HIT_INK, false)
			var copy := "%s · %s受击 %d" % [actor.short_name, target.short_name, act.damage]
			if act.get("effect") == "push" or (act.get("interrupted", false) and act.has("form")):
				copy = "%s · %s · %s受击 %d" % [actor.short_name, FormationReview.attack_name(act), target.short_name, act.damage]
				copy += _forecast_push_note(canvas, act)
			var mitigation := _mitigation_text(act, target.short_name)
			if not mitigation.is_empty():
				copy += " · " + mitigation
			_draw_field_caption(canvas, position, copy, HIT_INK)
		elif act.type == "repair":
			_draw_field_caption(canvas, position, "%s · 紧结 · 药篓 +%d" % [actor.short_name, act.amount], GUARD_INK)
		elif act.type == "check_step":
			_draw_field_caption(canvas, position, "%s · 识势 · %s停步" % [actor.short_name, target.short_name], GUARD_INK)
		elif act.type == "swap":
			_draw_forecast_arrow(canvas, act.from, act.to, GUARD_INK, true)
			_draw_field_caption(canvas, position, "%s与%s · 换位" % [actor.short_name, target.short_name], GUARD_INK)
	for name_text: String in _opening.stopped:
		_draw_field_caption(canvas, Vector2(26, 34 + line * 29), "%s · 本拍停手" % name_text, STOP_INK)
		line += 1
	if line == 0:
		_draw_field_caption(canvas, Vector2(26, 34), "对手本拍未出手", STOP_INK)


func _show_forecast_impact(_cell: Vector2i) -> bool:
	return true


func _draw_duel_opening(canvas: Control) -> void:
	var captions: Array[Dictionary] = []
	var health: Array = _opening.health.duplicate()
	for act: Dictionary in _opening.actions:
		var actor: Dictionary = _battle.units[act.index]
		var ink := FORM_LIGHT if actor.team == 0 else HIT_INK
		if actor.cell != act.from:
			canvas.draw_arc(_project_cell(act.from, 0.12), 7.0, 0.0, TAU, 18, ink, 2.1, true)
		if act.type == "move":
			_draw_forecast_arrow(canvas, act.from, act.to, ink, true)
			captions.append({"text": "%s · 移步" % actor.short_name, "ink": ink})
			continue
		if act.type == "hold":
			var cue_ink := GUARD_INK
			if act.has("charge"):
				cue_ink = STEP_INK
				_draw_deployment_cell(canvas, act.to, cue_ink, 0.22)
				_draw_forecast_arrow(canvas, act.from, act.to, cue_ink, true)
			else:
				_draw_guard(canvas, act.index, cue_ink)
			captions.append({"text": "%s · %s" % [actor.short_name, act.label], "ink": cue_ink})
			continue
		var before: int = health[act.target]
		var damage: int = act.damage
		health[act.target] = before - damage
		if damage > 0 and _show_forecast_impact(act.to):
			var rim := cell_polygon(act.to)
			canvas.draw_colored_polygon(rim, Color(HIT_INK, 0.26))
			rim.append(rim[0])
			canvas.draw_polyline(rim, Color("#5e2b24"), 5.0, true)
			canvas.draw_polyline(rim, HIT_INK, 2.2, true)
		if act.get("sweep_followup", false):
			continue
		_draw_forecast_arrow(canvas, act.from, act.to, ink, false, 4.0)
		var target: Dictionary = _battle.units[act.target]
		var label := FormationReview.attack_name(act)
		var copy := "%s · %s · %s %d→%d" % [actor.short_name, label, target.short_name, before, health[act.target]]
		if act.get("cover", {}).has("cell"):
			_draw_cover_contact(canvas, act.cover.cell, act.to, GUARD_INK)
			copy += " · " + _mitigation_text(act, target.short_name)
		elif int(act.get("guarded", 0)) > 0:
			copy += " · " + _mitigation_text(act, target.short_name)
		var act_sweeps: Array = act.get("sweep_cells", []) as Array
		if act.get("effect") == "sweep" and act_sweeps.size() > 1:
			copy = "%s · %s · 命中 %d 处" % [actor.short_name, label, act_sweeps.size()]
		copy += _forecast_push_note(canvas, act)
		if act.has("follow_step"):
			_draw_forecast_arrow(canvas, act.from, act.follow_step, ink, true)
		captions.append({"text": copy, "ink": ink})
	for actor: String in _opening.stopped:
		captions.append({"text": "%s · 本拍停手" % actor, "ink": STOP_INK})
	if captions.is_empty():
		captions.append({"text": "本拍无人移动或出手", "ink": STOP_INK})
	for line in captions.size():
		var caption := captions[line]
		_draw_field_caption(canvas, Vector2(26, 34 + line * 29), caption.text, caption.ink)


func _forecast_push_note(canvas: Control, act: Dictionary) -> String:
	if not act.has("push"):
		return ""
	var shove: Dictionary = act.push
	var note := ""
	if shove.steps > 0:
		_draw_forecast_arrow(canvas, act.to, shove.landing, STEP_INK, true)
		note = " · 退 %d 格" % shove.steps
	if not str(shove.blocker).is_empty():
		note += " · " + str(shove.blocker)
	return note


func _draw_forecast_arrow(canvas: Control, origin: Vector2i, destination: Vector2i, ink: Color, dashed: bool, lane_shift := 0.0) -> void:
	var from := _project_cell(origin, 0.12)
	var to := _project_cell(destination, 0.12)
	var sense := (to - from).normalized()
	var across := sense.orthogonal()
	var tail := from + sense * 13.0 + across * lane_shift
	var tip := to - sense * 9.0 + across * lane_shift
	var wing := across * 7.0
	var dark := Color(Color("#372c21"), ink.a)
	canvas.draw_line(tail, tip, dark, 7.0, true)
	if dashed:
		canvas.draw_dashed_line(tail, tip, ink, 3.0, 8.0, true, true)
	else:
		canvas.draw_line(tail, tip, ink, 3.0, true)
	canvas.draw_polyline(PackedVector2Array([tip - sense * 10.0 + wing, tip, tip - sense * 10.0 - wing]), ink, 3.1, true)


func _draw_stage(canvas: Control) -> void:
	_draw_strikes(canvas)
	if _keyboard_cell != NO_CELL and has_focus():
		_draw_deployment_cursor(canvas)
	if _drag_index >= 0 and Rect2(Vector2.ZERO, size).has_point(_pointer_position):
		var touch := _deployment_touch_index >= 0
		var offset := Vector2(19, -22) if touch else Vector2(19, 26)
		var badge := (_pointer_position + offset).clamp(Vector2(14, 26), size - Vector2(156 if touch else 75, 12))
		var name := str(_battle.units[_drag_index].short_name)
		var copy := "%s · 放手落位" % name if touch and _drag_target != NO_CELL else name
		_draw_field_caption(canvas, badge, copy, FORM_LIGHT)


func _draw_strikes(canvas: Control) -> void:
	if not _review_frame.is_empty() and not is_replaying_review():
		_draw_review(canvas)
		return
	if _deploying:
		if _drag_origin.x >= 0:
			_draw_deployment_cell(canvas, _drag_origin, BLOCK_LIGHT, 0.22)
		if _drag_target.x >= 0:
			_draw_deployment_cell(canvas, _drag_target, FORM_LIGHT, 0.47)
		_draw_opening(canvas)
	elif not _contact_log.is_empty() and not is_replaying_review():
		_draw_contact_log(canvas)
	if _mark_time <= 0.0:
		return
	if not _support_cue.is_empty():
		_draw_support(canvas)
		return
	if _anticipating_strike:
		return
	var alpha := minf(_mark_time / 0.25, 1.0)
	var elapsed := STRIKE_TIME - _mark_time
	if staged_exchanges:
		elapsed = maxf(PUSH_CONTACT, elapsed) if _attack_landed else minf(PUSH_CONTACT - 0.001, elapsed)
	if readable_grid and not show_ground_actions and elapsed >= PUSH_CONTACT:
		_draw_impact_cells(canvas, alpha)
	var caption_y := 34.0 + _caption_top_inset()
	_frame_caption_keys.clear()
	for mark: Dictionary in _strike_marks:
		var from := _project_cell(mark.from, 0.64)
		var to := _project_cell(mark.to, 0.72)
		var ending := to - from
		var flash := Color("#ffedaf")
		flash.a = alpha
		if _jiang_motion != null and mark.index == 0 and not mark.get("sweep_followup", false):
			_draw_jiang_blade(canvas, elapsed, str(mark.get("effect", "strike")))
		if mark.has("form"):
			var cap_before := _frame_caption_keys.size()
			_draw_form(canvas, mark, elapsed, alpha, caption_y)
			if _frame_caption_keys.size() > cap_before:
				caption_y += 29.0
		elif staged_exchanges and not mark.get("sweep_followup", false):
			var attacker: Dictionary = _battle.units[mark.index]
			var basic: Dictionary = mark.get("basic_attack", {})
			var blade := Color(FORM_LIGHT if attacker.team == 0 else HIT_INK, alpha)
			var blade_from := _basic_attack_origin(mark)
			var blade_to := _basic_attack_destination(mark)
			_draw_basic_attack(canvas, blade_from, blade_to, elapsed, blade, str(basic.get("effect", "")))
			if (not _live_battle or live_attack_captions) and (not show_contact_log or elapsed < PUSH_CONTACT):
				var cap_before2 := _frame_caption_keys.size()
				_draw_field_caption(canvas, Vector2(26, caption_y), "%s · %s" % [attacker.short_name, basic.get("label", "出手")], blade)
				if _frame_caption_keys.size() > cap_before2:
					caption_y += 29.0
		if elapsed < PUSH_CONTACT and (staged_exchanges or mark.has("form") or mark.get("sweep_followup", false)):
			continue
		var target: Dictionary = _battle.units[mark.target]
		var mitigation := _mitigation_text(mark, str(target.get("short_name", "")))
		if mark.get("cover", {}).has("cell"):
			_draw_cover_contact(canvas, mark.cover.cell, mark.to, Color(GUARD_INK, alpha))
		if staged_exchanges and target.get("id") == "basket":
			if not show_contact_log:
				var detail := "%s受击 %d" % [target.short_name, mark.damage]
				if not mitigation.is_empty():
					detail += "  ·  " + mitigation
				_draw_field_caption(canvas, Vector2(26, caption_y), detail, Color(FORM_LIGHT, alpha))
				caption_y += 29.0
			continue
		if not mitigation.is_empty() and not show_contact_log:
			_draw_field_caption(canvas, Vector2(26, caption_y), mitigation, Color(FORM_LIGHT, alpha))
			caption_y += 29.0
		if staged_exchanges and int(mark.damage) == 0:
			continue
		canvas.draw_arc(to, 15.0, ending.angle() - 1.0, ending.angle() + 1.0, 10, flash, 3.0, true)
		_draw_damage_number(canvas, to, elapsed, int(mark.damage), flash)


func _draw_damage_number(canvas: Control, contact: Vector2, elapsed: float, damage: int, ink: Color) -> void:
	var point := contact + Vector2(11, -20 - elapsed * 38)
	canvas.draw_string_outline(ThemeDB.fallback_font, point, "−%d" % damage, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 5, Color(0.1, 0.08, 0.07, ink.a))
	canvas.draw_string(ThemeDB.fallback_font, point, "−%d" % damage, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ink)


func _caption_top_inset() -> float:
	return 58.0 if live_edge_hud and _live_battle else 0.0


func _draw_contact_log(canvas: Control) -> void:
	if has_node("MentorContactLinks"):
		return
	var font := get_theme_default_font()
	var width := 0.0
	for row: Dictionary in _contact_log:
		width = maxf(width, font.get_string_size(row.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x)
	var origin := Vector2(canvas.size.x - width - 39.0, 15.0 + _caption_top_inset())
	var panel := Rect2(origin, Vector2(width + 22.0, _contact_log.size() * 26.0 + 10.0))
	canvas.draw_rect(panel, Color(0.97, 0.95, 0.91, 0.84))
	canvas.draw_rect(panel, Color(0.58, 0.66, 0.62, 0.62), false, 1.0)
	for index in _contact_log.size():
		var row := _contact_log[index]
		var left := origin + Vector2(0, 6 + index * 26)
		var bar_ink := Color((row.ink as Color).darkened(0.35), 1.0 if index == 0 else 0.78)
		var txt_ink := Color(0.12, 0.15, 0.13, 1.0 if index == 0 else 0.78)
		canvas.draw_line(left + Vector2(2, 0), left + Vector2(2, 23), bar_ink, 2.0)
		canvas.draw_string(font, left + Vector2(10, 18), row.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, txt_ink)


func _draw_support(canvas: Control) -> void:
	var cue := _support_cue
	var actor: Dictionary = _battle.units[int(cue.index)]
	var target: Dictionary = _battle.units[int(cue.target)]
	var copy := ""
	match str(cue.type):
		"repair":
			var rim := cell_polygon(cue.to)
			canvas.draw_colored_polygon(rim, Color(GUARD_INK, 0.25))
			rim.append(rim[0])
			canvas.draw_polyline(rim, GUARD_INK, 2.4, true)
			copy = "%s · 紧结 · %s +%d" % [actor.short_name, target.short_name, cue.amount]
		"check_step":
			canvas.draw_arc(_project_cell(cue.to, 0.16), 12.0, 0.0, TAU, 24, GUARD_INK, 2.8, true)
			copy = "%s · 识势 · %s停步" % [actor.short_name, target.short_name]
		"swap":
			_draw_forecast_arrow(canvas, cue.from, cue.to, GUARD_INK, true, 5.0)
			_draw_forecast_arrow(canvas, cue.to, cue.from, GUARD_INK, true, 5.0)
			copy = "%s与%s · 换位护篓" % [actor.short_name, target.short_name]
		"hold":
			_draw_guard(canvas, cue.index, GUARD_INK)
			copy = "%s · %s" % [actor.short_name, cue.get("label", "留守篓旁" if cue.adjacent else "回护受阻")]
	if not show_contact_log or cue.type == "hold":
		_draw_field_caption(canvas, Vector2(26, 34.0 + _caption_top_inset()), copy, GUARD_INK)


func _basic_attack_destination(hit: Dictionary) -> Vector2:
	return _project_cell(hit.to, 0.93 * _figures[hit.target].scale.y)


func _basic_attack_origin(hit: Dictionary) -> Vector2:
	if _jiang_motion != null and hit.index == 0:
		return _unproject_to_stage(_jiang_motion.blade_point(false))
	return _project_cell(hit.from, 0.98 * _figures[hit.index].scale.y)


func _draw_jiang_blade(canvas: Control, elapsed: float, effect: String) -> void:
	var alpha := smoothstep(0.03, PUSH_CONTACT - 0.02, elapsed) * (1.0 - smoothstep(PUSH_CONTACT, 0.31, elapsed))
	if alpha <= 0.0:
		return
	var from := _unproject_to_stage(_jiang_motion.blade_point(false))
	var tip := _unproject_to_stage(_jiang_motion.blade_point(true))
	var light := Color(THRUST_INK if effect == "pierce" else FORM_LIGHT, alpha)
	if effect == "sweep":
		light = Color(SWEEP_INK, alpha)
	canvas.draw_line(from, tip, Color(light, alpha * 0.42), 5.0, true)
	canvas.draw_line(from, tip, light, 2.1, true)


func _draw_basic_attack(canvas: Control, from: Vector2, to: Vector2, elapsed: float, blade: Color, effect: String) -> void:
	if effect == "line":
		_draw_thrust(canvas, from, to, elapsed, blade)
	else:
		_draw_slash(canvas, from, to, elapsed, blade)


func _draw_impact_cells(canvas: Control, alpha: float) -> void:
	var affected := {}
	for hit: Dictionary in _strike_marks:
		if staged_exchanges and int(hit.damage) <= 0:
			continue
		affected[hit.to] = true
	for cell: Vector2i in affected:
		var rim := cell_polygon(cell)
		canvas.draw_colored_polygon(rim, Color("#dd6e4c", alpha * 0.24))
		rim.append(rim[0])
		canvas.draw_polyline(rim, Color("#522b24", alpha * 0.93), 4.8, true)
		canvas.draw_polyline(rim, Color(HIT_INK, alpha), 2.0, true)


func _mitigation_text(hit: Dictionary, target_name: String) -> String:
	if hit.has("cover"):
		return "%s%s挡 %d" % [hit.cover.name, hit.cover.get("label", "护篓"), hit.cover.amount]
	if hit.has("guarded"):
		return "%s%s挡 %d" % [target_name, hit.get("guard_label", "调息"), hit.guarded]
	return ""


func _draw_cover_contact(canvas: Control, defender: Vector2i, guarded: Vector2i, ink: Color) -> void:
	_draw_forecast_arrow(canvas, defender, guarded, ink, false, 6.0)
	canvas.draw_arc(_project_cell(guarded, 0.12), 17.0, 0.0, TAU, 24, ink, 2.6, true)


func _draw_cargo_rim(canvas: Control, cargo: Dictionary) -> void:
	var index := _battle.units.find(cargo)
	var hp := display_health(index) if staged_exchanges else int(cargo.hp)
	if hp <= 0 and index != _cargo_nameplate_index:
		return
	var rim := cell_polygon(cargo.cell)
	rim.append(rim[0])
	canvas.draw_polyline(rim, HIT_INK if hp <= 0 else Color("#edcd87"), 2.6, true)


func _project_cell(cell: Vector2i, height: float = 0.06) -> Vector2:
	return _unproject_to_stage(_world_position(cell) + Vector3.UP * height)


func _draw_form(canvas: Control, hit: Dictionary, elapsed: float, alpha: float, caption_y: float) -> void:
	var from := _basic_attack_origin(hit) if _jiang_motion != null and hit.index == 0 else _project_cell(hit.from, 0.98)
	var to := _project_cell(hit.to, 0.93)
	var blade := Color(FORM_LIGHT, alpha)
	var actor: Dictionary = _battle.units[hit.index]
	var hit_form := FormationReview.attack_name(hit)
	var hit_effect := str(hit.get("effect", ""))
	var sweep_arr: Array = hit.get("sweep_cells", []) as Array
	var copy := "%s · %s" % [actor.short_name, hit_form]
	if hit.has("review_beat") and hit.type == "hit" and hit.target != hit.index:
		copy += " · %s受击 %d" % [_battle.units[hit.target].short_name, int(hit.damage)]
	match hit_effect:
		"pierce":
			blade = Color(THRUST_INK, alpha)
			_draw_thrust(canvas, from, to, elapsed, blade)
			if elapsed >= PUSH_CONTACT and _battle.distance(hit.from, hit.to) == 2:
				copy += " · 直刺两格"
		"sweep":
			blade = Color(SWEEP_INK, alpha)
			_draw_sweep(canvas, hit, elapsed, blade)
			if elapsed >= PUSH_CONTACT:
				copy += " · 横扫命中 %d" % sweep_arr.size()
		_:
			if hit_effect != "push" or _blade_trail == null or hit.index != 0:
				_draw_slash(canvas, from, to, elapsed, blade)
			if elapsed >= PUSH_CONTACT and hit.get("interrupted", false):
				var across := (to - from).normalized().orthogonal() * 19.0
				canvas.draw_line(to - across, to + across, Color(BLOCK_LIGHT, alpha), 4.0, true)
				copy += " · 来势已断"
	if elapsed >= PUSH_CONTACT and hit.get("guard_after", false):
		_draw_guard(canvas, hit.index, Color(GUARD_INK, alpha))
		copy += " · 收剑入守"
	if elapsed >= PUSH_CONTACT and hit.has("push"):
		var shove: Dictionary = hit.push
		var steps := int(shove.steps)
		var blocked := shove.has("blocked_cell") and (steps == 0 or elapsed >= PUSH_CONTACT + PUSH_TRAVEL * 0.72)
		if show_push_landings:
			blocked = shove.has("blocked_cell") and _push_settled
			var travel := 1.0
			if steps > 0 and not _push_settled:
				var origin := _world_position(hit.to)
				var path := _world_position(shove.landing) - origin
				travel = clampf((_actors[hit.target].position - origin).dot(path) / path.length_squared(), 0.0, 0.99)
			_draw_push(canvas, hit, blocked, Color(PUSH_LANDING_INK, alpha), travel)
		else:
			_draw_push(canvas, hit, blocked, blade)
		if steps > 0 and (not show_push_landings or _push_settled):
			copy += " · 击退 %d 格" % steps
		if blocked:
			copy += " · " + str(shove.blocker)
			blade = Color(BLOCK_LIGHT, alpha)
	if (not _live_battle or live_attack_captions) and (not show_contact_log or elapsed < PUSH_CONTACT or hit.get("guard_after", false)):
		_draw_field_caption(canvas, Vector2(26, caption_y), copy, blade)


func _draw_thrust(canvas: Control, from: Vector2, to: Vector2, elapsed: float, ink: Color) -> void:
	var head := from.lerp(to, minf(1.0, elapsed / PUSH_CONTACT))
	var body := from.lerp(head, 0.58 * smoothstep(PUSH_CONTACT, 0.56, elapsed))
	if body.distance_squared_to(head) < 0.25:
		return
	var wing := (to - from).normalized().orthogonal() * 7.5
	canvas.draw_colored_polygon(PackedVector2Array([body + wing, head, body - wing]), Color(ink, ink.a * 0.32))
	canvas.draw_line(body, head, Color("#315964", ink.a), 6.0, true)
	canvas.draw_line(body, head, ink, 2.5, true)


func _draw_slash(canvas: Control, from: Vector2, to: Vector2, elapsed: float, ink: Color) -> void:
	if elapsed >= PUSH_CONTACT + 0.15:
		return
	var progress := minf(1.0, elapsed / PUSH_CONTACT)
	var curve := (to - from).normalized().orthogonal()
	if curve.y > 0:
		curve = -curve
	var trail := PackedVector2Array()
	for segment in range(9):
		var fraction := progress * float(segment) / 8.0
		trail.append(from.lerp(to, fraction) + curve * sin(PI * fraction) * 27.0)
	canvas.draw_polyline(trail, Color(ink, ink.a * 0.43), 10.0, true)
	canvas.draw_polyline(trail, ink, 3.0, true)


func _draw_sweep(canvas: Control, hit: Dictionary, elapsed: float, ink: Color) -> void:
	var origin := _world_position(hit.from)
	var ahead := _world_position(hit.to) - origin
	var facing := atan2(ahead.z, ahead.x)
	var left := 0.0
	var right := 0.0
	var sweep_list: Array = hit.get("sweep_cells", []) as Array
	for cell: Vector2i in sweep_list:
		var ray := _world_position(cell) - origin
		var angle := wrapf(atan2(ray.z, ray.x) - facing, -PI, PI)
		left = minf(left, angle)
		right = maxf(right, angle)
		if elapsed >= PUSH_CONTACT and not readable_grid:
			var rim := cell_polygon(cell)
			canvas.draw_colored_polygon(rim, Color(ink, ink.a * 0.26))
			rim.append(rim[0])
			canvas.draw_polyline(rim, ink, 2.4, true)
	var span := lerpf(left - 0.31, right + 0.31, minf(1.0, elapsed / PUSH_CONTACT))
	var trail := PackedVector2Array()
	for step in range(15):
		var angle := facing + lerpf(left - 0.31, span, float(step) / 14.0)
		var point := origin + Vector3(cos(angle) * HEX_WIDTH, 0.62, sin(angle) * HEX_WIDTH)
		trail.append(_unproject_to_stage(point))
	canvas.draw_polyline(trail, Color("#543f65", ink.a), 9.0, true)
	canvas.draw_polyline(trail, ink, 3.4, true)


func _draw_guard(canvas: Control, index: int, ink: Color) -> void:
	var at := _actors[index].position
	var loop := PackedVector2Array()
	for step in range(25):
		var angle := TAU * float(step) / 24.0
		var point := at + Vector3(cos(angle) * 0.52, 0.25, sin(angle) * 0.52)
		loop.append(_unproject_to_stage(point))
	canvas.draw_polyline(loop, Color(ink, ink.a * 0.42), 9.0, true)
	canvas.draw_polyline(loop, ink, 3.0, true)


func _draw_push(canvas: Control, hit: Dictionary, blocked: bool, blade: Color, travel := 1.0) -> void:
	var shove: Dictionary = hit.push
	var origin := _project_cell(hit.to)
	var landing := _project_cell(shove.landing)
	if int(shove.steps) > 0:
		if show_push_landings and travel >= 1.0:
			_draw_deployment_cell(canvas, shove.landing, blade, 0.19 * blade.a)
		var direction := (landing - origin).normalized()
		var wing := direction.orthogonal() * 6.0
		var tip := origin.lerp(landing, travel)
		canvas.draw_line(origin, tip, Color(0.12, 0.24, 0.21, blade.a), 6.0, true)
		canvas.draw_line(origin, tip, blade, 2.5, true)
		if origin.distance_to(tip) > 12.0:
			canvas.draw_polyline(PackedVector2Array([tip - direction * 11.0 + wing, tip, tip - direction * 11.0 - wing]), blade, 2.5, true)
	if blocked:
		var barrier := _project_cell(shove.blocked_cell)
		var marker := landing.lerp(barrier, 0.5 if show_push_landings else 0.57)
		var color := Color(BLOCK_LIGHT, blade.a)
		var across := (barrier - landing).normalized().orthogonal() * 13.0
		canvas.draw_line(marker - across, marker + across, Color(0.27, 0.15, 0.07, blade.a), 7.0, true)
		canvas.draw_line(marker - across, marker + across, color, 4.0, true)


func _draw_field_caption(canvas: Control, baseline: Vector2, copy: String, ink: Color) -> void:
	if baseline.x <= 32.0:
		if _frame_caption_keys.has(copy):
			return
		_frame_caption_keys.append(copy)
	var font := get_theme_default_font()
	var width := font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	var paper := Rect2(baseline - Vector2(11, 21), Vector2(width + 22, 28))
	var alpha := clampf(ink.a * 1.9, 0.0, 1.0)
	var bar_ink := Color(ink.darkened(0.32), alpha)
	var txt_ink := Color(0.12, 0.15, 0.13, alpha)
	canvas.draw_rect(paper, Color(0.97, 0.95, 0.91, 0.86 * alpha))
	canvas.draw_rect(paper, Color(0.56, 0.65, 0.60, 0.65 * alpha), false, 1.0)
	canvas.draw_line(paper.position + Vector2(1, 0), paper.position + Vector2(1, paper.size.y), bar_ink, 2.5)
	canvas.draw_string(font, baseline, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, txt_ink)


func _draw_tile_caption(canvas: Control, cell: Vector2i, copy: String, ink: Color, beside := false) -> void:
	var width := get_theme_default_font().get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	var center := _project_cell(cell)
	var bottom := center.y
	var left := center.x
	for point: Vector2 in cell_polygon(cell):
		bottom = maxf(bottom, point.y)
		left = minf(left, point.x)
	var baseline := Vector2(center.x - width * 0.5, bottom + 24.0)
	if beside and left >= width + 37.0:
		baseline = Vector2(left - width - 19.0, center.y + 7.0)
	baseline = baseline.clamp(Vector2(18, 28), canvas.size - Vector2(width + 18, 12))
	_draw_field_caption(canvas, baseline, copy, ink)


func _draw_deployment_cell(canvas: Control, cell: Vector2i, ink: Color, opacity: float) -> void:
	var rim := cell_polygon(cell)
	canvas.draw_colored_polygon(rim, Color(ink, opacity))
	for edge in rim.size():
		var next := rim[(edge + 1) % rim.size()]
		canvas.draw_line(rim[edge], next, Color("#37453b"), 5.0, true)
		canvas.draw_dashed_line(rim[edge], next, ink, 2.3, 7.0, true, true)


func _gui_input(event: InputEvent) -> void:
	if not _deploying:
		return
	if keyboard_deployment:
		if event is InputEventKey:
			_handle_deployment_key(event)
			return
		if event is InputEventMouseButton or event is InputEventScreenTouch:
			_clear_deployment_cursor()
	if not allow_deployment_drag:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var cell := _cell_at(event.position)
			if cell.x >= 0:
				tile_pressed.emit(cell)
				accept_event()
		return
	if native_deployment_touch:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if event is InputEventScreenTouch:
			_deployment_touch(event)
			accept_event()
			return
		if event is InputEventScreenDrag:
			_deployment_touch_drag(event)
			accept_event()
			return
		if _deployment_touch_index >= 0:
			return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var cell := _cell_at(event.position)
		if event.pressed:
			_pressed_cell = cell
			_pressed_index = _deployment_source_at(event.position, cell)
			_pointer_origin = event.position
		else:
			_release_deployment(cell)
		accept_event()
	elif event is InputEventMouseMotion and _pressed_index >= 0:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_update_deployment_drag(event.position)
		else:
			cancel_deployment_drag()


func _sync_deployment_focus() -> void:
	if not keyboard_deployment:
		return
	var active := _deploying and _grid.visible and _review_frame.is_empty() and _selected >= 0
	focus_mode = Control.FOCUS_ALL if active else Control.FOCUS_NONE
	if not active:
		_clear_deployment_cursor()


func _focus_deployment_cursor() -> void:
	if _selected >= 0:
		_keyboard_cell = _battle.units[_selected].cell
		_strike_layer.queue_redraw()


func _clear_deployment_cursor() -> void:
	if _keyboard_cell != NO_CELL:
		_keyboard_cell = NO_CELL
		_strike_layer.queue_redraw()


func _handle_deployment_key(event: InputEventKey) -> void:
	if focus_mode != Control.FOCUS_ALL or not event.pressed or _pressed_index >= 0 or _deployment_touch_index >= 0:
		return
	if event.alt_pressed or event.ctrl_pressed or event.meta_pressed:
		return
	var direction := Vector2.ZERO
	match event.keycode:
		KEY_UP: direction = Vector2.UP
		KEY_DOWN: direction = Vector2.DOWN
		KEY_LEFT: direction = Vector2.LEFT
		KEY_RIGHT: direction = Vector2.RIGHT
		KEY_END:
			if not event.echo:
				deployment_start_requested.emit()
			accept_event()
			return
		KEY_1, KEY_2, KEY_KP_1, KEY_KP_2:
			var index := 0 if event.keycode in [KEY_1, KEY_KP_1] else 1
			if index < _battle.deploy_count and not event.echo:
				deployment_picked.emit(index)
				_focus_deployment_cursor()
			accept_event()
			return
	if direction == Vector2.ZERO and not event.is_action_pressed("ui_accept"):
		return
	if _keyboard_cell == NO_CELL:
		_focus_deployment_cursor()
	if direction != Vector2.ZERO:
		_step_deployment_cursor(direction)
	elif not event.echo and _battle.can_deploy(_keyboard_cell):
		tile_pressed.emit(_keyboard_cell)
	accept_event()


func _step_deployment_cursor(direction: Vector2) -> void:
	var origin := _project_cell(_keyboard_cell)
	var best := _keyboard_cell
	var cost := INF
	for row in _battle.board_size.y:
		for column in _battle.board_size.x:
			var cell := Vector2i(column, row)
			if cell == _keyboard_cell or not _battle.can_deploy(cell):
				continue
			var shift := _project_cell(cell) - origin
			if shift.normalized().dot(direction) < 0.53:
				continue
			var distance := shift.length() + absf(shift.cross(direction)) * 1.6
			if distance < cost:
				cost = distance
				best = cell
	_keyboard_cell = best
	_strike_layer.queue_redraw()


func _draw_deployment_cursor(canvas: Control) -> void:
	var rim := cell_polygon(_keyboard_cell)
	canvas.draw_colored_polygon(rim, Color(STEP_INK, 0.12))
	rim.append(rim[0])
	canvas.draw_polyline(rim, Color("#362b20"), 6.0, true)
	canvas.draw_polyline(rim, STEP_INK, 3.0, true)
	var unit_name: String = _battle.units[_selected].short_name if _battle.units[_selected].has("short_name") else SHORT_NAMES[_selected]
	var occupant := _battle.unit_at(_keyboard_cell)
	var action := "回车换位" if occupant >= 0 and occupant != _selected else "回车落位"
	var pick := "1/2 选人 · " if _battle.deploy_count > 1 else ""
	_draw_field_caption(canvas, Vector2(26, size.y - 15), "%s · 方向键选格 · %s%s · End 选开打" % [unit_name, pick, action], STEP_INK)


func _cancel_web_touch(arguments: Array) -> void:
	if _deployment_touch_index < 0:
		return
	var touches: JavaScriptObject = arguments[0].changedTouches
	for index in int(touches.length):
		if int(touches.item(index).identifier) == _deployment_touch_index:
			cancel_deployment_drag()
			return


func _deployment_touch(event: InputEventScreenTouch) -> void:
	if event.canceled:
		if event.index == _deployment_touch_index:
			cancel_deployment_drag()
		return
	if event.pressed:
		if _deployment_touch_index >= 0:
			cancel_deployment_drag()
			return
		cancel_deployment_drag()
		_deployment_touch_index = event.index
		_pressed_cell = _cell_at(event.position)
		_pressed_index = _deployment_source_at(event.position, _pressed_cell, true)
		_pointer_origin = event.position
		return
	if event.index != _deployment_touch_index:
		return
	if not Rect2(Vector2.ZERO, size).has_point(event.position):
		cancel_deployment_drag()
	elif _drag_index >= 0:
		_release_deployment(_cell_at(event.position))
	elif _pointer_origin.distance_to(event.position) < TOUCH_DRAG_THRESHOLD:
		if _pressed_index >= 0:
			var picked := _pressed_index
			cancel_deployment_drag()
			deployment_picked.emit(picked)
		else:
			_release_deployment(_cell_at(event.position))
	else:
		cancel_deployment_drag()


func _deployment_touch_drag(event: InputEventScreenDrag) -> void:
	if event.index != _deployment_touch_index:
		return
	if _pressed_index >= 0:
		_update_deployment_drag(event.position, TOUCH_DRAG_THRESHOLD)
	elif _pointer_origin.distance_to(event.position) >= TOUCH_DRAG_THRESHOLD:
		cancel_deployment_drag()


func _update_deployment_drag(point: Vector2, threshold := DRAG_THRESHOLD) -> void:
	if _drag_index < 0:
		if _pointer_origin.distance_squared_to(point) < threshold * threshold:
			return
		_drag_index = _pressed_index
		_drag_origin = _display_deployment_cell(_drag_index)
	_pointer_position = point
	var cell := _cell_at(point)
	_drag_target = cell if _can_drop_at(cell) else NO_CELL
	_strike_layer.queue_redraw()


func _release_deployment(cell: Vector2i) -> void:
	var index := _drag_index
	var pressed_cell := _pressed_cell
	var valid_drop := index >= 0 and _can_drop_at(cell)
	cancel_deployment_drag()
	if valid_drop:
		deployment_dropped.emit(index, cell)
	elif index < 0 and pressed_cell.x >= 0 and pressed_cell == cell:
		tile_pressed.emit(cell)


func _can_drop_at(cell: Vector2i) -> bool:
	return cell != _drag_origin and _battle.can_deploy(cell)


func cancel_deployment_drag() -> void:
	_deployment_touch_index = -1
	_pressed_cell = NO_CELL
	_pressed_index = -1
	if _drag_index >= 0:
		_drag_index = -1
		_drag_origin = NO_CELL
		_drag_target = NO_CELL
		_strike_layer.queue_redraw()


func has_deployment_drag() -> bool:
	return _drag_index >= 0


func _deployment_source_at(point: Vector2, cell: Vector2i, touch := false) -> int:
	var body_first := touch or drag_visible_fighter_first
	var occupant := -1
	for index in _battle.deploy_count:
		if cell == _display_deployment_cell(index):
			occupant = index
			break
	if occupant >= 0 and not body_first:
		return occupant
	var nearest := -1
	var closest_foot := -INF
	var half_width := 24.0 if touch else 17.0
	for index in _battle.deploy_count:
		var foot := _unproject_to_stage(_actors[index].position)
		var head := _unproject_to_stage(_actors[index].position + Vector3.UP * 1.45)
		var body := Rect2(head - Vector2(half_width, 0), Vector2(half_width * 2.0, foot.y - head.y))
		if body.has_point(point) and foot.y > closest_foot:
			if not body_first:
				return index
			closest_foot = foot.y
			nearest = index
	return nearest if nearest >= 0 else occupant


func _display_deployment_cell(index: int) -> Vector2i:
	return _battle.units[index].cell


func _cell_at(point: Vector2) -> Vector2i:
	for row in _battle.board_size.y:
		for column in _battle.board_size.x:
			var cell := Vector2i(column, row)
			if Geometry2D.is_point_in_polygon(point, cell_polygon(cell)):
				return cell
	return NO_CELL


func _ray_mesh_distance_squared(origin: Vector3, end: Vector3, model: MeshInstance3D,
		faces: PackedVector3Array) -> float:
	var local_origin := model.to_local(origin)
	var local_end := model.to_local(end)
	if model.mesh.get_aabb().intersects_segment(local_origin, local_end) == null:
		return INF
	var nearest := INF
	for offset in range(0, faces.size(), 3):
		var contact: Variant = Geometry3D.segment_intersects_triangle(local_origin, local_end,
			faces[offset], faces[offset + 1], faces[offset + 2])
		if contact != null:
			nearest = minf(nearest, origin.distance_squared_to(model.to_global(contact)))
	return nearest


func cell_polygon(cell: Vector2i) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(6):
		points.append(_unproject_to_stage(_hex_point(cell, index)))
	return points


func _world_position(cell: Vector2i) -> Vector3:
	var center := Vector2(_battle.board_size - Vector2i.ONE) * 0.5
	return Vector3((cell.x + (cell.y % 2) * 0.5 - center.x - 0.25) * HEX_WIDTH, 0, (cell.y - center.y) * HEX_RADIUS * 1.5)


func _hex_point(cell: Vector2i, index: int) -> Vector3:
	var angle := deg_to_rad(30.0 + index * 60.0)
	return _world_position(cell) + Vector3(cos(angle) * HEX_RADIUS, 0.028, sin(angle) * HEX_RADIUS)


func _grid_material() -> StandardMaterial3D:
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	ink.vertex_color_use_as_albedo = true
	return ink


func _rebuild_grid() -> void:
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _grid_material())
	for row in _battle.board_size.y:
		for column in _battle.board_size.x:
			var cell := Vector2i(column, row)
			if cell in _battle.obstacles:
				continue
			var center := _world_position(cell) + Vector3.UP * (0.028 if readable_grid else 0.024)
			var ally_home := _battle.can_deploy(cell)
			var current: bool = _deploying and _selected >= 0 and _battle.units[_selected].cell == cell
			var tint := Color("#7ccbae") if ally_home else Color("#c87653")
			var alpha := 0.86 if _deploying else 0.43
			for index in range(6):
				var a := _hex_point(cell, index)
				var b := _hex_point(cell, (index + 1) % 6)
				if readable_grid:
					_grid_readable_edge(mesh, center, a, b, _deploying and ally_home, current)
					continue
				if _deploying and ally_home:
					mesh.surface_set_color(Color(tint, 0.36 if current else 0.12))
					for point: Vector3 in [center, a, b]:
						mesh.surface_add_vertex(point)
				mesh.surface_set_color(Color(tint, alpha))
				var inset_a := a.lerp(center, 0.063 if current else 0.025)
				var inset_b := b.lerp(center, 0.063 if current else 0.025)
				for point: Vector3 in [a, b, inset_a, inset_a, b, inset_b]:
					mesh.surface_add_vertex(point)
	mesh.surface_end()
	_grid.mesh = mesh


func _grid_readable_edge(mesh: ImmediateMesh, center: Vector3, a: Vector3, b: Vector3, home: bool, current: bool) -> void:
	if not home:
		var live := show_ground_actions and not _deploying and not impact_feedback
		var width := 0.064 if live else 0.036
		var ink := Color("#52362db0") if live else Color("#39413880")
		if paved_courtyard:
			width = 0.030
			ink = Color("#4b302047") if live else Color("#4b30205c")
		if subtle_ground_grid:
			width = 0.021
			ink.a = 0.18 if _deploying else 0.15
		if live_stone_grid and not _deploying:
			width = 0.035
			ink = Color("#4f372b9c")
		_grid_strip(mesh, a, b, a.lerp(center, width), b.lerp(center, width), ink)
		return
	var fill_width := 0.078 if paved_courtyard and not current else 0.104
	var edge_width := 0.023 if paved_courtyard and not current else 0.036
	var fill_a := a.lerp(center, fill_width)
	var fill_b := b.lerp(center, fill_width)
	var key_a := a.lerp(center, edge_width)
	var key_b := b.lerp(center, edge_width)
	var tint := Color("#e0fff0") if current else Color("#9be3c2")
	var fill_opacity := 0.35 if current else 0.19
	if paved_courtyard and not current:
		tint.a = 0.81
		fill_opacity = 0.10
	_grid_strip(mesh, a, b, key_a, key_b, Color("#172e25de"))
	_grid_strip(mesh, key_a, key_b, fill_a, fill_b, tint)
	mesh.surface_set_color(Color("#3b9579", fill_opacity))
	for point: Vector3 in [center, fill_a, fill_b]:
		mesh.surface_add_vertex(point)


func _set_ground_action(cells: Dictionary, attack: Array[Dictionary] = []) -> void:
	if _ground_action == null:
		return
	_ground_action.clear_surfaces()
	if cells.is_empty():
		return
	_ground_action.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _ground_action_ink)
	for cell: Vector2i in cells:
		var center := _world_position(cell) + Vector3.UP * 0.035
		var tint: Color = cells[cell]
		for index in range(6):
			var a := (_hex_point(cell, index) + Vector3.UP * 0.007).lerp(center, 0.08)
			var b := (_hex_point(cell, (index + 1) % 6) + Vector3.UP * 0.007).lerp(center, 0.08)
			var edge_a := a.lerp(center, 0.045)
			var edge_b := b.lerp(center, 0.045)
			var fill_a := a.lerp(center, 0.115)
			var fill_b := b.lerp(center, 0.115)
			_grid_strip(_ground_action, a, b, edge_a, edge_b, Color("#30251fe6"))
			_grid_strip(_ground_action, edge_a, edge_b, fill_a, fill_b, tint)
			_ground_action.surface_set_color(Color(tint, 0.20))
			for point: Vector3 in [center, fill_a, fill_b]:
				_ground_action.surface_add_vertex(point)
	for hit: Dictionary in attack:
		_add_ground_windup(hit.from, hit.to)
	_ground_action.surface_end()


func _add_ground_windup(origin: Vector2i, target: Vector2i) -> void:
	var from := _world_position(origin) + Vector3.UP * 0.055
	var to := _world_position(target) + Vector3.UP * 0.055
	var direction := (to - from).normalized()
	var across := direction.cross(Vector3.UP)
	var shaft := from + direction * 0.37
	var tip := to - direction * 0.37
	var shoulder := tip - direction * 0.16
	for outline: bool in [true, false]:
		var lift := Vector3.ZERO if outline else Vector3.UP * 0.006
		var width := 0.056 if outline else 0.028
		var ink := Color("#4c3525") if outline else STEP_INK
		_ground_arrow_stroke(_ground_action, shaft + lift, tip + lift, width, ink)
		_ground_arrow_stroke(_ground_action, shoulder + lift + across * 0.095, tip + lift, width, ink)
		_ground_arrow_stroke(_ground_action, shoulder + lift - across * 0.095, tip + lift, width, ink)


func _append_ground_arrow(from: Vector3, to: Vector3, ink: Color) -> void:
	var shift := to - from
	if _ground_action == null or shift.length_squared() < 0.09:
		return
	var height := Vector3.UP * 0.052
	var across := shift.normalized().cross(Vector3.UP)
	var tip := from.lerp(to, 0.74) + height
	var tail := from.lerp(to, 0.26) + height
	var shoulder := from.lerp(to, 0.57) + height
	_ground_action.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _ground_action_ink)
	for outline: bool in [true, false]:
		var lift := Vector3.ZERO if outline else Vector3.UP * 0.004
		var width := 0.045 if outline else 0.021
		var tint := Color("#302d26") if outline else ink
		_ground_arrow_stroke(_ground_action, tail + lift, tip + lift, width, tint)
		for side: float in [-1.0, 1.0]:
			var wing := shoulder + across * (0.10 * side)
			_ground_arrow_stroke(_ground_action, wing + lift, tip + lift, width, tint)
	_ground_action.surface_end()


func _ground_arrow_stroke(mesh: ImmediateMesh, start: Vector3, end: Vector3, width: float, ink: Color) -> void:
	var edge := (end - start).normalized().cross(Vector3.UP) * width
	_grid_strip(mesh, start - edge, end - edge, start + edge, end + edge, ink)


func _grid_strip(mesh: ImmediateMesh, a: Vector3, b: Vector3, inner_a: Vector3, inner_b: Vector3, color: Color) -> void:
	mesh.surface_set_color(color)
	for point: Vector3 in [a, b, inner_a, inner_a, b, inner_b]:
		mesh.surface_add_vertex(point)


func _add_fighter(index: int) -> void:
	var unit: Dictionary = _battle.units[index]
	var side := ALLY if unit.team == 0 else ENEMY
	var actor := Node3D.new()
	_world.add_child(actor)
	_actors.append(actor)
	var figure := Node3D.new()
	actor.add_child(figure)
	_figures.append(figure)
	_motions.append(null)
	_build_footing(actor, side)
	if index == 0:
		var jiang_scene: PackedScene = jiang_battle_model
		if jiang_scene == null:
			var jp := "res://assets/art/" + "sword_jiang/" + "study.glb"
			if ResourceLoader.exists(jp):
				jiang_scene = load(jp) as PackedScene
		if jiang_scene != null:
			var model := jiang_scene.instantiate() as Node3D
			model.scale *= 0.91
			figure.add_child(model)
			_jiang_action = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if use_jiang_motion:
				_jiang_motion = JiangMotion.new(model, _jiang_action, PUSH_CONTACT)
			_pose_jiang()
	else:
		_build_other_fighter(figure, index, side)
	var tag := Label.new()
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_theme_font_size_override("font_size", 15)
	tag.add_theme_color_override("font_color", Color("#1e2521"))
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color(0.97, 0.95, 0.91, 0.84)
	paper.border_color = side
	paper.set_border_width_all(1)
	paper.set_corner_radius_all(6)
	paper.content_margin_left = 7
	paper.content_margin_right = 7
	paper.content_margin_top = 2
	paper.content_margin_bottom = 2
	tag.add_theme_stylebox_override("normal", paper)
	add_child(tag)
	_tags.append(tag)
	var health := ProgressBar.new()
	health.show_percentage = false
	health.mouse_filter = Control.MOUSE_FILTER_IGNORE
	health.size.y = 3
	var well := StyleBoxFlat.new()
	well.bg_color = Color(0.84, 0.82, 0.77, 0.78)
	var fill := StyleBoxFlat.new()
	fill.bg_color = BLOCK_LIGHT if focus_exchange_nameplates and _friendly_cargo(unit) else side
	health.add_theme_stylebox_override("background", well)
	health.add_theme_stylebox_override("fill", fill)
	add_child(health)
	_health_bars.append(health)


func _build_footing(actor: Node3D, side: Color) -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = 0.32
	disc.bottom_radius = 0.32
	disc.height = 0.024
	var stand := _part(actor, disc, Vector3(0, 0.040, 0), side.darkened(0.22))
	stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_other_fighter(figure: Node3D, index: int, side: Color) -> void:
	_build_dummy(figure, side, index == 3)


func _add_figure_sprite(figure: Node3D, texture: Texture2D, height: float) -> void:
	var sprite := Sprite3D.new()
	sprite.texture = texture
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.pixel_size = height / float(texture.get_height())
	sprite.position.y = height * 0.5 + 0.035
	figure.add_child(sprite)


func _build_dummy(root: Node3D, side: Color, long_weapon: bool) -> void:
	var wood := Color("#765133")
	var base := CylinderMesh.new()
	base.top_radius = 0.15
	base.bottom_radius = 0.25
	base.height = 0.19
	base.radial_segments = 8
	_part(root, base, Vector3(0, 0.11, 0), wood.darkened(0.25))
	_box(root, Vector3(0.16, 0.52, 0.16), Vector3(0, 0.39, 0), wood)
	_box(root, Vector3(0.42, 0.38, 0.28), Vector3(0, 0.66, 0), wood.lightened(0.13))
	_box(root, Vector3(0.43, 0.08, 0.30), Vector3(0, 0.59, 0), side.darkened(0.22))
	_box(root, Vector3(0.29, 0.27, 0.25), Vector3(0, 0.98, 0), wood.lightened(0.20))
	_box(root, Vector3(0.34, 0.10, 0.29), Vector3(0, 1.12, 0), side.darkened(0.28))
	_box(root, Vector3(0.13, 0.033, 0.014), Vector3(0, 1.01, 0.13), wood.darkened(0.63))
	for sign_value in [-1, 1]:
		var arm := _box(root, Vector3(0.15, 0.14, 0.31), Vector3(sign_value * 0.23, 0.72, 0.12), wood)
		arm.rotation.y = sign_value * 0.44
	var staff := _box(root, Vector3(0.085, 0.92 if long_weapon else 0.63, 0.072), Vector3(0.30, 0.77, 0.31), Color("#9a724c"))
	staff.rotation_degrees = Vector3(36 if long_weapon else 22, 0, -17)


func _build_courtyard() -> void:
	var stone := Color("#6c7064")
	var slabs: Array[ShaderMaterial] = []
	for tint: Color in [Color("#8e897c"), Color("#818479"), Color("#8c8c82"), Color("#7c8076"), Color("#9e9481")]:
		var surface := ShaderMaterial.new()
		surface.shader = STONE_SHADER
		surface.set_shader_parameter("stone", tint)
		slabs.append(surface)
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var hillside := _box(_world, Vector3(22.0, 0.12, 12.8), Vector3(0, -0.31, 2.5), stone)
	var soil := ShaderMaterial.new()
	soil.shader = STONE_SHADER
	soil.set_shader_parameter("stone", Color("#7c745c"))
	hillside.material_override = soil
	_box(_world, Vector3(9.9, 0.24, 6.10), Vector3(0, -0.19, 0.09), Color("#48483b"))
	for row in range(9):
		for column in range(12):
			var x: float = (column - 5.5) * 0.78 + (row % 2) * 0.16
			var z: float = (row - 4) * 0.64
			var slab := _box(_world, Vector3(0.764, 0.092, 0.624), Vector3(x, -0.051, z), stone)
			slab.material_override = slabs[rng.randi_range(0, 4)]
			slab.rotation.y = rng.randf_range(-0.014, 0.014)
	_box(_world, Vector3(6.8, 0.18, 0.42), Vector3(0.5, -0.03, -2.97), stone)
	_box(_world, Vector3(6.8, 0.15, 0.25), Vector3(0.50, 0.10, -3.11), stone.lightened(0.12))
	_box(_world, Vector3(7.2, 0.20, 0.36), Vector3(-0.45, -0.29, 3.18), stone)
	_box(_world, Vector3(6.7, 0.16, 0.34), Vector3(-0.45, -0.44, 3.47), stone.darkened(0.12))
	_build_gate(Vector3(-3.81, 0.02, -2.40))
	_build_pine(Vector3(4.62, -0.15, -2.74))
	for position_3d: Vector3 in [Vector3(-4.88, 0, -1.41), Vector3(4.83, 0, -1.79), Vector3(4.61, 0, 2.29),
			Vector3(-5.55, -0.19, 0.74), Vector3(-4.84, -0.23, 3.23), Vector3(5.10, -0.21, 3.32)]:
		var rock := SphereMesh.new()
		rock.radius = 0.52
		rock.height = 0.78
		rock.radial_segments = 7
		rock.rings = 4
		var mound := _part(_world, rock, position_3d + Vector3.UP * 0.09, stone.darkened(0.06))
		mound.material_override = slabs[rng.randi_range(0, 4)]
		mound.scale = Vector3(1.05, 0.71, 0.85)
		for index in range(3):
			var stem := _box(_world, Vector3(0.032, 0.23 + index * 0.08, 0.037), position_3d + Vector3(index * 0.125, 0.15, 0.48), Color("#596444"))
			stem.rotation.z = (index - 1) * 0.33


func _build_pine(at: Vector3) -> void:
	var bark := Color("#4e4639")
	var trunk := _box(_world, Vector3(0.18, 1.9, 0.19), at + Vector3(0, 0.92, 0), bark)
	trunk.rotation.z = -0.18
	var canopy := SphereMesh.new()
	canopy.radius = 0.45
	canopy.height = 0.46
	canopy.radial_segments = 8
	canopy.rings = 4
	for level in range(3):
		var sign_value := 1 if level % 2 == 0 else -1
		var height := 1.14 + level * 0.38
		var branch := _box(_world, Vector3(0.93, 0.08, 0.09), at + Vector3(sign_value * 0.36, height, 0), bark)
		branch.rotation.z = sign_value * 0.26
		for layer in range(3):
			var leaves := _part(_world, canopy, at + Vector3(sign_value * (0.25 + layer * 0.24), height + layer * 0.10, 0.12 - layer * 0.11), Color("#4b6251").lightened(layer * 0.10))
			leaves.scale = Vector3(1.35, 0.55, 1.08)


func _build_gate(at: Vector3) -> void:
	var timber := Color("#543f31")
	var tile := Color("#4f6862")
	for shift in [-0.78, 0.78]:
		_box(_world, Vector3(0.23, 0.13, 0.25), at + Vector3(shift, 0.05, 0), Color("#746f60"))
		_box(_world, Vector3(0.15, 1.35, 0.17), at + Vector3(shift, 0.74, 0), timber)
	_box(_world, Vector3(2.05, 0.16, 0.19), at + Vector3(0, 1.39, 0), timber)
	_box(_world, Vector3(2.23, 0.09, 0.13), at + Vector3(0, 1.79, 0), tile.darkened(0.3))
	for slope in [-1, 1]:
		for column in range(11):
			var roof := _box(_world, Vector3(0.209, 0.093, 0.50), at + Vector3((column - 5) * 0.204, 1.62, slope * 0.22), tile.lightened((column % 3) * 0.048))
			roof.rotation.x = slope * 0.52


func _box(parent: Node3D, dimensions: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	return _part(parent, mesh, at, color)


func _part(parent: Node3D, mesh: Mesh, at: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.93
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node
