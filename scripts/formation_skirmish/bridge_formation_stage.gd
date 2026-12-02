extends "res://scripts/formation_skirmish/duel_formation_stage.gd"

signal basket_covered(fighter: String, amount: int)
signal returning_tide_displaced(fighter: String, beat: int)

const VISTA := preload("res://assets/art/shanxia_stone_bridge/stone-bridge.webp")
const TOKEN_ART := "res://assets/art/shanxia_stone_bridge/token-source.json"
const BridgeRules := preload("res://scripts/formation_skirmish/bridge_formation_rules.gd")
const BridgeBandit := preload("res://scripts/formation_skirmish/bridge_bandit.gd")
const DECK_END := 5.5
const APPROACH_END := 6.82
const PAVING_WIDTHS := [1.18, 0.76, 0.93, 0.64, 1.01]
const APPROACH_INK := Color("#deb284")
const PRIOR_APPROACH_INK := Color("#d0d2c4ad")
const FLANK_STEP_INK := Color("#d5b6d7")
const GUARD_ORDER_INKS := [Color("#f2bf83"), Color("#aee7d7")]

var connected_bridgehead := false
var use_bandit_models := false
var articulated_bandit_attacks := false
var show_guard_review := false
var preserve_result_facings := false
var show_retreat_motion := false
var compare_bridge_approach := false
var bridge_hour := ""
var basket_token: AtlasTexture
var _bandits: Dictionary[int, BridgeBandit] = {}
var _trial_positions: Array[Vector2i] = []
var _approach_steps: Array[Dictionary] = []
var _original_approach: Array[Dictionary] = []
var _approach_recorded := false
var _intercept_cell := NO_CELL
var _guard_difference: Dictionary
var _saber_trail: BladeTrail
var _review_bandit: BridgeBandit
var _arrival_active := false
var _result_facings := PackedFloat32Array()
var _retreat_cells: Dictionary[int, Vector2i]
var _tinglan_retreat_pose := false


func _display_deployment_cell(index: int) -> Vector2i:
	return super._display_deployment_cell(index) if _trial_positions.is_empty() else _trial_positions[index]


func _backdrops() -> Array[Texture2D]:
	return [VISTA]


func _backdrop_tint() -> Color:
	match bridge_hour:
		"申时":
			return Color("#d1c6aa")
		"酉时":
			return Color("#adb9bd")
		_:
			return super._backdrop_tint()


func _configure_lighting(sun: DirectionalLight3D, ambient: Environment) -> void:
	super._configure_lighting(sun, ambient)
	if bridge_hour.is_empty():
		return
	sun.rotation_degrees = Vector3(-35, -134, 0)
	sun.light_color = Color("#fff0ce")
	sun.light_energy = 0.84
	sun.directional_shadow_max_distance = 22.0
	ambient.ambient_light_color = Color("#cadbd4")
	ambient.ambient_light_energy = 0.37
	match bridge_hour:
		"申时":
			sun.rotation_degrees = Vector3(-27, -141, 0)
			sun.light_color = Color("#ffe1ad")
			sun.light_energy = 0.79
		"酉时":
			sun.rotation_degrees = Vector3(-21, -147, 0)
			sun.light_color = Color("#ffd5af")
			sun.light_energy = 0.52
			ambient.ambient_light_color = Color("#b7c9e0")
			ambient.ambient_light_energy = 0.39


func _draw_strikes(canvas: Control) -> void:
	if _arrival_active:
		return
	_draw_cargo_rim(canvas, _battle.units[BridgeRules.BASKET])
	if _deploying and _opening.is_empty() and _guard_difference.is_empty():
		_draw_approach(canvas)
	for index in _trial_positions.size():
		var origin: Vector2i = _battle.units[index].cell
		if origin != _trial_positions[index]:
			_draw_deployment_cell(canvas, origin, Color("#d6dfd3"), 0.14)
			_draw_deployment_cell(canvas, _trial_positions[index], FORM_LIGHT, 0.31)
	super._draw_strikes(canvas)
	if _mark_time > 0.0 and _attack_landed:
		for cell: Vector2i in _retreat_cells.values():
			_draw_tile_caption(canvas, cell, "退阵", HIT_INK)
	if _deploying and not _guard_difference.is_empty():
		_draw_guard_difference(canvas)


