extends "res://scripts/formation_skirmish/formation_skirmish_stage.gd"

const TINGLAN := preload("res://assets/art/tinglan/back-mountain.webp")
const TinglanFighter := preload("res://scripts/formation_skirmish/tinglan_fighter.gd")
const MedicineBasket := preload("res://scripts/formation_skirmish/medicine_basket.gd")
const WOODEN_SPRITES := "res://assets/art/back_mountain_battle/token-source.json"
const TIMBER := Color("#594c38")
const STONE := Color("#73746b")
const PAVING := ["#8d7c65", "#998971", "#818472", "#9d8972"]
const RETREAT_SECONDS_PER_HEX := 0.24
const CLOSING_SECONDS := 0.96

var use_mountain_court := false
var court_surroundings := false
var use_tinglan_model := false
var planted_companion_steps := false
var show_basket_contact := false
var solid_basket := false
var duel_contact_staging := false
var show_jiang_guard := false
var tinglan_duel_recoil := false
var closing_courtesy := false
var show_live_exchange_card := false
var _tinglan: TinglanFighter
var _basket_contact: Dictionary
var _jiang_review_guard := false
var _basket_model: MedicineBasket
var _basket_model_index := -1
var _landing_forecast: Dictionary[Vector2i, Dictionary] = {}
var _retry_landing := NO_CELL
var _duel_arrival_active := false
var _closing_active := false
var _closing_progress := 0.0
var _closing_motion: Tween
var _closing_facings := PackedFloat32Array()


func _build_other_fighter(figure: Node3D, _index: int, _side: Color) -> void:
	if use_tinglan_model:
		_tinglan = TinglanFighter.new()
		_tinglan.name = "TinglanFighter"
		figure.set_meta("tag_height", 1.52)
		figure.add_child(_tinglan)
		return
	_add_figure_sprite(figure, TINGLAN, 1.45)


func _play_step(index: int, cell: Vector2i, duration: float) -> void:
	super._play_step(index, cell, duration)
	if index == 1 and _tinglan != null and not grounded_steps:
		_tinglan.walk(duration, _presentation_tween())


func _has_grounded_step(index: int) -> bool:
	return super._has_grounded_step(index) or (grounded_steps and index == 1 and _tinglan != null)


func _animate_step(index: int, duration: float, pace: Tween, lead: float, destination: Vector3) -> void:
	if grounded_steps and index == 1 and _tinglan != null:
		if planted_companion_steps:
			var stride := _tinglan.to_local(_world.to_global(destination)).z * 0.5
			_tinglan.step_planted(duration, pace, stride, int(lead > 0.0))
		else:
			_tinglan.step(duration, pace, -lead)
	else:
		super._animate_step(index, duration, pace, lead, destination)


func _strike(event: Dictionary) -> void:
	super._strike(event)
	if event.index == 1 and _tinglan != null:
		_tinglan.strike(PUSH_CONTACT, event.get("basic_attack", {}).get("effect") == "line", _presentation_tween())


func _begin_staged_attack(attack: Array[Dictionary], windup: bool) -> void:
	var lead := attack[0]
	if show_basket_contact and _battle.units[lead.target].id == "basket":
		_basket_contact = {"hit": lead, "before": display_health(lead.target),
			"landed": false, "guard_cell": NO_CELL}
	elif focus_exchange_nameplates:
		_basket_contact.clear()
	if _jiang_guards(lead):
		_face(_actors[0], _world_position(lead.from) - _world_position(lead.to))
		_jiang_motion.raise_guard(_presentation_tween(), PUSH_CONTACT + (EXCHANGE_WINDUP if windup else 0.0))
	super._begin_staged_attack(attack, windup)
	for hit: Dictionary in attack:
		if _tinglan_covers(hit):
			_face_guard_threat(hit.from)
			_tinglan.raise_guard(PUSH_CONTACT, _presentation_tween())
			break


func _land_staged_attack(attack: Array[Dictionary]) -> void:
	if not _basket_contact.is_empty() and _battle.units[attack[0].target].id == "basket":
		_basket_contact.landed = true
		_basket_contact.guard_cell = _basket_guard_cell(attack[0])
	for hit: Dictionary in attack:
		if _tinglan_covers(hit):
			_tinglan.receive_guard_contact(_presentation_tween())
			break
	super._land_staged_attack(attack)


