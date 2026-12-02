extends "res://scripts/formation_skirmish/wooden_puppet_stage.gd"

const WoodenFormationRules := preload("res://scripts/formation_skirmish/wooden_formation_rules.gd")
const ENTRY_INK := [Color("#abe6d0"), Color("#f0c781")]
const REACH_INK := Color("#ee997b")
const CHARGE_INK := Color("#f2be6d")
const CHARGE_OUTLINE := Color("#413022")
const GATE_BREAK_INK := Color("#f7e5b6")
const COURTYARD_FIGHTER_SCALE := 0.88
const OBSTRUCTION_INK := Color("#d9ded1")
const PINE_GATE := Color("#735037")
const GATE_COLLAPSE_TIME := 0.22
const CHARGE_RECOVERY := 0.14
const WHEEL_RADIUS := 0.15

var show_pine_gate_collapse := false
var show_opening_sweep_area := false
var animate_wheeled_charge := false
var show_charge_tile_feedback := false
var show_charge_trace := false
var show_pine_guard_readout := false
var quiet_courtyard := false
var preview_drag_contact := false
var _drag_comparison: Dictionary
var _entry_routes: Array[Dictionary] = []
var _approach_actions: Array[Dictionary] = []
var _entry_captions := true
var _charge_warning: Dictionary
var _charge_result: Dictionary
var _charge_occupant := -1
var _charge_trace: ImmediateMesh
var _charge_trace_ink: StandardMaterial3D
var _opening_trace: Dictionary
var _dummy_reach: Dictionary
var _south_step: Dictionary
var _entry_paths: Control
var _gate_index := -1
var _gate_debris: Node3D
var _gate_panels: Array[Node3D] = []
var _gate_collapse: Tween


func _add_fighter(index: int) -> void:
	super._add_fighter(index)
	if quiet_courtyard and not _battle.units[index].get("cargo", false):
		_figures[index].scale = Vector3.ONE * COURTYARD_FIGHTER_SCALE


func _build_footing(actor: Node3D, side: Color) -> void:
	if quiet_courtyard:
		_build_thin_footing(actor, side, true)
	else:
		super._build_footing(actor, side)


func show_entry_routes(routes: Array[Dictionary], approach: Array[Dictionary] = [], captions := true) -> void:
	_entry_routes = routes
	_approach_actions = approach
	_entry_captions = captions
	_refresh_path_layer()


func show_south_step(step: Dictionary) -> void:
	_south_step = step
	_strike_layer.queue_redraw()


func show_opening_trace(trace: Dictionary) -> void:
	_opening_trace = trace
	_refresh_path_layer()


func show_dummy_reach(reach: Dictionary) -> void:
	if reach.is_empty() and _dummy_reach.is_empty():
		return
	_dummy_reach = reach
	_show_reach_cells()
	_refresh_path_layer()


func _show_reach_cells() -> void:
	var cells := {}
	if not _dummy_reach.is_empty():
		for cell: Vector2i in _dummy_reach.reachable:
			cells[cell] = REACH_INK
		cells[_dummy_reach.origin] = BLOCK_LIGHT
	_set_ground_action(cells)


func _refresh_path_layer() -> void:
	var visible_path := not _entry_routes.is_empty() or not _opening_trace.is_empty() or not _dummy_reach.is_empty()
	if _entry_paths == null and visible_path:
		_entry_paths = Control.new()
		_entry_paths.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_entry_paths.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_entry_paths.draw.connect(_draw_entry_paths)
		resized.connect(_entry_paths.queue_redraw)
		add_child(_entry_paths)
		move_child(_entry_paths, _tags[0].get_index())
	if _entry_paths != null:
		_entry_paths.visible = visible_path and _drag_comparison.is_empty()
		_entry_paths.queue_redraw()
	_strike_layer.queue_redraw()


func _build_other_fighter(figure: Node3D, index: int, side: Color) -> void:
	if index == 1:
		super._build_other_fighter(figure, index, side)
		return
	var unit: Dictionary = _battle.units[index]
	if unit.get("cargo", false):
		_build_gate_model(figure)
		if show_pine_gate_collapse:
			_gate_index = index
			_build_gate_debris(unit.cell)
		return
	if solid_wooden_figures:
		_build_wooden_puppet(figure, index, unit.id)
		return
	_add_atlas_figure(figure, _wooden_sprites[unit.id], 1.35)


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	super.present(battle, deploying, selected, events)
	if deploying:
		_set_charge_trace({})
	if deploying and not _dummy_reach.is_empty():
		_show_reach_cells()
	if _gate_debris != null:
		_sync_gate_debris(display_health(_gate_index) == 0)