func _begin_staged_attack(attack: Array[Dictionary], windup: bool) -> void:
	_retreat_cells.clear()
	super._begin_staged_attack(attack, windup)


func _begin_support(event: Dictionary) -> void:
	_retreat_cells.clear()
	super._begin_support(event)


func _play_hit_reaction(hit: Dictionary, remaining: int) -> void:
	var index: int = hit.target
	var jiang := index == BridgeRules.JIANG and _jiang_motion != null
	var tinglan := index == BridgeRules.TINGLAN and _tinglan != null
	if not show_retreat_motion or remaining != 0 or int(hit.damage) <= 0 \
			or int(hit.get("push", {}).get("steps", 0)) > 0 or not (jiang or tinglan):
		super._play_hit_reaction(hit, remaining)
		return
	var actor := _actors[index]
	var figure := _figures[index]
	_retreat_cells[index] = hit.to
	_face(actor, _world_position(hit.from) - _world_position(hit.to))
	figure.rotation = Vector3(-0.22, 0.0, 0.0)
	var reaction := _presentation_tween().set_parallel(true)
	reaction.tween_property(figure, "rotation:x", 0.0, 0.17).set_trans(Tween.TRANS_SINE)
	if jiang:
		var ground := _jiang_motion.prepare_retreat()
		reaction.tween_method(_jiang_motion.show_retreat_pose.bind(figure, ground, actor.global_basis.x),
			0.0, 1.0, 0.21).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		_tinglan.reset_guard()
		_tinglan_retreat_pose = true
		reaction.tween_method(_tinglan.show_retreat_pose, 0.0, 1.0, 0.21) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	reaction.chain().tween_interval(0.02)
	reaction.chain().tween_callback(actor.hide)


func show_arrival(active: bool) -> void:
	_arrival_active = active
	_grid.visible = not active
	mouse_filter = Control.MOUSE_FILTER_IGNORE if active else Control.MOUSE_FILTER_STOP
	var targets := [BridgeRules.RAIDER, BridgeRules.RAIDER, BridgeRules.BASKET, BridgeRules.TINGLAN]
	for index in _actors.size():
		var actor := _actors[index]
		var footing := actor.get_node_or_null("BattleFooting") as Node3D
		if footing != null:
			footing.visible = not active
		if index >= targets.size():
			continue
		if active:
			_face(actor, _actors[targets[index]].position - actor.position)
		else:
			_face(actor, Vector3.RIGHT if _battle.units[index].team == 0 else Vector3.LEFT)
	_fit_camera()
	_update_tags()
	_strike_layer.queue_redraw()


func _fit_camera() -> void:
	super._fit_camera()
	if not _arrival_active:
		return
	var bounds := Rect2(_camera_plane(_actors[0].position), Vector2.ZERO)
	for actor: Node3D in _actors:
		bounds = bounds.expand(_camera_plane(actor.position))
		bounds = bounds.expand(_camera_plane(actor.position + Vector3.UP * 1.65))
	var aspect := float(_viewport.size.x) / _viewport.size.y
	var overview := maxf(bounds.size.x / (aspect * 0.73), bounds.size.y / 0.60)
	_camera.size = maxf(_camera.size * 0.90, overview)
	_center_camera(bounds.get_center() - Vector2(0, _camera.size * 0.085))


func _update_tags() -> void:
	if not _arrival_active:
		super._update_tags()
		return
	for tag: Label in _tags:
		tag.hide()
	for bar: ProgressBar in _health_bars:
		bar.hide()


func show_guard_difference(frame: Dictionary) -> void:
	_guard_difference = frame
	_strike_layer.queue_redraw()