func _begin_support(event: Dictionary) -> void:
	if focus_exchange_nameplates:
		_basket_contact.clear()
	if _basket_model != null and event.type == "repair" and event.target == _basket_model_index:
		_set_basket_durability(display_health(_basket_model_index) + int(event.amount))
	super._begin_support(event)


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	super.present(battle, deploying, selected, events)
	if _basket_model != null:
		_set_basket_durability(display_health(_basket_model_index))


func _finish_staged_beat() -> void:
	if _basket_model != null:
		_set_basket_durability(int(_battle.units[_basket_model_index].hp))
	super._finish_staged_beat()


func _unit_model_visible(index: int, health: int) -> bool:
	return index == _basket_model_index or super._unit_model_visible(index, health) or _keep_defeated_fighter(index)


func _keep_defeated_fighter(index: int) -> bool:
	return (closing_courtesy and index < 2 and _review_frame.is_empty() and not _battle.outcome.is_empty()
		and (_live_battle or _closing_active))


func show_duel_closing(active: bool, animate := false) -> void:
	if active == _closing_active:
		return
	if _closing_motion != null and _closing_motion.is_valid():
		_closing_motion.kill()
	_closing_active = active
	_grid.visible = not active
	for actor: Node3D in _actors:
		var footing := actor.get_node_or_null("BattleFooting") as Node3D
		if footing != null:
			footing.visible = not active
	if active:
		_stop_presentation_tweens()
		_closing_facings.clear()
		for index in _actors.size():
			var actor := _actors[index]
			actor.show()
			_figures[index].position = Vector3.ZERO
			_figures[index].rotation = Vector3.ZERO
			_closing_facings.append(actor.rotation.y)
		_pose_jiang()
		if _jiang_motion != null:
			_jiang_motion.prepare_closing_pose()
		_tinglan.reset_guard()
		_advance_duel_closing(0.0 if animate else 1.0)
		if animate:
			_closing_motion = create_tween()
			_closing_motion.tween_method(_advance_duel_closing, 0.0, 1.0, CLOSING_SECONDS)
	else:
		_pose_jiang()
		_tinglan.show_closing_pose(0.0, 0.0)
		_fit_camera()
	_strike_layer.queue_redraw()


func _advance_duel_closing(progress: float) -> void:
	_closing_progress = progress
	var turn := smoothstep(0.0, 0.40, progress)
	var lower := smoothstep(0.05, 0.46, progress)
	var bow := smoothstep(0.30, 0.57, progress) * (1.0 - smoothstep(0.67, 1.0, progress))
	for index in 2:
		var actor := _actors[index]
		var direction := _actors[1 - index].position - actor.position
		actor.rotation.y = lerp_angle(_closing_facings[index], atan2(direction.x, direction.z), turn)
	var jiang_bow := bow * (0.40 if _battle.units[0].hp == 0 else 0.30)
	var tinglan_bow := bow * (0.40 if _battle.units[1].hp == 0 else 0.30)
	if _jiang_motion != null:
		_jiang_motion.show_closing_pose(lower, jiang_bow, _actors[0].global_basis.x)
	_tinglan.show_closing_pose(lower, tinglan_bow)
	_fit_camera()
	_update_tags()
	_strike_layer.queue_redraw()


func _fit_camera() -> void:
	super._fit_camera()
	if not _closing_active:
		return
	var viewport_size := Vector2(_viewport.size)
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var bounds := Rect2(_camera_plane(_actors[0].position), Vector2.ZERO)
	for actor: Node3D in _actors:
		bounds = bounds.expand(_camera_plane(actor.position))
		bounds = bounds.expand(_camera_plane(actor.position + Vector3.UP * 1.72))
	if _retry_landing != NO_CELL:
		for corner in 6:
			bounds = bounds.expand(_camera_plane(_hex_point(_retry_landing, corner)))
	var wide_size := _camera.size
	var wide_position := _camera.position
	var units_per_pixel := maxf(bounds.size.x / (viewport_size.x * 0.66), bounds.size.y / (viewport_size.y * 0.48))
	var close_size := clampf(units_per_pixel * viewport_size.y, wide_size * 0.62, wide_size)
	var offset := Vector2(-0.06, -0.045) * close_size
	_center_camera(bounds.get_center() + offset)
	var blend := smoothstep(0.0, 0.82, _closing_progress)
	_camera.size = lerpf(wide_size, close_size, blend)
	_camera.position = wide_position.lerp(_camera.position, blend)