func show_review(frame: Dictionary) -> void:
	super.show_review(frame)
	_set_charge_trace(frame.get("action", {}))
	if _gate_debris != null and not frame.is_empty():
		_sync_gate_debris(display_health(_gate_index) == 0)


func _update_deployment_drag(point: Vector2, threshold := DRAG_THRESHOLD) -> void:
	var previous := _drag_target
	super._update_deployment_drag(point, threshold)
	if not preview_drag_contact or _drag_target == previous:
		return
	if _drag_target == NO_CELL:
		_clear_drag_comparison()
		return
	var arena := _battle as WoodenFormationRules
	var occupant := arena.unit_at(_drag_target)
	if _drag_comparison.is_empty():
		_drag_comparison["current"] = arena.preview_first_ally_damage()
	_drag_comparison["candidate"] = arena.preview_first_ally_damage(_drag_index, _drag_target)
	_drag_comparison["placement"] = "试落" if occupant < 0 else "试换位"
	_refresh_path_layer()


func cancel_deployment_drag() -> void:
	super.cancel_deployment_drag()
	_clear_drag_comparison()


func _clear_drag_comparison() -> void:
	if _drag_comparison.is_empty():
		return
	_drag_comparison.clear()
	_refresh_path_layer()


func _draw_opening(canvas: Control) -> void:
	if _drag_comparison.is_empty():
		super._draw_opening(canvas)


func _draw_drag_comparison(canvas: Control) -> void:
	var candidate: Dictionary = _drag_comparison.candidate
	_draw_field_caption(canvas, Vector2(26, 34), "原阵 · " + _first_ally_damage_text(_drag_comparison.current), OBSTRUCTION_INK)
	_draw_field_caption(canvas, Vector2(26, 63), "%s · %s" % [_drag_comparison.placement, _first_ally_damage_text(candidate)],
		GUARD_INK if candidate.is_empty() else HIT_INK)
	if not candidate.is_empty():
		_draw_deployment_cell(canvas, candidate.to, HIT_INK, 0.25)
		_draw_forecast_arrow(canvas, candidate.from, candidate.to, HIT_INK, false)


func _first_ally_damage_text(event: Dictionary) -> String:
	if event.is_empty():
		return "前 %d 拍无人失血" % WoodenFormationRules.CONTACT_FORECAST_BEATS
	return "第 %d 拍 · %s击中%s · 气血 %d→%d" % [event.beat, _battle.units[event.index].short_name,
		_battle.units[event.target].short_name, event.before_hp, event.after_hp]


func _review_focus_cells(action: Dictionary) -> Array[Vector2i]:
	var cells := super._review_focus_cells(action)
	if action.type == "route_block":
		cells.append_array(action.blocked_cells)
	return cells


func _draw_south_block(canvas: Control, action: Dictionary) -> void:
	_draw_deployment_cell(canvas, action.from, FORM_LIGHT, 0.16)
	var fighter: Dictionary = _review_frame.units[action.index]
	_draw_tile_caption(canvas, action.from, "%s停步" % fighter.short_name, FORM_LIGHT)
	for cell: Vector2i in action.blocked_cells:
		_draw_deployment_cell(canvas, cell, CHARGE_INK, 0.26)
	_draw_field_caption(canvas, Vector2(26, 34), action.label, CHARGE_INK)


func _has_wheeled_charge(event: Dictionary) -> bool:
	return animate_wheeled_charge and _puppet_wheels.has(event.index)


func play_beat(events: Array[Dictionary]) -> bool:
	if not _charge_result.is_empty():
		_charge_result.clear()
		_strike_layer.queue_redraw()
	return super.play_beat(events)


func _process(delta: float) -> void:
	super._process(delta)
	if not show_charge_tile_feedback or _charge_warning.is_empty() or _playback_paused or _holding_impact:
		return
	var occupant := _presented_charge_occupant(_charge_warning.to)
	if occupant != _charge_occupant:
		_charge_occupant = occupant
		_strike_layer.queue_redraw()