func _reset_retreat_pose() -> void:
	_retreat_cells.clear()
	if _tinglan_retreat_pose:
		_tinglan.show_retreat_pose(0.0)
		_tinglan_retreat_pose = false


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	if deploying:
		_reset_retreat_pose()
	super.present(battle, deploying, selected, events)


func show_review(frame: Dictionary) -> void:
	_reset_retreat_pose()
	if show_retreat_motion and _jiang_motion != null:
		_pose_jiang()
	if preserve_result_facings and _review_frame.is_empty() and not frame.is_empty():
		for actor: Node3D in _actors:
			_result_facings.append(actor.rotation.y)
	super.show_review(frame)
	if frame.is_empty() and not _result_facings.is_empty():
		for index in _actors.size():
			_actors[index].rotation.y = _result_facings[index]
		_result_facings.clear()


func _draw_guard_difference(canvas: Control) -> void:
	if _guard_difference.get("retreat", false):
		_draw_guard_retreat_difference(canvas)
		return
	var orders: Array = _guard_difference.orders
	var same_cell: bool = orders[0].cell == orders[1].cell
	for index in orders.size():
		var order: Dictionary = orders[index]
		var ink: Color = GUARD_ORDER_INKS[index]
		for hit: Dictionary in order.hits:
			_draw_forecast_arrow(canvas, hit.from, hit.to, ink, false, -5.0 if index == 0 else 5.0)
		if not same_cell:
			_draw_deployment_cell(canvas, order.cell, ink, 0.24)
			var label := "迎敌" if index == 0 else "守篓"
			if order.retreated:
				label += "退阵"
			var left: bool = _project_cell(order.cell).x < _project_cell(orders[1 - index].cell).x
			_draw_tile_caption(canvas, order.cell, label, ink, left)
	if same_cell:
		var meet := "迎敌退阵" if orders[0].retreated else "迎敌"
		var guard := "守篓退阵" if orders[1].retreated else "守篓"
		_draw_deployment_cell(canvas, orders[0].cell, FORM_LIGHT, 0.24)
		_draw_tile_caption(canvas, orders[0].cell, meet + "／" + guard, FORM_LIGHT)
	_draw_field_caption(canvas, Vector2(26, 35), "第 %d 拍末 · 听岚落位" % _guard_difference.beat, THREAT_INK)


func _draw_guard_retreat_difference(canvas: Control) -> void:
	var orders: Array = _guard_difference.orders
	for index in orders.size():
		var order: Dictionary = orders[index]
		var ink: Color = GUARD_ORDER_INKS[index]
		var name := "迎敌" if index == 0 else "守篓"
		var targets := PackedStringArray()
		for hit: Dictionary in order.hits:
			var target: String = _battle.units[hit.target].short_name
			targets.append(target)
			_draw_deployment_cell(canvas, hit.to, ink, 0.22)
			_draw_forecast_arrow(canvas, hit.from, hit.to, ink, false, -5.0 if index == 0 else 5.0)
			_draw_tile_caption(canvas, hit.to, "%s · %s退阵" % [name, target], ink, true)
		var detail := "已收场" if order.ended else ("本拍无人退阵" if targets.is_empty() else "、".join(targets) + "退阵")
		_draw_field_caption(canvas, Vector2(26, 35 + index * 29), "%s · %s" % [name, detail], ink)


func show_approach(rows: Array) -> void:
	_approach_steps.clear()
	_intercept_cell = NO_CELL
	for row: Dictionary in rows:
		for action: Dictionary in row.actions:
			if action.type != "move" or action.index != BridgeRules.RAIDER or action.target != BridgeRules.BASKET:
				continue
			_approach_steps.append(action)
			if _intercept_cell == NO_CELL and _battle.can_deploy(action.to):
				_intercept_cell = action.to
	if compare_bridge_approach and not _approach_recorded and not rows.is_empty():
		_original_approach.assign(_approach_steps)
		_approach_recorded = true
	_strike_layer.queue_redraw()