func _update_tags() -> void:
	if not _closing_active and not _duel_arrival_active:
		super._update_tags()
		return
	for tag: Label in _tags:
		tag.hide()
	for bar: ProgressBar in _health_bars:
		bar.hide()


func show_duel_arrival(active: bool) -> void:
	_duel_arrival_active = active
	_grid.visible = not active
	mouse_filter = Control.MOUSE_FILTER_IGNORE if active else Control.MOUSE_FILTER_STOP
	for actor in _actors:
		var footing := actor.get_node_or_null("BattleFooting") as Node3D
		if footing != null:
			footing.visible = not active
	_sync_deployment_focus()
	_update_tags()
	_strike_layer.queue_redraw()


func _play_hit_reaction(hit: Dictionary, remaining: int) -> void:
	if remaining > 0 and _uses_tinglan_recoil(hit):
		var shove: Dictionary = hit.push
		var actor := _actors[1]
		var origin := actor.position
		var landing := _world_position(shove.landing)
		_face(actor, origin - landing)
		var steps := int(shove.steps) * 2
		var stride := origin.distance_to(landing) / (steps * _tinglan.global_basis.z.length())
		var cell: Vector2i = hit.to
		var lead := (cell.x + cell.y) % 2
		var duration := _push_travel_time(hit)
		var recoil := _presentation_tween().set_parallel(true)
		_tinglan.show_recoil(0.0, steps, stride, lead)
		recoil.tween_property(actor, "position", landing, duration)
		recoil.tween_method(_tinglan.show_recoil.bind(steps, stride, lead), 0.0, 1.0, duration)
		return
	if _jiang_guards(hit):
		_jiang_motion.receive_guard_contact(_figures[0], _presentation_tween())
		if remaining > 0 and int(hit.get("push", {}).get("steps", 0)) == 0:
			return
	if hit.target != _basket_model_index:
		super._play_hit_reaction(hit, remaining)
	elif int(hit.damage) > 0:
		var actor := _actors[_basket_model_index]
		var vector := _world_position(hit.to) - _world_position(hit.from)
		var direction := actor.basis.inverse() * vector.normalized()
		_basket_model.react_to_contact(remaining, int(_battle.units[_basket_model_index].max_hp),
			direction, _presentation_tween())


func _uses_tinglan_recoil(hit: Dictionary) -> bool:
	return tinglan_duel_recoil and _tinglan != null and hit.get("target", -1) == 1 \
		and int(hit.get("push", {}).get("steps", 0)) > 0


func _push_travel_time(hit: Dictionary) -> float:
	if _uses_tinglan_recoil(hit):
		return maxf(PUSH_TRAVEL, int(hit.push.steps) * RETREAT_SECONDS_PER_HEX)
	return super._push_travel_time(hit)


func _set_basket_durability(points: int) -> void:
	_basket_model.set_durability(points, int(_battle.units[_basket_model_index].max_hp))


func _jiang_guards(hit: Dictionary) -> bool:
	return (show_jiang_guard and _jiang_motion != null and hit.get("target", -1) == 0
		and hit.get("guard_label", "") == "守势" and int(hit.get("guarded", 0)) > 0)


func _update_review_pose() -> void:
	if _jiang_review_guard:
		_pose_jiang()
	super._update_review_pose()
	var action: Dictionary = _review_frame.get("action", {})
	_jiang_review_guard = _review_close_up and not is_replaying_review() and _jiang_guards(action)
	if _jiang_review_guard:
		_face(_actors[0], _world_position(action.from) - _world_position(action.to))
		_jiang_motion.show_prepared_guard()


func show_review(frame: Dictionary) -> void:
	_basket_contact.clear()
	super.show_review(frame)
	if _basket_model != null:
		_set_basket_durability(display_health(_basket_model_index))
	if not animate_companion_guard or _tinglan == null:
		return
	_tinglan.reset_guard()
	var hit: Dictionary = frame.get("action", {})
	if _tinglan_covers(hit):
		_face_guard_threat(hit.from)
		_tinglan.show_review_guard()


func show_landing_forecast(landings: Dictionary[Vector2i, Dictionary]) -> void:
	_landing_forecast = landings
	var cells := {}
	for cell: Vector2i in landings:
		cells[cell] = _landing_ink(landings[cell])
	_set_ground_action(cells)
	_strike_layer.queue_redraw()