func _queue_support(sequence: Tween, event: Dictionary) -> void:
	if event.get("charge") != "miss" or not _has_wheeled_charge(event):
		super._queue_support(sequence, event)
		return
	sequence.tween_callback(_begin_support.bind(event))
	sequence.tween_interval(PUSH_CONTACT)
	sequence.tween_callback(_land_missed_charge.bind(event))
	sequence.tween_interval(0.15)


func _begin_support(event: Dictionary) -> void:
	super._begin_support(event)
	if not event.has("charge"):
		return
	var wheeled := _has_wheeled_charge(event)
	if wheeled and event.charge == "miss":
		_strike(event)
		return
	_clear_charge_warning()
	_record_contact(event)
	var torso := _puppet_torsos.get(event.index) as Node3D
	match str(event.charge):
		"prepare":
			_charge_warning = event.duplicate()
			if _review_frame.is_empty():
				_set_charge_trace(event)
			if show_charge_tile_feedback:
				_charge_result.clear()
				_charge_occupant = _presented_charge_occupant(event.to)
			_face(_actors[event.index], _world_position(event.to) - _world_position(event.from))
			if torso != null:
				var load := _presentation_tween().set_parallel(true)
				load.tween_property(torso, "rotation:x", -0.34 if wheeled else -0.23, 0.18)
				if wheeled:
					load.tween_property(_figures[event.index], "position:z", -0.10, 0.18)
		"miss":
			_strike(event)
			_show_charge_result(event)
		"cancel":
			_show_charge_result(event)
			if torso != null:
				var recover := _presentation_tween().set_parallel(true)
				recover.tween_property(torso, "rotation:x", 0.0, 0.15)
				if wheeled:
					recover.tween_property(_figures[event.index], "position:z", 0.0, 0.15)


func _strike(event: Dictionary) -> void:
	var phase := str(event.get("charge", ""))
	if phase not in ["release", "miss"] or not _has_wheeled_charge(event):
		super._strike(event)
		return
	var index: int = event.index
	var direction := _world_position(event.to) - _world_position(event.from)
	_face(_actors[index], direction)
	var body := _figures[index]
	var torso: Node3D = _puppet_torsos[index]
	var arm: Node3D = _puppet_arms[index]
	# The body rolls into contact while the actor stays anchored to its rules cell.
	var reach := minf(direction.length() * (0.43 if phase == "release" else 0.52), 0.65)
	var rush := _presentation_tween().set_parallel(true)
	rush.tween_property(body, "position:z", reach, PUSH_CONTACT).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	rush.tween_property(torso, "rotation:x", 0.43, PUSH_CONTACT)
	rush.tween_property(arm, "rotation:x", 0.23, PUSH_CONTACT)
	rush.chain().tween_property(body, "position:z", 0.0, CHARGE_RECOVERY).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	rush.parallel().tween_property(torso, "rotation:x", 0.0, CHARGE_RECOVERY)
	rush.parallel().tween_property(arm, "rotation:x", 0.0, CHARGE_RECOVERY)
	for wheel: Node3D in _puppet_wheels[index]:
		var rest := wheel.rotation.x
		var roll := _presentation_tween()
		roll.tween_property(wheel, "rotation:x", rest + reach / WHEEL_RADIUS, PUSH_CONTACT) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		roll.tween_property(wheel, "rotation:x", rest, CHARGE_RECOVERY).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _land_missed_charge(event: Dictionary) -> void:
	_clear_charge_warning()
	_show_charge_result(event)
	_record_contact(event)
	_set_ground_action({event.to: OBSTRUCTION_INK})
	_strike_layer.queue_redraw()


func _begin_staged_attack(attack: Array[Dictionary], windup: bool) -> void:
	if attack[0].get("charge") == "release" and not _has_wheeled_charge(attack[0]):
		_clear_charge_warning()
	super._begin_staged_attack(attack, windup)


func _land_staged_attack(attack: Array[Dictionary]) -> void:
	if attack[0].get("charge") == "release":
		_clear_charge_warning()
		_show_charge_result(attack[0])
	super._land_staged_attack(attack)
	if not _charge_warning.is_empty() and display_health(_charge_warning.index) <= 0:
		_reset_charge_warning()