func reset_approach() -> void:
	_approach_recorded = false
	_original_approach.clear()


func _old_route_steps() -> Array[Dictionary]:
	return _original_approach.filter(func(step: Dictionary) -> bool:
		return not _approach_steps.any(func(current: Dictionary) -> bool:
			return current.from == step.from and current.to == step.to))


func _draw_approach(canvas: Control) -> void:
	var comparing := false
	if compare_bridge_approach and _approach_recorded:
		var old_route := _old_route_steps()
		for step: Dictionary in old_route:
			_draw_forecast_arrow(canvas, step.from, step.to, PRIOR_APPROACH_INK, true)
		comparing = not old_route.is_empty()
		if comparing:
			_draw_field_caption(canvas, Vector2(26, 35), "灰线 · 原路", PRIOR_APPROACH_INK)
	if _intercept_cell != NO_CELL:
		var rim := cell_polygon(_intercept_cell)
		for corner in rim.size():
			var start := rim[corner]
			var end := rim[(corner + 1) % rim.size()]
			canvas.draw_line(start, start.lerp(end, 0.29), APPROACH_INK, 2.8, true)
			canvas.draw_line(end, end.lerp(start, 0.29), APPROACH_INK, 2.8, true)
		_draw_tile_caption(canvas, _intercept_cell, "可截路", APPROACH_INK)
	for step: Dictionary in _approach_steps:
		_draw_forecast_arrow(canvas, step.from, step.to, APPROACH_INK, not comparing)


func _fit_live_camera() -> void:
	if paved_courtyard:
		_frame_live_board(Vector2(76, 110), 10.0)
	else:
		super._fit_live_camera()


func _draw_review(canvas: Control) -> void:
	super._draw_review(canvas)
	var hit: Dictionary = _review_frame.action
	if grounded_steps and hit.get("type") == "move" and hit.index == BridgeRules.RAIDER:
		_draw_tile_caption(canvas, hit.to, "拦桥客落脚", APPROACH_INK, true)
	if show_basket_contact or not show_guard_review or not hit.has("cover") or hit.cover.has("cell"):
		return
	for member: Dictionary in _review_frame.units:
		if member.team == 0 and member.short_name == hit.cover.name:
			_draw_deployment_cell(canvas, member.cell, GUARD_INK, 0.17)
			_draw_cover_contact(canvas, member.cell, hit.to, GUARD_INK)
			return


func show_placement_trial(positions: Array[Vector2i]) -> void:
	if positions == _trial_positions:
		return
	_trial_positions = positions
	for index in _battle.deploy_count:
		var cell: Vector2i = _battle.units[index].cell if positions.is_empty() else positions[index]
		_actors[index].position = _world_position(cell)
	_update_tags()
	_strike_layer.queue_redraw()


func _build_footing(actor: Node3D, side: Color) -> void:
	if use_bandit_models:
		_build_thin_footing(actor, side, grounded_steps)
	else:
		super._build_footing(actor, side)


func _build_other_fighter(figure: Node3D, index: int, side: Color) -> void:
	var id: String = _battle.units[index].id
	if id == "tinglan" and use_tinglan_model:
		super._build_other_fighter(figure, index, side)
		return
	if use_bandit_models and id in ["ram", "sweep"]:
		var bandit := BridgeBandit.new(id == "ram")
		bandit.name = "BridgeRam" if id == "ram" else "BridgeBlade"
		figure.set_meta("tag_height", 1.48 if id == "ram" else 1.44)
		figure.add_child(bandit)
		_bandits[index] = bandit
		if articulated_bandit_attacks and id == "sweep":
			_saber_trail = BladeTrail.new()
			_saber_trail.name = "SaberTrail"
			_world.add_child(_saber_trail)
		return
	var entry := "objective" if id == "basket" else id
	var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TOKEN_ART))
	var resource: Dictionary = source.sprites[entry]
	if id == "basket":
		basket_token = _build_basket_figure(figure, index, resource, 0.64)
	else:
		_add_atlas_figure(figure, resource, 1.36)