func show_retry_landing(cell: Vector2i) -> void:
	_retry_landing = cell
	_strike_layer.queue_redraw()


func _landing_ink(forecast: Dictionary) -> Color:
	if int(forecast.damage) == 0:
		return FORM_LIGHT
	return BLOCK_LIGHT if int(forecast.guarded) > 0 else Color("#ef8e70")


func _show_forecast_impact(cell: Vector2i) -> bool:
	return not _landing_forecast.has(cell)


func _draw_strikes(canvas: Control) -> void:
	if _deploying:
		_draw_landing_forecast(canvas)
	if not _closing_active:
		super._draw_strikes(canvas)
	if _retry_landing != NO_CELL and _review_frame.is_empty():
		_draw_deployment_cell(canvas, _retry_landing, FORM_LIGHT, 0.24)
		_draw_tile_caption(canvas, _retry_landing, "建议落位", FORM_LIGHT)
	if show_basket_contact and (_live_battle or is_replaying_review()) and not _basket_contact.is_empty():
		_draw_basket_contact(canvas, _basket_contact.hit, _basket_contact.before,
			_basket_contact.landed, _basket_contact.guard_cell)
	if duel_contact_staging and _attack_landed and not _strike_marks.is_empty():
		_draw_duel_contact(canvas, _strike_marks[0], _push_settled)
		if _jiang_guards(_strike_marks[0]):
			_draw_jiang_guard_contact(canvas)


func _draw_contact_log(canvas: Control) -> void:
	if not show_live_exchange_card or not _live_battle:
		super._draw_contact_log(canvas)


func _draw_landing_forecast(canvas: Control) -> void:
	var font := get_theme_default_font()
	for cell: Vector2i in _landing_forecast:
		var forecast: Dictionary = _landing_forecast[cell]
		if int(forecast.damage) == 0 or cell == _battle.units[0].cell:
			continue
		var copy := "−%d" % int(forecast.damage)
		var width := font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var at := _project_cell(cell) + Vector2(-width * 0.5, 6.0)
		canvas.draw_string_outline(font, at, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 4, Color("#30251f"))
		canvas.draw_string(font, at, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, _landing_ink(forecast))


func _settle_staged_push(shove: Dictionary) -> void:
	super._settle_staged_push(shove)
	if duel_contact_staging and int(shove.steps) > 0:
		_set_ground_action({_strike_marks[0].to: HIT_INK, shove.landing: PUSH_LANDING_INK})


func _draw_duel_contact(canvas: Control, hit: Dictionary, settled: bool) -> void:
	var shove: Dictionary = hit.get("push", {})
	if settled and not shove.is_empty():
		var steps := int(shove.steps)
		var copy := "退 %d 格" % steps if steps > 0 else ""
		if shove.has("blocked_cell"):
			copy = "退 %d 格 · %s" % [steps, shove.blocker] if steps > 0 else str(shove.blocker)
		if not copy.is_empty():
			var ink := BLOCK_LIGHT if shove.has("blocked_cell") else PUSH_LANDING_INK
			_draw_tile_caption(canvas, shove.landing, copy, ink)
		return
	var absorbed := int(hit.get("guarded", 0))
	if absorbed > 0:
		_draw_tile_caption(canvas, hit.to, "守势 · 挡 %d" % absorbed, GUARD_INK)


func _draw_jiang_guard_contact(canvas: Control) -> void:
	var elapsed := maxf(0.0, STRIKE_TIME - _mark_time - PUSH_CONTACT)
	if elapsed >= 0.10:
		return
	var center := _guard_edge()
	var base := _camera.unproject_position(_jiang_motion.blade_point(false))
	var along := (center - base).normalized()
	var across := along.orthogonal()
	var alpha := 1.0 - elapsed / 0.10
	canvas.draw_line(center - along * 8.0, center + along * 13.0, Color(GUARD_INK, alpha), 3.1, true)
	canvas.draw_line(center - across * 5.0, center + across * 7.0, Color("#fff3d1", alpha), 2.1, true)