func _finish_staged_beat() -> void:
	if not _battle.outcome.is_empty():
		_reset_charge_warning()
		_charge_result.clear()
	super._finish_staged_beat()


func _reset_charge_warning() -> void:
	if not _charge_warning.is_empty() and _has_wheeled_charge(_charge_warning):
		var index: int = _charge_warning.index
		_figures[index].position.z = 0.0
		_puppet_torsos[index].rotation.x = 0.0
	_clear_charge_warning()


func _clear_charge_warning() -> void:
	_charge_warning.clear()
	if _review_frame.is_empty():
		_set_charge_trace({})


func _set_charge_trace(cue: Dictionary) -> void:
	if not show_charge_trace:
		return
	if _charge_trace != null:
		_charge_trace.clear_surfaces()
	if cue.get("charge") != "prepare" or cue.from == cue.to:
		return
	if _charge_trace == null:
		_charge_trace = ImmediateMesh.new()
		_charge_trace_ink = _grid_material()
		_charge_trace_ink.render_priority = 1
		var marker := MeshInstance3D.new()
		marker.name = "ChargeTrace"
		marker.mesh = _charge_trace
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(marker)
	var lift := Vector3.UP * 0.046
	var origin := _world_position(cue.from) + lift
	var target := _world_position(cue.to) + lift
	var direction := (target - origin).normalized()
	var across := direction.cross(Vector3.UP)
	_charge_trace.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _charge_trace_ink)
	for corner in range(6):
		var a := (_hex_point(cue.to, corner) + Vector3.UP * 0.018).lerp(target, 0.05)
		var b := (_hex_point(cue.to, (corner + 1) % 6) + Vector3.UP * 0.018).lerp(target, 0.05)
		var inner_a := a.lerp(target, 0.035)
		var inner_b := b.lerp(target, 0.035)
		_grid_strip(_charge_trace, a, b, a.lerp(target, 0.074), b.lerp(target, 0.074), CHARGE_OUTLINE)
		var rim := Vector3.UP * 0.004
		_grid_strip(_charge_trace, inner_a + rim, inner_b + rim,
			a.lerp(target, 0.060) + rim, b.lerp(target, 0.060) + rim, CHARGE_INK)
	for step: float in [0.37, 0.53, 0.69]:
		var tip := origin.lerp(target, step)
		var tail := tip - direction * 0.12
		for side: float in [-1.0, 1.0]:
			var wing := tail + across * 0.11 * side
			_ground_arrow_stroke(_charge_trace, wing, tip, 0.038, CHARGE_OUTLINE)
			var top := Vector3.UP * 0.005
			_ground_arrow_stroke(_charge_trace, wing + top, tip + top, 0.022, CHARGE_INK)
	_charge_trace.surface_end()


func _draw_support(canvas: Control) -> void:
	if not _support_cue.has("charge"):
		super._draw_support(canvas)
	elif not show_charge_tile_feedback and _support_cue.charge != "prepare" and not (
			_support_cue.charge == "miss" and _has_wheeled_charge(_support_cue) and not _charge_warning.is_empty()):
		_draw_charge_cue(canvas, _support_cue, OBSTRUCTION_INK)


func _draw_review(canvas: Control) -> void:
	var act: Dictionary = _review_frame.action
	if act.get("type") == "route_block":
		_draw_south_block(canvas, act)
	elif show_charge_tile_feedback and act.has("charge"):
		if act.get("type") == "hit":
			super._draw_review(canvas)
		_draw_charge_tile(canvas, act, _presented_charge_occupant(act.to))
	elif act.get("type") == "hold" and act.has("charge"):
		_draw_charge_cue(canvas, act, CHARGE_INK if act.charge == "prepare" else OBSTRUCTION_INK)
	else:
		super._draw_review(canvas)
	if show_pine_guard_readout and act.get("guard_label") == "守势" and act.get("guarded", 0) > 0:
		_draw_tile_caption(canvas, act.to, "守势挡 %d" % act.guarded, GUARD_INK, true)