func _land_staged_attack(attack: Array[Dictionary]) -> void:
	var lead := attack[0]
	var bandit := _articulated_bandit(lead)
	if bandit != null:
		var saber: bool = lead.index != BridgeRules.RAIDER
		_pose_bandit_attack(bandit, lead, 0.0, 1.0, 0.0)
		if saber:
			_saber_trail.sample(PUSH_CONTACT, bandit.blade_heel(), bandit.weapon_tip(), true)
		var recovery := _presentation_tween()
		recovery.tween_method(_recover_bandit.bind(bandit, lead, saber), 0.0, 1.0, 0.22).set_trans(Tween.TRANS_SINE)
	super._land_staged_attack(attack)
	if is_replaying_review():
		return
	for hit: Dictionary in attack:
		if hit.target == BridgeRules.BASKET and hit.has("cover"):
			basket_covered.emit(hit.cover.name, hit.cover.amount)


func _settle_staged_push(shove: Dictionary) -> void:
	super._settle_staged_push(shove)
	if shove.steps > 0 and not is_replaying_review():
		var hit: Dictionary = _strike_marks[0]
		returning_tide_displaced.emit(_battle.units[hit.target].short_name, _battle.tick)


func _play_step(index: int, cell: Vector2i, duration: float) -> void:
	super._play_step(index, cell, duration)
	if _bandits.has(index) and not grounded_steps:
		_bandits[index].walk(duration, _presentation_tween())


func _has_grounded_step(index: int) -> bool:
	return super._has_grounded_step(index) or (grounded_steps and _bandits.has(index))


func _step_ink(index: int) -> Color:
	if grounded_steps and _bandits.has(index):
		return APPROACH_INK if index == BridgeRules.RAIDER else FLANK_STEP_INK
	return super._step_ink(index)


func _animate_step(index: int, duration: float, pace: Tween, lead: float, destination: Vector3) -> void:
	if grounded_steps and _bandits.has(index):
		_bandits[index].step(duration, pace, lead)
	else:
		super._animate_step(index, duration, pace, lead, destination)


func _articulated_bandit(event: Dictionary) -> BridgeBandit:
	return _bandits.get(event.get("index", -1)) if articulated_bandit_attacks else null


func _attack_has_windup(lead: Dictionary) -> bool:
	return _articulated_bandit(lead) != null or super._attack_has_windup(lead)


func _brace_for_attack(lead: Dictionary) -> void:
	var bandit := _articulated_bandit(lead)
	if bandit == null:
		super._brace_for_attack(lead)
		return
	_presentation_tween().tween_method(func(progress: float) -> void:
		_pose_bandit_attack(bandit, lead, progress, 0.0, 0.0), 0.0, 1.0, EXCHANGE_WINDUP * 0.94).set_trans(Tween.TRANS_SINE)


func _strike(event: Dictionary) -> void:
	var bandit := _articulated_bandit(event)
	if bandit != null:
		_face(_actors[event.index], _world_position(event.to) - _world_position(event.from))
		var saber: bool = event.index != BridgeRules.RAIDER
		if saber:
			_saber_trail.start("saber")
		_presentation_tween().tween_method(_swing_bandit.bind(bandit, event, saber), 0.0, 1.0, PUSH_CONTACT) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		return
	super._strike(event)
	if _bandits.has(event.index):
		_bandits[event.index].strike(PUSH_CONTACT, _presentation_tween())


func _pose_bandit_attack(bandit: BridgeBandit, event: Dictionary, load: float, impact: float, follow: float) -> void:
	bandit.set_attack_pose(load, impact, follow, event.target == BridgeRules.BASKET)


