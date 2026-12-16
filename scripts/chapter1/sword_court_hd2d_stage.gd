extends "res://scripts/formation_skirmish/sword_court_clay_stage.gd"

## Gold-Standard HD-2D 后山问剑坪 1v1 Duel Stage (剑坪试招 / 与听岚切磋)

signal weather_changed(preset_id: String, weather_label: String)
signal camera_view_changed(yaw_deg: float, pitch_deg: float, zoom_ratio: float, is_custom: bool)
signal live_combat_move_cast(actor_index: int, form_id: String, form_label: String)

const Director := preload("res://scripts/chapter1/hd2d_battle_director.gd")

var use_hd2d_standees := true
var _director: Director


func _ensure_director() -> Director:
	if _director == null:
		_director = Director.new()
		_director.name = "Hd2dBattleDirector"
		_director.bind_stage(self, "sword_terrace", "human", "问剑坪试招")
		add_child(_director)
		_director.weather_changed.connect(func(pid: String, lbl: String) -> void: weather_changed.emit(pid, lbl))
		_director.camera_view_changed.connect(func(y: float, p: float, z: float, c: bool) -> void: camera_view_changed.emit(y, p, z, c))
		_director.live_combat_move_cast.connect(func(i: int, fid: String, fl: String) -> void: live_combat_move_cast.emit(i, fid, fl))
	return _director


func _ready() -> void:
	_ensure_director()
	super._ready()
	_director.setup(self, "sword_terrace", "human", "问剑坪试招")


func _add_fighter(index: int) -> void:
	super._add_fighter(index)
	_ensure_director().register_fighter(index)


func _rebuild_grid() -> void:
	super._rebuild_grid()
	if _director != null and _director.use_hd2d_standees and _grid != null:
		_grid.visible = false


func set_battle_audio_enabled(enabled: bool) -> void:
	super.set_battle_audio_enabled(enabled)
	if _director != null:
		_director.set_battle_audio_enabled(enabled)


func cycle_courtyard_weather() -> String:
	return _director.cycle_courtyard_weather() if _director != null else "辰时·晨光"


func set_courtyard_weather(preset_id: String) -> String:
	return _director.set_courtyard_weather(preset_id) if _director != null else "辰时·晨光"


func current_weather_preset() -> String:
	return _director.current_weather_preset() if _director != null else "morning_clear"


func set_hd2d_mode(enabled: bool) -> void:
	use_hd2d_standees = enabled
	if _director != null:
		_director.set_hd2d_mode(enabled)


func reset_camera_view(instant := false) -> void:
	if _director != null:
		_director.reset_camera_view(instant)


func orbit_camera(yaw_delta_rad: float, pitch_delta_rad: float, instant := false) -> void:
	if _director != null:
		_director.orbit_camera(yaw_delta_rad, pitch_delta_rad, instant)


func pan_camera_world(world_xz_delta: Vector2, instant := false) -> void:
	if _director != null:
		_director.pan_camera_world(world_xz_delta, instant)


func zoom_camera(step_factor: float, anchor_screen := Vector2(-1.0, -1.0), instant := false) -> void:
	if _director != null:
		_director.zoom_camera(step_factor, anchor_screen, instant)


func get_camera_rig_state() -> Dictionary:
	return _director.get_camera_rig_state() if _director != null else {}


func is_camera_view_modified() -> bool:
	return _director.is_camera_view_modified() if _director != null else false


func trigger_camera_punch(impact_dir: Vector3, strength := 0.09, zoom_delta := -0.15, duration := 0.28) -> void:
	if _director != null:
		_director.trigger_camera_punch(impact_dir, strength, zoom_delta, duration)


func _fit_camera() -> void:
	super._fit_camera()
	if _director != null:
		_director.on_fit_camera()


func show_duel_arrival(active: bool) -> void:
	super.show_duel_arrival(active)
	if _director != null:
		_director.sync_cutscene_visibility()


func show_duel_closing(active: bool, animate := false) -> void:
	super.show_duel_closing(active, animate)
	if _director != null:
		_director.sync_cutscene_visibility()


func set_live_battle(active: bool, deployment_pose: Dictionary = {}) -> void:
	super.set_live_battle(active, deployment_pose)
	if _director != null:
		_director.on_set_live_battle(active)


func _face(actor: Node3D, direction: Vector3) -> void:
	super._face(actor, direction)
	if _director != null:
		_director.on_face(actor, direction)


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	super.present(battle, deploying, selected, events)
	if _director != null:
		_director.on_present(battle, deploying, selected, events)


func _has_grounded_step(index: int) -> bool:
	if _director != null and _director.has_standee(index):
		return true
	return super._has_grounded_step(index)


func _animate_step(index: int, duration: float, pace: Tween, lead: float, destination: Vector3) -> void:
	if _director != null and _director.on_animate_step(index, duration, pace, lead, destination):
		return
	super._animate_step(index, duration, pace, lead, destination)


func _brace_for_attack(lead: Dictionary) -> void:
	if _director != null and _director.on_brace_for_attack(lead, EXCHANGE_WINDUP, _presentation_tween()):
		return
	super._brace_for_attack(lead)


func _strike(event: Dictionary) -> void:
	if _director != null and _director.on_strike(event, PUSH_CONTACT, _presentation_tween()):
		return
	super._strike(event)


func _begin_support(event: Dictionary) -> void:
	super._begin_support(event)
	if _director != null:
		_director.on_support(event)


func _play_hit_reaction(hit: Dictionary, remaining: int) -> void:
	if _director != null and _director.on_play_hit_reaction(hit, remaining, _push_travel_time(hit), Callable(self, "_presentation_tween")):
		return
	super._play_hit_reaction(hit, remaining)


func _finish_staged_beat() -> void:
	super._finish_staged_beat()
	if _director != null:
		_director.on_finish_beat()


func _basic_attack_origin(hit: Dictionary) -> Vector2:
	if _director != null and _director.has_standee(int(hit.get("index", -1))):
		return _project_cell(hit.from, 0.90)
	return super._basic_attack_origin(hit)


func _draw_jiang_blade(canvas: Control, elapsed: float, effect: String) -> void:
	if use_hd2d_standees:
		return
	super._draw_jiang_blade(canvas, elapsed, effect)


func _sample_blade_trail(at_contact := false) -> void:
	if use_hd2d_standees:
		return
	super._sample_blade_trail(at_contact)


func _update_tags() -> void:
	super._update_tags()
	if _director != null:
		_director.update_tags_layout()


func _process(delta: float) -> void:
	super._process(delta)
	if _director != null:
		_director.process_frame(delta)


func _input(event: InputEvent) -> void:
	if _director != null:
		_director.handle_key_input(event)


func _gui_input(event: InputEvent) -> void:
	if _director != null and _director.handle_gui_input(event):
		return
	super._gui_input(event)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _director != null:
		_director.on_mouse_exit()


func _draw_stage(canvas: Control) -> void:
	super._draw_stage(canvas)
	if _director != null:
		_director.draw_overlay(canvas)