func _draw_charge_cue(canvas: Control, cue: Dictionary, ink: Color, y := 34.0, show_caption := true) -> void:
	_draw_deployment_cell(canvas, cue.to, ink, 0.24)
	_draw_forecast_arrow(canvas, cue.from, cue.to, ink, true, -5.0)
	if show_caption:
		_draw_field_caption(canvas, Vector2(26, y), "%s · %s" % [_battle.units[cue.index].short_name, cue.label], ink)


func _show_charge_result(event: Dictionary) -> void:
	if show_charge_tile_feedback and _review_frame.is_empty():
		_charge_result = event.duplicate()


func _presented_charge_occupant(cell: Vector2i) -> int:
	var rim := cell_polygon(cell)
	var height := _hex_point(cell, 0).y
	for index in _actors.size():
		if display_health(index) <= 0:
			continue
		var ground := _actors[index].position
		ground.y = height
		if Geometry2D.is_point_in_polygon(_camera.unproject_position(ground), rim):
			return index
	return -1


func _charge_tile_caption(cue: Dictionary, occupant: int) -> String:
	match str(cue.charge):
		"prepare":
			return "锁格 · 已空" if occupant < 0 else "锁格 · %s在内" % _battle.units[occupant].short_name
		"release":
			return "撞中 · " + str(_battle.units[cue.target].short_name)
		"cancel":
			return "冲势被截"
	return "冲空"


func _draw_charge_tile(canvas: Control, cue: Dictionary, occupant: int = -1) -> void:
	var pending: bool = cue.charge == "prepare"
	var ink := CHARGE_INK if pending else (HIT_INK if cue.charge == "release" else OBSTRUCTION_INK)
	if pending and show_charge_trace:
		_draw_tile_caption(canvas, cue.to, _charge_tile_caption(cue, occupant), ink)
		return
	if quiet_courtyard:
		if cue.charge != "release":
			var rim := cell_polygon(cue.to)
			rim.append(rim[0])
			canvas.draw_polyline(rim, Color("#372a21"), 5.0, true)
			canvas.draw_polyline(rim, ink, 2.6, true)
	else:
		_draw_deployment_cell(canvas, cue.to, ink, 0.24 if pending else 0.12)
	if pending:
		_draw_forecast_arrow(canvas, cue.from, cue.to, ink, true, -5.0)
	_draw_tile_caption(canvas, cue.to, _charge_tile_caption(cue, occupant), ink)