func _swing_bandit(progress: float, bandit: BridgeBandit, event: Dictionary, saber: bool) -> void:
	_pose_bandit_attack(bandit, event, 1.0 - progress, progress, 0.0)
	if saber:
		_saber_trail.sample(PUSH_CONTACT * sqrt(progress), bandit.blade_heel(), bandit.weapon_tip())


func _recover_bandit(progress: float, bandit: BridgeBandit, event: Dictionary, saber: bool) -> void:
	_pose_bandit_attack(bandit, event, 0.0, 1.0 - progress, sin(progress * PI) if saber else 0.0)
	if saber:
		_saber_trail.sample(PUSH_CONTACT + 0.22 * progress, bandit.blade_heel(), bandit.weapon_tip())


func _stop_presentation_tweens() -> void:
	super._stop_presentation_tweens()
	if _saber_trail != null:
		_saber_trail.clear()
	if articulated_bandit_attacks:
		for bandit: BridgeBandit in _bandits.values():
			bandit.set_attack_pose(0.0, 0.0, 0.0, false)


func _update_review_pose() -> void:
	if _review_bandit != null:
		_review_bandit.set_attack_pose(0.0, 0.0, 0.0, false)
		_review_bandit = null
	super._update_review_pose()
	var action: Dictionary = _review_frame.get("action", {})
	if _review_close_up and not is_replaying_review() and action.get("type") == "hit":
		_review_bandit = _articulated_bandit(action)
		if _review_bandit != null:
			_review_bandit.set_attack_pose(1.0, 0.0, 0.0, action.target == BridgeRules.BASKET)


func _basic_attack_origin(hit: Dictionary) -> Vector2:
	if _bandits.has(hit.index):
		return _camera.unproject_position(_bandits[hit.index].weapon_tip())
	return super._basic_attack_origin(hit)


func _draw_basic_attack(canvas: Control, from: Vector2, to: Vector2, elapsed: float, blade: Color, effect: String) -> void:
	if not _strike_marks.is_empty() and _articulated_bandit(_strike_marks[0]) != null:
		var lead := _strike_marks[0]
		if effect == "line" and _attack_landed and _battle.distance(lead.from, lead.to) > 1:
			_draw_thrust(canvas, from, to, maxf(elapsed, PUSH_CONTACT), Color(Color("#badcdd"), blade.a))
		return
	if not use_bandit_models or effect != "melee":
		super._draw_basic_attack(canvas, from, to, elapsed, blade, effect)
		return
	var progress := minf(1.0, elapsed / PUSH_CONTACT)
	var at := from.lerp(to, progress)
	var direction := (to - from).normalized()
	var across := direction.orthogonal()
	var fade := 1.0 - smoothstep(PUSH_CONTACT, PUSH_CONTACT + 0.18, elapsed)
	for lane: float in [-1.0, 1.0]:
		var start := from.lerp(at, 0.32) + across * lane * 7.0
		canvas.draw_line(start, at + across * lane * 3.0, Color(blade, fade * 0.63), 3.4, true)
	if elapsed >= PUSH_CONTACT and fade > 0.0:
		canvas.draw_arc(to, 12.0 + (1.0 - fade) * 12.0, direction.angle() - 1.0, direction.angle() + 1.0,
			12, Color(blade, fade * 0.72), 2.6, true)