func _draw_basket_contact(canvas: Control, hit: Dictionary, before: int, landed: bool, guard_cell: Vector2i) -> void:
	if not landed:
		_draw_deployment_cell(canvas, hit.to, BLOCK_LIGHT, 0.19)
		_draw_forecast_arrow(canvas, hit.from, hit.to, BLOCK_LIGHT, true, 4.0)
		_draw_tile_caption(canvas, hit.to, "%s · 袭篓" % _battle.units[hit.index].short_name, BLOCK_LIGHT, true)
		return
	var after := before - int(hit.damage)
	var ink := HIT_INK if hit.damage > 0 else GUARD_INK
	_draw_deployment_cell(canvas, hit.to, ink, 0.14)
	var copy := "药篓 %d→%d" % [before, after]
	if guard_cell != NO_CELL:
		_draw_deployment_cell(canvas, guard_cell, GUARD_INK, 0.17)
		_draw_cover_contact(canvas, guard_cell, hit.to, GUARD_INK)
		copy += " · %s挡 %d" % [hit.cover.name, hit.cover.amount]
	if after == 0:
		copy += " · 失守"
	_draw_tile_caption(canvas, hit.to, copy, ink, true)


func _basket_guard_cell(hit: Dictionary, frozen_review := false) -> Vector2i:
	var cover: Dictionary = hit.get("cover", {})
	if cover.is_empty():
		return NO_CELL
	for index in _battle.deploy_count:
		if _battle.units[index].short_name != cover.name:
			continue
		if frozen_review:
			return _review_frame.units[index].cell
		var ground := _actors[index].position
		ground.y = _hex_point(hit.to, 0).y
		return _cell_at(_camera.unproject_position(ground))
	return NO_CELL


func play_beat(events: Array[Dictionary]) -> bool:
	if not _basket_contact.is_empty():
		_basket_contact.clear()
		_strike_layer.queue_redraw()
	return super.play_beat(events)


func _draw_review(canvas: Control) -> void:
	super._draw_review(canvas)
	var hit: Dictionary = _review_frame.action
	if show_basket_contact and hit.get("type") == "hit" and _battle.units[hit.target].id == "basket":
		_draw_basket_contact(canvas, hit, _review_frame.units[hit.target].hp, true, _basket_guard_cell(hit, true))
	if duel_contact_staging and hit.get("type") == "hit":
		_draw_duel_contact(canvas, hit, true)


func _prepare_review_attack() -> void:
	if animate_companion_guard and _tinglan != null:
		_tinglan.reset_guard()
	super._prepare_review_attack()


func _tinglan_covers(hit: Dictionary) -> bool:
	if not animate_companion_guard or _tinglan == null:
		return false
	var cover: Dictionary = hit.get("cover", {})
	return int(cover.get("amount", 0)) > 0 and cover.get("name") == _battle.units[1].short_name


func _face_guard_threat(from: Vector2i) -> void:
	var defender := _actors[1]
	_face(defender, _world_position(from) - defender.position)


func _basic_attack_origin(hit: Dictionary) -> Vector2:
	if hit.index == 1 and _tinglan != null:
		return _camera.unproject_position(_tinglan.blade_tip())
	return super._basic_attack_origin(hit)


func _basic_attack_destination(hit: Dictionary) -> Vector2:
	return _guard_edge() if _jiang_guards(hit) else super._basic_attack_destination(hit)


func _guard_edge() -> Vector2:
	var hilt := _jiang_motion.blade_point(false)
	var tip := _jiang_motion.blade_point(true)
	return _camera.unproject_position(hilt.lerp(tip, 0.37))


func _atlas_figure_texture(source: Dictionary) -> AtlasTexture:
	var region: Array = source.region
	var sprite := AtlasTexture.new()
	sprite.atlas = load(source.asset)
	sprite.region = Rect2(region[0], region[1], region[2], region[3])
	sprite.filter_clip = true
	return sprite


func _add_atlas_figure(figure: Node3D, source: Dictionary, height: float) -> AtlasTexture:
	var sprite := _atlas_figure_texture(source)
	_add_figure_sprite(figure, sprite, height)
	return sprite


func _build_basket_figure(figure: Node3D, index: int, source: Dictionary, height: float) -> AtlasTexture:
	if not solid_basket:
		return _add_atlas_figure(figure, source, height)
	_basket_model = MedicineBasket.new()
	_basket_model.name = "MedicineBasket"
	_basket_model_index = index
	figure.add_child(_basket_model)
	return _atlas_figure_texture(source)