func _play_hit_reaction(hit: Dictionary, remaining: int) -> void:
	if _gate_debris == null or hit.target != _gate_index or remaining > 0 or hit.damage <= 0:
		super._play_hit_reaction(hit, remaining)
		return
	_actors[_gate_index].hide()
	_pose_gate_debris(0.0)
	_gate_debris.show()
	_gate_collapse = _presentation_tween()
	_gate_collapse.tween_method(_pose_gate_debris, 0.0, 1.0, GATE_COLLAPSE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _sync_gate_debris(broken: bool) -> void:
	if _gate_collapse != null and _gate_collapse.is_valid():
		_gate_collapse.kill()
	_gate_debris.visible = broken
	_pose_gate_debris(1.0 if broken else 0.0)


func _draw_gate_break(canvas: Control) -> void:
	if quiet_courtyard and _live_battle and _attack_landed and _mark_time > 0.0:
		for hit: Dictionary in _strike_marks:
			if hit.target == _gate_index and hit.damage > 0 and display_health(_gate_index) == 0:
				_draw_tile_caption(canvas, hit.to, "木栅已破", GATE_BREAK_INK, true)
				break


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	_draw_gate_break(canvas)
	if show_charge_tile_feedback and _live_battle and _review_frame.is_empty():
		if not _charge_warning.is_empty():
			_draw_charge_tile(canvas, _charge_warning, _charge_occupant)
		elif not _charge_result.is_empty():
			_draw_charge_tile(canvas, _charge_result)
	elif not _charge_warning.is_empty() and _review_frame.is_empty():
		var supports := _mark_time > 0.0 and not _support_cue.is_empty() and not _support_cue.has("charge")
		var strike_caption := animate_wheeled_charge and not _strike_marks.is_empty()
		var launching: bool = animate_wheeled_charge and (_support_cue.get("charge") == "miss" \
			or (strike_caption and _strike_marks[0].get("charge") == "release"))
		_draw_charge_cue(canvas, _charge_warning, CHARGE_INK, 63.0 if supports or strike_caption else 34.0, not launching)
	var arena := _battle as WoodenFormationRules
	if use_mountain_court and (_deploying or not show_ground_actions):
		_draw_cargo_rim(canvas, arena.gate)
	if not _deploying:
		return
	if not _drag_comparison.is_empty():
		_draw_drag_comparison(canvas)
		return
	if not _south_step.is_empty():
		_draw_deployment_cell(canvas, _south_step.from, OBSTRUCTION_INK, 0.12)
		_draw_tile_caption(canvas, _south_step.from, "原落点", OBSTRUCTION_INK)
		_draw_deployment_cell(canvas, _south_step.to, CHARGE_INK, 0.22)
		_draw_tile_caption(canvas, _south_step.to, "试摆落点", CHARGE_INK)
	if not _dummy_reach.is_empty():
		var profile := "%s · %s · %d 格 · 伤害 %d" % [
			_dummy_reach.name, _dummy_reach.attack, _dummy_reach.reach, _dummy_reach.power]
		if _dummy_reach.advances:
			profile += " · 会靠近弟子"
		_draw_field_caption(canvas, Vector2(26, 34), profile, REACH_INK)
		var obstructions := PackedStringArray()
		for block: Dictionary in _dummy_reach.blocked.values():
			if block.name not in obstructions:
				obstructions.append(block.name)
		if not obstructions.is_empty():
			_draw_field_caption(canvas, Vector2(26, 63), "遮挡 · " + "、".join(obstructions), OBSTRUCTION_INK)
		return
	var ordered := arena.opening_target_unit()
	if not ordered.is_empty():
		_draw_deployment_cell(canvas, ordered.cell, SWEEP_INK, 0.16)
	if not _opening_trace.is_empty():
		var received: Dictionary = _opening_trace.first_received
		if not received.is_empty():
			var name_text: String = arena.units[received.index].short_name
			_draw_field_caption(canvas, Vector2(26, 34), "第 %d 拍 · %s击中砚秋 %d 点" % [received.beat, name_text, received.damage], HIT_INK)
		var sweep := _opening_sweep_cells()
		if not sweep.is_empty():
			_draw_field_caption(canvas, Vector2(26, 34 if received.is_empty() else 63),
				"斜影首击 · 扫中 %d 具" % sweep.size(), SWEEP_INK)
		return
	if not _entry_routes.is_empty():
		_draw_entry_captions(canvas)
		return
	var cell := Vector2i(arena.gate.cell.x, arena.board_size.y - 1)
	var center := _camera.unproject_position(_world_position(cell))
	var baseline := center + Vector2(-16, 6)
	if readable_grid:
		var route := Color("#e5d59c")
		_draw_forecast_arrow(canvas, cell + Vector2i.LEFT, cell + Vector2i.RIGHT, route, true)
		var width := get_theme_default_font().get_string_size("南路", HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		_draw_field_caption(canvas, center + Vector2(-width * 0.5, 35), "南路", route)
		return
	if use_mountain_court:
		var across := (_project_cell(cell + Vector2i.RIGHT) - center).normalized()
		var tip := center + across * 30.0
		var wing := across.orthogonal() * 6.0
		var route := Color("#a9dfc9")
		canvas.draw_line(center - across * 32.0, tip, Color("#293f35"), 6.0, true)
		canvas.draw_dashed_line(center - across * 32.0, tip, route, 3.0, 7.0, true, true)
		canvas.draw_polyline(PackedVector2Array([tip - across * 9.0 + wing, tip, tip - across * 9.0 - wing]), route, 2.6, true)
		baseline.y += 22.0
	var font := get_theme_default_font()
	canvas.draw_string_outline(font, baseline, "南路", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color("#26372e"))
	canvas.draw_string(font, baseline, "南路", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#e5f3dd"))


func _draw_entry_paths() -> void:
	if not _dummy_reach.is_empty():
		_draw_reach_obstructions()
		return
	for index in _entry_routes.size():
		var ink: Color = ENTRY_INK[index]
		var lane_shift := -4.0 if index == 0 else 4.0
		for action: Dictionary in _entry_routes[index].steps:
			_draw_forecast_arrow(_entry_paths, action.from, action.to, ink, action.type == "move", lane_shift)
	for action: Dictionary in _approach_actions:
		var ink := _approach_ink(action)
		var moving: bool = action.type == "move"
		var lane := -12.0 if action.get("charge") == "prepare" else 9.0
		if not moving:
			_draw_deployment_cell(_entry_paths, action.to, ink, 0.20)
		_draw_forecast_arrow(_entry_paths, action.from, action.to, ink, moving or action.type == "hold", lane)
		var start := _project_cell(action.from, 0.12)
		var end := _project_cell(action.to, 0.12)
		var mark := start.lerp(end, 0.49) + (end - start).normalized().orthogonal() * lane
		_entry_paths.draw_circle(mark, 10.0, Color("#382b23"))
		_entry_paths.draw_arc(mark, 10.0, 0.0, TAU, 20, ink, 1.8, true)
		var font := get_theme_default_font()
		var number := str(action.beat)
		var width := font.get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		_entry_paths.draw_string(font, mark + Vector2(-width * 0.5, 5.0), number, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ink)
	if _opening_trace.is_empty():
		return
	for cell: Vector2i in _opening_sweep_cells():
		_draw_deployment_cell(_entry_paths, cell, SWEEP_INK, 0.18)
	for action: Dictionary in _opening_trace.actions:
		if action.type == "move":
			_draw_forecast_arrow(_entry_paths, action.from, action.to, FORM_LIGHT, true)
		else:
			var ink := BLOCK_LIGHT if action.target == _opening_trace.gate_index else SWEEP_INK
			_draw_forecast_arrow(_entry_paths, action.from, action.to, ink, false, 4.0)
	var received: Dictionary = _opening_trace.first_received
	if not received.is_empty():
		_draw_deployment_cell(_entry_paths, received.to, HIT_INK, 0.19)
		_draw_forecast_arrow(_entry_paths, received.from, received.to, HIT_INK, false, -5.0)
	for step: Dictionary in _opening_trace.cover_steps:
		_draw_forecast_arrow(_entry_paths, step.from, step.to, GUARD_INK, true, 6.0)
	var covered: Dictionary = _opening_trace.covered
	if not covered.is_empty():
		_draw_cover_contact(_entry_paths, covered.cover.cell, covered.to, GUARD_INK)


func _draw_reach_obstructions() -> void:
	var marked := {}
	for block: Dictionary in _dummy_reach.blocked.values():
		var cell: Vector2i = block.cell
		if marked.has(cell):
			continue
		marked[cell] = true
		_draw_forecast_arrow(_entry_paths, _dummy_reach.origin, cell, OBSTRUCTION_INK, true)
		var point := _project_cell(cell, 0.17)
		_entry_paths.draw_circle(point, 8.0, Color("#333630"))
		for direction: Vector2 in [Vector2(4, 4), Vector2(4, -4)]:
			_entry_paths.draw_line(point - direction, point + direction, OBSTRUCTION_INK, 2.0, true)


func _opening_sweep_cells() -> Array:
	if not show_opening_sweep_area or _opening_trace.actions.is_empty():
		return []
	return _opening_trace.actions.back().get("sweep_cells", [])


func _draw_entry_captions(canvas: Control) -> void:
	if not _entry_captions:
		return
	for index in _entry_routes.size():
		var route := _entry_routes[index]
		var cue := "前三拍未入阵"
		match route.landmark:
			"gate":
				cue = "第 %d 拍击栅" % route.beat
			"south":
				cue = "第 %d 拍从南路入阵" % route.beat
			"entry":
				cue = "第 %d 拍入阵" % route.beat
		_draw_field_caption(canvas, Vector2(26, 34 + index * 29), "%s · %s" % [_battle.units[index].short_name, cue], ENTRY_INK[index])
	for index in _approach_actions.size():
		var action := _approach_actions[index]
		var cue := "移步"
		if action.type == "hit":
			cue = "击中%s %d 点" % [_battle.units[action.target].short_name, action.damage]
		elif action.type == "hold":
			cue = "蓄势" if action.charge == "prepare" else action.label
		var line := "%s · 第 %d 拍%s" % [_battle.units[action.index].short_name, action.beat, cue]
		_draw_field_caption(canvas, Vector2(26, 34 + (_entry_routes.size() + index) * 29), line, _approach_ink(action))


func _approach_ink(action: Dictionary) -> Color:
	if action.type != "hold":
		return HIT_INK
	return CHARGE_INK if action.charge == "prepare" else OBSTRUCTION_INK


func _build_mountain_obstacles(_stone_mesh: Mesh, granite: Material) -> void:
	var coping := _terrain_material(Color("#929184"), 0.62)
	for cell: Vector2i in _battle.obstacles:
		var wall := Node3D.new()
		wall.name = "BlockedWall_%d_%d" % [cell.x, cell.y]
		wall.position = _world_position(cell)
		wall.rotation.y = 0.37 if cell.y % 2 == 0 else -0.37
		_world.add_child(wall)
		var footing := _box(wall, Vector3(0.56, 0.11, 0.98), Vector3.UP * 0.045, STONE)
		footing.material_override = granite
		for course in range(2):
			for piece in range(3):
				var block := _box(wall, Vector3(0.42 - course * 0.03, 0.175, 0.30),
					Vector3(0.02 * course, 0.18 + course * 0.17, (piece - 1) * 0.31), STONE)
				block.material_override = granite
		var cap := _box(wall, Vector3(0.49, 0.085, 0.96), Vector3.UP * 0.46, STONE)
		cap.material_override = coping


func _build_gate_model(figure: Node3D) -> void:
	var pine := PINE_GATE
	if use_mountain_court:
		var fence := Node3D.new()
		fence.name = "PineGate"
		fence.rotation.y = PI * 0.5
		figure.add_child(fence)
		for z: float in [-0.42, 0.42]:
			_box(fence, Vector3(0.17, 0.11, 0.17), Vector3(0, 0.055, z), STONE)
			_box(fence, Vector3(0.16, 0.91, 0.19), Vector3(0, 0.48, z), pine.darkened(0.13))
		for z: float in [-0.25, 0.0, 0.25]:
			var picket := _box(fence, Vector3(0.12, 0.72, 0.14), Vector3(0, 0.39, z), pine)
			picket.rotation.x = z * 0.15
		for y: float in [0.23, 0.58]:
			_box(fence, Vector3(0.17, 0.09, 0.88), Vector3(-0.075, y, 0), pine.lightened(0.22))
		return
	for z: float in [-0.33, -0.12, 0.12, 0.33]:
		_box(figure, Vector3(0.19, 0.80, 0.14), Vector3(0, 0.39, z), pine)
	for y: float in [0.22, 0.57]:
		_box(figure, Vector3(0.27, 0.10, 0.85), Vector3(0, y, 0), pine.lightened(0.23))


func _build_gate_debris(cell: Vector2i) -> void:
	_gate_debris = Node3D.new()
	_gate_debris.name = "PineGateDebris"
	_gate_debris.position = _world_position(cell)
	_gate_debris.hide()
	_world.add_child(_gate_debris)
	for side: float in [-1.0, 1.0]:
		var panel := Node3D.new()
		_gate_debris.add_child(panel)
		_gate_panels.append(panel)
		_box(panel, Vector3(0.16, 0.78, 0.18), Vector3(0, 0.04, side * 0.18), PINE_GATE.darkened(0.12))
		_box(panel, Vector3(0.12, 0.65, 0.13), Vector3(0, -0.045, side * 0.02), PINE_GATE)
		for y: float in [-0.19, 0.16]:
			_box(panel, Vector3(0.13, 0.083, 0.40), Vector3(-0.053, y, -side * 0.045), PINE_GATE.lightened(0.20))
			var break_face := _box(panel, Vector3(0.12, 0.067, 0.025), Vector3(-0.055, y, -side * 0.243), Color("#b38b60"))
			break_face.rotation.x = side * 0.18
		_box(_gate_debris, Vector3(0.17, 0.075, 0.17), Vector3(0, 0.0375, side * 0.42), STONE)


func _pose_gate_debris(progress: float) -> void:
	for index in _gate_panels.size():
		var side := -1.0 if index == 0 else 1.0
		var panel := _gate_panels[index]
		var upright := Vector3(0, 0.42, side * 0.225)
		var fallen := Vector3(side * 0.26, 0.13, side * 0.48)
		panel.position = upright.lerp(fallen, progress) + Vector3.UP * (sin(progress * PI) * 0.13)
		panel.rotation = Vector3(0, side * 0.11, -side * 1.50) * progress