func _build_courtyard() -> void:
	var stone := Color("#777969")
	var sides := Color("#626859")
	var deck := Color("#a19b87")
	var weathered := not bridge_hour.is_empty()
	var stones: Array[ShaderMaterial] = []
	var stone_tints := [Color("#9d967f"), Color("#968f7c"), Color("#898d79")]
	if weathered:
		stone_tints = [Color("#8f8878"), Color("#91907e"), Color("#878677")]
	for tint: Color in stone_tints:
		var material := ShaderMaterial.new()
		material.shader = STONE_SHADER
		material.set_shader_parameter("stone", tint)
		stones.append(material)
	_box(_world, Vector3(DECK_END * 2, 0.34, 6.5), Vector3(0, -0.23, 0),
		sides.darkened(0.31) if weathered else sides)
	if weathered:
		_build_staggered_paving(stones)
	else:
		for row in range(10):
			for column in range(15):
				var x: float = (column - 7) * 0.72 + (row % 2) * 0.14
				var z: float = (row - 4.5) * 0.64
				var slab := _box(_world, Vector3(0.709, 0.076, 0.628), Vector3(x, -0.043, z), deck)
				slab.material_override = stones[(column * 5 + row * 7 + (column * row) % 3) % 3]
	for x: float in [-4.8, -2.42, 0.0, 2.42, 4.8]:
		var pier := _box(_world, Vector3(0.29, 0.59, 0.31), Vector3(x, 0.15, -3.16), stone)
		var cap := _box(_world, Vector3(0.34, 0.08, 0.35), Vector3(x, 0.46, -3.16), deck)
		if weathered:
			pier.material_override = stones[2]
			cap.material_override = stones[0]
	var rail := _box(_world, Vector3(9.8, 0.15, 0.18), Vector3(0, 0.25, -3.16), stone)
	if weathered:
		rail.material_override = stones[2]
	for x: float in [-3.67, 0.0, 3.67]:
		_box(_world, Vector3(0.58, 0.50, 5.6), Vector3(x, -0.53, 0.42), sides.darkened(0.14))
		_box(_world, Vector3(0.83, 0.12, 0.76), Vector3(x, -0.35, 3.14), stone)
	for cell: Vector2i in _battle.obstacles:
		var at := _world_position(cell)
		_box(_world, Vector3(0.94, 0.13, 0.35), at + Vector3.UP * 0.07, sides)
		var post := _box(_world, Vector3(0.87, 0.29, 0.27), at + Vector3.UP * 0.24, stone)
		var crown := _box(_world, Vector3(0.94, 0.08, 0.31), at + Vector3.UP * 0.42, deck)
		if weathered:
			post.material_override = stones[2]
			crown.material_override = stones[0]
	if connected_bridgehead:
		_build_bridge_approach(-1.0, stones)
		_build_bridge_approach(1.0, stones)
		_build_bank_shelter(Vector3(-7.22, -0.49, -2.52))
		_box(_world, Vector3(10.72, 0.17, 0.29), Vector3(0, -0.13, 3.24), sides.darkened(0.17))
		for column in range(15):
			var lip := _box(_world, Vector3(0.705, 0.105, 0.23), Vector3((column - 7) * 0.72, 0, 3.25), deck)
			lip.material_override = stones[column % stones.size()]


func _build_staggered_paving(stones: Array[ShaderMaterial]) -> void:
	for row in range(10):
		var left := -DECK_END
		var column := 0
		while left < DECK_END:
			var width: float = PAVING_WIDTHS[(column * 3 + row * 2) % PAVING_WIDTHS.size()]
			if column == 0 and row % 2 == 1:
				width *= 0.53
			if DECK_END - left < width + 0.31:
				width = DECK_END - left
			var depth := 0.64
			var at := Vector3(left + width * 0.5, -0.046 + 0.003 * ((column + row) % 3), (row - 4.5) * depth)
			var slab := _box(_world, Vector3(width - 0.024, 0.076, depth - 0.018), at, Color.WHITE)
			slab.material_override = stones[(column * 2 + row * 5 + (column * row) % 2) % stones.size()]
			left += width
			column += 1


func _build_bridge_approach(direction: float, stones: Array[ShaderMaterial]) -> void:
	var bank := ShaderMaterial.new()
	bank.shader = STONE_SHADER
	bank.set_shader_parameter("stone", Color("#746b4d"))
	var ledge := _box(_world, Vector3(3.7, 0.70, 7.12), Vector3(direction * 8.42, -0.88, -0.22), Color.WHITE)
	ledge.material_override = bank
	var river_rock := SphereMesh.new()
	river_rock.radial_segments = 7
	river_rock.rings = 3
	for offset: Vector3 in [Vector3(6.81, -0.56, 3.27), Vector3(7.36, -0.62, 3.50), Vector3(8.18, -0.65, 3.39)]:
		var rock := _part(_world, river_rock, Vector3(direction * offset.x, offset.y, offset.z), Color.WHITE)
		rock.scale = Vector3(0.93, 0.52, 0.66)
		rock.rotation.y = offset.x * direction
		rock.material_override = stones[2]
	_build_bridge_steps(direction, stones)