func _build_courtyard() -> void:
	if use_mountain_court:
		_build_mountain_court()
		return
	super._build_courtyard()
	var stone := SphereMesh.new()
	stone.radius = 0.46
	stone.height = 0.68
	stone.radial_segments = 7
	stone.rings = 4
	for cell: Vector2i in _battle.obstacles:
		var rock := _part(_world, stone, _world_position(cell) + Vector3.UP * 0.23, Color("#6a7165"))
		rock.scale = Vector3(1.12, 0.98, 0.92)
		rock.rotation.y = cell.x * 0.24


func _aim_camera() -> void:
	if not use_mountain_court:
		super._aim_camera()
		return
	_camera.position = Vector3(4.1, 9.4, 10.7)
	_camera.look_at(Vector3(-0.32, 0, -0.86))


func _wide_camera_size() -> float:
	return super._wide_camera_size() * (0.97 if use_mountain_court else 1.0)


func _fit_live_camera() -> void:
	if duel_contact_staging:
		_frame_live_board(Vector2(70, 110))


func _build_footing(actor: Node3D, side: Color) -> void:
	if not use_mountain_court:
		super._build_footing(actor, side)
		return
	_build_thin_footing(actor, side)


func _build_thin_footing(actor: Node3D, side: Color, subtle := false, include_base := true) -> void:
	var footing := Node3D.new()
	footing.name = "BattleFooting"
	actor.add_child(footing)
	var radius := 0.30 if subtle else 0.35
	if include_base:
		var base := CylinderMesh.new()
		base.top_radius = radius
		base.bottom_radius = radius
		base.height = 0.006
		base.radial_segments = 20
		var shadow := _part(footing, base, Vector3.UP * 0.015, Color("#1d261e4d") if subtle else Color("#1d261e73"))
		shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ink := shadow.material_override as StandardMaterial3D
		ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var ring := TorusMesh.new()
	ring.inner_radius = radius - (0.015 if subtle else 0.033)
	ring.outer_radius = radius + 0.003
	ring.rings = 22
	ring.ring_segments = 5
	var tint := Color(side, 0.52) if subtle else side
	var marker := _part(footing, ring, Vector3.UP * (0.033 if subtle else 0.050), tint)
	marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mark_ink := marker.material_override as StandardMaterial3D
	mark_ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if subtle:
		mark_ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


func _build_mountain_court() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1069
	var earth := _terrain_material(Color("#62634b"), 0.94)
	var foundation := _box(_world, Vector3(25.0, 0.20, 13.5), Vector3(0, -0.18, 2.55), STONE)
	foundation.material_override = earth
	_pave_court(rng)
	_build_terrace(earth)
	_build_gate(Vector3(-5.69, -0.04, -1.91))
	_build_pillar(Vector3(-7.36, -0.06, -1.60))
	_build_pillar(Vector3(5.25, -0.06, -1.92))

	_pine(Vector3(-7.65, -0.02, -3.55), 1.10, -0.5, rng)
	_pine(Vector3(-2.65, 0.36, -5.37), 0.87, 0.35, rng)
	_pine(Vector3(4.85, 0.20, -4.57), 1.16, -0.35, rng)
	_pine(Vector3(6.88, -0.07, -2.92), 0.96, 0.40, rng)

	var rock := SphereMesh.new()
	rock.radius = 0.48
	rock.height = 0.84
	rock.radial_segments = 6
	rock.rings = 3
	var granite := _terrain_material(Color("#686f68"), 0.40)
	_build_mountain_obstacles(rock, granite)
	# The outer rocks form the edge of the path, clear of all playable hexes.
	for at: Vector3 in [Vector3(-6.92, -0.08, 0.90), Vector3(-6.63, -0.08, 1.56),
			Vector3(-5.75, -0.08, 3.64), Vector3(3.95, -0.08, 3.80), Vector3(4.82, -0.08, 3.58),
			Vector3(6.36, -0.08, 1.72), Vector3(7.28, -0.08, -0.37), Vector3(7.58, -0.08, 0.25)]:
		var scale := rng.randf_range(0.55, 1.05)
		_rock(rock, granite, at, Vector3(scale, scale * 0.73, scale * 1.12), rng.randf() * TAU)
		_grass(at + Vector3(0.37, 0, 0.17), rng)


func _build_mountain_obstacles(rock: Mesh, granite: Material) -> void:
	for cell: Vector2i in _battle.obstacles:
		var at := _world_position(cell)
		var stone := _rock(rock, granite, at, Vector3(1.02, 0.88, 0.84), float(cell.x + cell.y) * 0.68)
		stone.name = "BlockedRock_%d_%d" % [cell.x, cell.y]
		var foot := _rock(rock, granite, at + Vector3(-0.18, 0, 0.18), Vector3(0.57, 0.42, 0.50), 1.8)
		foot.name = "RockFoot_%d_%d" % [cell.x, cell.y]


func _terrain_material(color: Color, shade: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = STONE_SHADER
	material.set_shader_parameter("stone", color)
	material.set_shader_parameter("ground_shade", shade)
	return material


func _pave_court(rng: RandomNumberGenerator, colors: Array = PAVING) -> void:
	var palettes: Array[Array] = [[], [], [], []]
	# The outer rows taper into the path. The interior is level at the rules' zero height.
	for row in range(13):
		var outward := absf(float(row) - 6.0)
		for column in range(-9, 11):
			if (column < -7 or column > 8) and outward > 2.0:
				continue
			if outward > 4.0 and absf(float(column)) + outward + rng.randf_range(-1.4, 1.4) > 12.8:
				continue
			var pos := Vector3((column + (row % 2) * 0.50) * 0.78, -0.051, (row - 6) * 0.61)
			var rotation := Basis(Vector3.UP, rng.randf_range(-0.023, 0.023))
			var dimensions := Vector3(rng.randf_range(0.735, 0.760), 0.087, rng.randf_range(0.568, 0.591))
			palettes[_paving_tone(pos, rng.randi_range(0, 3))].append(Transform3D(rotation.scaled_local(dimensions), pos))
	_place_paving(palettes, colors)


func _place_paving(palettes: Array[Array], colors: Array, shade := 0.64) -> void:
	for tone in colors.size():
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = BoxMesh.new()
		batch.instance_count = palettes[tone].size()
		for index in batch.instance_count:
			batch.set_instance_transform(index, palettes[tone][index])
		var cobbles := MultiMeshInstance3D.new()
		cobbles.multimesh = batch
		cobbles.material_override = _terrain_material(Color(colors[tone]), shade)
		cobbles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(cobbles)


func _paving_tone(_at: Vector3, tone: int) -> int:
	return tone


func _build_terrace(earth: Material) -> void:
	var wall := _terrain_material(Color("#76786d"), 0.76)
	var coping := _terrain_material(Color("#8a8979"), 0.75)
	for edge: Vector2 in [Vector2(-9.75, -7.02), Vector2(-4.74, 12.25)]:
		var ridge := _box(_world, Vector3(edge.y - edge.x, 0.72, 2.63),
			Vector3((edge.x + edge.y) * 0.5, -0.03, -5.17), STONE)
		ridge.material_override = earth
	var landing := _box(_world, Vector3(2.28, 0.72, 1.78), Vector3(-5.88, -0.03, -5.54), STONE)
	landing.material_override = earth
	for course in range(2):
		for piece in range(-11, 14):
			var x := (piece + (course % 2) * 0.48) * 0.75
			if x < -4.74 and x > -7.02:
				continue
			var at := Vector3(x, 0.06 + course * 0.23, -3.88)
			var cap := course == 1
			var rock := _box(_world, Vector3(0.733, 0.20, 0.48 if cap else 0.41), at, STONE)
			rock.material_override = coping if cap else wall
	# Broad stair treads carry the gate's aisle into the embankment.
	for step in range(4):
		var rise := 0.12 + float(step) * 0.11
		var tread := _box(_world, Vector3(2.24, rise, 0.46),
			Vector3(-5.90, -0.08 + rise * 0.5, -3.30 - step * 0.40), STONE)
		tread.material_override = coping


func _build_pillar(at: Vector3) -> void:
	_box(_world, Vector3(0.42, 0.12, 0.42), at + Vector3.UP * 0.06, STONE.darkened(0.14))
	_box(_world, Vector3(0.23, 0.52, 0.25), at + Vector3.UP * 0.32, STONE)
	_box(_world, Vector3(0.35, 0.13, 0.34), at + Vector3.UP * 0.64, STONE.lightened(0.16))


func _rock(mesh: Mesh, material: Material, at: Vector3, dimensions: Vector3, twist: float) -> MeshInstance3D:
	var boulder := _part(_world, mesh, at + Vector3.UP * 0.27 * dimensions.y, STONE)
	boulder.material_override = material
	boulder.scale = dimensions
	boulder.rotation = Vector3(0.13, twist, -0.19)
	return boulder


func _grass(at: Vector3, rng: RandomNumberGenerator) -> void:
	for blade in range(4):
		var stem := _box(_world, Vector3(0.024, rng.randf_range(0.14, 0.28), 0.032),
			at + Vector3(float(blade - 2) * 0.065, 0.08, rng.randf_range(-0.08, 0.08)), Color("#5e6941"))
		stem.rotation.z = rng.randf_range(-0.46, 0.52)


func _pine(at: Vector3, height: float, lean: float, rng: RandomNumberGenerator) -> void:
	var middle := at + Vector3(lean * 0.32, 1.28 * height, -0.04)
	var top := at + Vector3(lean, 2.85 * height, -0.14)
	_branch(at, middle, 0.13 * height, 0.11 * height)
	_branch(middle, top, 0.10 * height, 0.035 * height)
	var needles := SphereMesh.new()
	needles.radius = 0.47
	needles.height = 0.63
	needles.radial_segments = 9
	needles.rings = 4
	for tier in range(4):
		var fork := middle.lerp(top, float(tier) / 4.0)
		var side := -1.0 if tier % 2 == 0 else 1.0
		var spread := height * (1.56 - float(tier) * 0.28)
		var tip := fork + Vector3(side * spread, 0.33 * height, side * -0.15)
		_branch(fork, tip, 0.067 * height, 0.019 * height)
		for fan in range(4):
			var offset := Vector3(rng.randf_range(-0.27, 0.27), rng.randf_range(0.0, 0.27), (fan - 1.5) * 0.31)
			var cluster := _part(_world, needles, tip + offset, Color("#344d3e").lightened(float(tier + fan) * 0.033))
			cluster.scale = Vector3(1.15 + float(3 - tier) * 0.13, 0.62, 0.95) * height
			cluster.rotation.y = rng.randf() * PI


func _branch(from: Vector3, to: Vector3, base_radius: float, end_radius: float) -> void:
	var branch := CylinderMesh.new()
	branch.height = from.distance_to(to)
	branch.bottom_radius = base_radius
	branch.top_radius = end_radius
	branch.radial_segments = 7
	var timber := _part(_world, branch, from.lerp(to, 0.5), TIMBER)
	timber.quaternion = Quaternion(Vector3.UP, (to - from).normalized())


func _tile_roof(parent: Node3D, ridge: Vector3, width: float, span: float, drop: float, tile := Color("#3e6159")) -> void:
	_box(parent, Vector3(width + 0.10, 0.11, 0.14), ridge, tile.darkened(0.25))
	var rib := CylinderMesh.new()
	rib.radial_segments = 7
	rib.rings = 1
	rib.top_radius = 0.042
	rib.bottom_radius = 0.056
	rib.height = 1.0
	var tile_material := StandardMaterial3D.new()
	tile_material.albedo_color = tile.lightened(0.13)
	tile_material.roughness = 0.84
	for side: float in [-1.0, 1.0]:
		for course in range(3):
			var start := float(course) / 3.0
			var end := float(course + 1) / 3.0
			var upper := ridge + Vector3(0, -drop * sin(start * 1.39), side * start * span)
			var lower := ridge + Vector3(0, -drop * sin(end * 1.39), side * end * span)
			var slope := lower - upper
			var middle := upper.lerp(lower, 0.5)
			var surface := _box(parent, Vector3(width, 0.10, slope.length() + 0.085), middle, tile.lightened(course * 0.03))
			surface.rotation.x = atan2(-slope.y, slope.z)
			var frame := Basis(Vector3.RIGHT, atan2(slope.z, slope.y)).scaled_local(Vector3(1, slope.length() + 0.08, 1))
			var batch := MultiMesh.new()
			batch.transform_format = MultiMesh.TRANSFORM_3D
			batch.mesh = rib
			batch.instance_count = maxi(3, int(width / 0.18))
			for index in batch.instance_count:
				var x := (float(index) / (batch.instance_count - 1) - 0.5) * (width - 0.15)
				batch.set_instance_transform(index, Transform3D(frame, middle + Vector3(x, 0.081, 0)))
			var tiles := MultiMeshInstance3D.new()
			tiles.multimesh = batch
			tiles.material_override = tile_material
			tiles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			parent.add_child(tiles)