func _build_bridge_steps(direction: float, stones: Array[ShaderMaterial]) -> void:
	# Paving and steps sit beyond the playable hexes on both banks.
	for step in range(4):
		var x := DECK_END + (step + 0.5) * 0.33
		var y := -0.11 - float(step) * 0.12
		var riser := _box(_world, Vector3(0.331, 0.55, 3.60), Vector3(direction * x, y - 0.22, 0), Color.WHITE)
		riser.material_override = stones[1]
		for section in range(6):
			var z := (section - 2.5) * 0.60
			var tread := _box(_world, Vector3(0.325, 0.095, 0.585), Vector3(direction * x, y + 0.051, z), Color.WHITE)
			tread.material_override = stones[(step + section * 2) % stones.size()]
	for column in range(5):
		for row in range(6):
			var x := APPROACH_END + (column + 0.5) * 0.68 + (row % 2) * 0.09
			var paving := _box(_world, Vector3(0.669, 0.085, 0.58), Vector3(direction * x, -0.485, (row - 2.5) * 0.60), Color.WHITE)
			paving.material_override = stones[(column * 2 + row) % stones.size()]

	# Low stone cheeks turn the broad parapet into a visible entrance.
	for flank: float in [-1.0, 1.0]:
		var stone := Color("#737568")
		for step in range(4):
			var x := direction * (DECK_END + (step + 0.5) * 0.33)
			var crown := 0.19 - float(step) * 0.12
			_box(_world, Vector3(0.33, 0.48, 0.30), Vector3(x, crown - 0.24, flank * 1.91), stone)
			_box(_world, Vector3(0.329, 0.10, 0.35), Vector3(x, crown, flank * 1.91), stone.lightened(0.14))
		_box(_world, Vector3(0.38, 0.51, 0.38), Vector3(direction * 6.91, -0.235, flank * 1.91), stone)
		_box(_world, Vector3(0.44, 0.11, 0.44), Vector3(direction * 6.91, 0.045, flank * 1.91), stone.lightened(0.18))


func _build_bank_shelter(origin: Vector3) -> void:
	var wood := Color("#564639")
	var stone := Color("#838274")
	_box(_world, Vector3(2.26, 0.14, 1.25), origin + Vector3(0, 0.06, 0), stone)
	for x: float in [-0.91, 0.91]:
		for z: float in [-0.50, 0.50]:
			_box(_world, Vector3(0.22, 0.16, 0.22), origin + Vector3(x, 0.14, z), stone)
			_box(_world, Vector3(0.14, 1.42, 0.14), origin + Vector3(x, 0.85, z), wood)
	for z: float in [-0.50, 0.50]:
		_box(_world, Vector3(2.21, 0.14, 0.17), origin + Vector3(0, 1.48, z), wood)
	_build_bank_shelter_roof(origin, Color("#3c5d59"))


func _build_bank_shelter_roof(origin: Vector3, tiles: Color) -> void:
	for slope: float in [-1.0, 1.0]:
		for column in range(14):
			var x := (column - 6.5) * 0.171
			var roof := _box(_world, Vector3(0.175, 0.105, 0.85), origin + Vector3(x, 1.69, slope * 0.36), tiles.lightened((column % 4) * 0.041))
			roof.rotation.x = slope * 0.45
	_box(_world, Vector3(2.52, 0.11, 0.14), origin + Vector3(0, 1.92, 0), tiles.darkened(0.18))
