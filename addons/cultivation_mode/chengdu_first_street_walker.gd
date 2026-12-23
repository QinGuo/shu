extends "res://addons/cultivation_mode/chengdu_southgate_walker.gd"
## A northward art tile in the same map; old art and actor coordinates stay local.
const NORTH = preload("res://assets/art/chengdu_first_street_20261114/north.png")
const SEAM = preload("res://addons/cultivation_mode/chengdu_first_street_seam.gdshader")
const JOIN = preload("res://addons/cultivation_mode/chengdu_first_street_join.gdshader")
const StreetAtmosphere = preload("res://addons/cultivation_mode/chengdu_first_street_atmosphere.gd")
const StreetStage = preload("res://addons/cultivation_mode/chengdu_first_street_stage.gd")
const StreetShadows = preload("res://addons/cultivation_mode/chengdu_first_street_shadows.gd")
const STREET_LAYOUT = "res://assets/data/chengdu-first-street-layout.json"
const INTERACTIONS = "res://assets/data/chengdu-first-street-interactions.json"
const RESIDENT_HEIGHTS := "res://assets/data/chengdu-first-street-residents.json"
const STREET_ROAMING := "res://assets/data/chengdu-first-street-roaming.json"
const StreetResidents := preload("res://addons/cultivation_mode/shu_qiantang_residents.gd")
const CONVERSATION_SOURCE = "res://assets/data/chengdu-first-street-conversations-source.json"
const SEAM_DATA = "res://assets/data/chengdu-first-street-seam.json"
var _street_interactions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(INTERACTIONS))
var _north: TextureRect
var _join: TextureRect
var _join_origin: Vector2
var _join_size: Vector2
var _street_font: Font
var navigation_overlay: Node2D
var _notices: Node2D
var _street_atmosphere: Node2D
const Notices = preload("res://addons/cultivation_mode/chengdu_first_street_notices.gd")
signal cook_talk_requested
var _pending_cook_talk := false
var _roaming: StreetResidents
var _roaming_by_id: Dictionary = {}
var _approaching_resident := ""
var _tea_served := false

func set_navigation_review(state: Dictionary) -> void:
	if navigation_overlay == null:
		navigation_overlay = preload("res://addons/cultivation_mode/chengdu_first_street_navigation_overlay.gd").new()
		navigation_overlay.name = "NavigationReview"
		add_child(navigation_overlay)
		navigation_overlay.setup(self,state,_street_font)
	else:
		navigation_overlay.set_enabled(bool(state.enabled))

func _gui_input(event: InputEvent) -> void:
	if navigation_overlay != null and navigation_overlay.visible and event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			navigation_overlay.probe(local_to_logical(event.position))
			accept_event()
			return
	if event is InputEventMouseMotion:
		var person := _painted_citizen_at(local_to_logical(event.position))
		tooltip_text = str(person.name) + " · " + str(person.occupation) if not person.is_empty() else ""
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _current():
		_pending_cook_talk=false
		var bench: Dictionary = definition.interactions.get("opera_bench", {})
		if release_exploration and not bench.is_empty():
			var anchor := Vector2(bench.position[0], bench.position[1])
			var prop := Rect2(anchor + Vector2(25, -38), Vector2(45, 28))
			if prop.has_point(local_to_logical(event.position)):
				_world_press(event, anchor)
				return
		var world_point := local_to_logical(event.position)
		var resident := _resident_at(world_point)
		if not resident.is_empty():
			_request_interaction(resident)
			accept_event()
			return
		var person := _painted_citizen_at(world_point)
		if not person.is_empty():
			_clear_keyboard()
			cancel_walk()
			if str(person.id)=="cook" and dynamic and life.citizens.luo.valid and life.citizens.noodle.phase=="cooldown":
				if player_position.distance_to(life.citizens.people.cook.point)<=float(life.citizens.luo.config.greet_distance):
					cook_talk_requested.emit()
				else:
					var at: Array=life.citizens.luo.config.talk_spot
					_pending_cook_talk=walk_only(Vector2(at[0],at[1]))
				accept_event()
				return
			if dynamic:
				life.citizens.notice(str(person.id),player_position)
				_stage.present_life(life)
			feedback.emit(str(person.name) + " · " + str(person.occupation) + "  " + str(_stage.painted_citizens[str(person.id)].activity))
			accept_event()
			return
	super._gui_input(event)

func _painted_citizen_at(point: Vector2) -> Dictionary:
	if _stage == null: return {}
	var found: Dictionary = {}
	# The closest foreground feet win where two standing silhouettes overlap.
	for citizen: Node3D in _stage.painted_citizens.values():
		if citizen.hit_rect().has_point(point) and (found.is_empty() or float(citizen.live_point.y) > float(found.get("live_y",-INF))):
			found = citizen.profile.duplicate(true)
			found.live_y = citizen.live_point.y
			found.activity = citizen.activity
	return found

func _painting_origin() -> Vector2:
	return Vector2(0,800)

func _world_size() -> Vector2:
	return Vector2(1536,1824)

func _create_stage() -> Node:
	return StreetStage.new()

func _create_shadows() -> Node2D:
	return StreetShadows.new()

func setup(host: RefCounted, map_id: String, map: Dictionary, font: Font, enabled: bool) -> void:
	var flags: Dictionary = host.snapshot().flags
	if not flags.get("pair_invited", false) or flags.get("pair_done", false):
		map = map.duplicate(true)
		map.interactions.erase("pair_crossing")
	if flags.get("letters_done", false) and map.interactions.has("letters_gate"):
		map = map.duplicate(true)
		map.interactions.erase("letters_gate")
	_street_font = font
	super.setup(host,map_id,map,font,enabled)
	_north = TextureRect.new()
	_north.name = "FirstStreetPainting"
	_north.texture = NORTH
	_north.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_north.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = SEAM
	var seam: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SEAM_DATA))
	material.set_shader_parameter("join_y",PackedFloat32Array(seam.boundary_y))
	_north.material = material
	add_child(_north)
	move_child(_north,_paint.get_index()+1)
	var repair: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(STREET_LAYOUT)).join_repair
	_join_origin = Vector2(repair.origin[0],repair.origin[1])
	_join_size = Vector2(repair.size[0],repair.size[1])
	_join = TextureRect.new()
	_join.name = "FirstStreetJoinRepair"
	_join.texture = load(repair.resource)
	_join.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_join.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var join_material := ShaderMaterial.new()
	join_material.shader = JOIN
	join_material.set_shader_parameter("patch_origin",_join_origin)
	join_material.set_shader_parameter("patch_size",_join_size)
	join_material.set_shader_parameter("bounds",Vector4(repair.bounds[0],repair.bounds[1],repair.bounds[2],repair.bounds[3]))
	join_material.set_shader_parameter("keep_original_tea",Vector4(repair.keep_original_tea[0],repair.keep_original_tea[1],repair.keep_original_tea[2],repair.keep_original_tea[3]))
	join_material.set_shader_parameter("feather",float(repair.feather))
	_join.material = join_material
	add_child(_join)
	move_child(_join,_north.get_index()+1)
	_street_atmosphere = StreetAtmosphere.new()
	_street_atmosphere.name = "StreetAtmosphere"
	add_child(_street_atmosphere)
	move_child(_street_atmosphere, _shadows.get_index())
	_street_atmosphere.setup(self, material, join_material)
	_notices = Notices.new()
	_notices.walker = self
	_notices.font = _street_font
	add_child(_notices)
	_present()

func _present() -> void:
	if _roaming != null:
		if not _tea_served:
			var keeper: Dictionary = _roaming_by_id.dock_keeper
			keeper.wait = maxf(float(keeper.wait), 1.0)
		_roaming.advance(float(visual_state.elapsed), player_position, _approaching_resident)
	if _stage != null and _stage.actors.has("player"):
		var depth_t := clampf(inverse_lerp(450.0, 1750.0, player_position.y), 0.0, 1.0)
		var p_scale := lerpf(1.18, 1.40, depth_t)
		(_stage.actors.player as Node3D).scale = Vector3.ONE * p_scale
	super._present()
	if _north!=null:
		_north.position = _map_offset()
		_north.size = Vector2(1536,1024)*_map_scale()
	if _join!=null:
		_join.position = logical_to_local(_join_origin)
		_join.size = _join_size*_map_scale()
	if _street_atmosphere != null:
		_street_atmosphere.present(self)
		_actors.self_modulate = _street_atmosphere.actor_tint()
		_shadows.set_paper_tint(_street_atmosphere.paper_tint())
	if navigation_overlay != null:
		navigation_overlay.refresh()
	if _notices != null:_notices.queue_redraw()

func audit() -> Dictionary:
	var result := super.audit()
	result["old_painting_origin"] = _painting_origin()
	result["north_tile"] = _north!=null
	return result

func _marker_offset(id: String) -> Vector2:
	if id == "letters_gate":
		return Vector2(5, -48)
	if _stage.street_residents.has(id):
		return Vector2(-34, -float(_stage.street_residents[id].height) - 32.0)
	if release_exploration and id == "opera_bench":
		return Vector2(-105, -90)
	if _street_interactions.marker_offsets.has(id):
		var offset: Array = _street_interactions.marker_offsets[id]
		return Vector2(offset[0],offset[1])
	return super._marker_offset(id)

func install_street_roaming() -> void:
	_tea_served = bool(session.snapshot().flags.get("dock_keeper_met", false))
	var layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(STREET_ROAMING))
	_roaming = visual_state.get("first_street_roaming")
	if _roaming == null:
		var heights: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(RESIDENT_HEIGHTS))
		for profile: Dictionary in layout.people:
			if heights.has(profile.id):
				profile.height = heights[profile.id]
			profile.home = definition.interactions[profile.id].position
			profile.areas = [profile.area]
			profile.opening_goal = layout.destinations[profile.area][1]
			profile.return_home = true
		_roaming = StreetResidents.new()
		_roaming.setup(float(visual_state.elapsed), layout, definition, navigation)
		visual_state.first_street_roaming = _roaming
	else:
		_roaming.navigation = navigation
	for person: Dictionary in _roaming.people:
		_roaming_by_id[person.profile.id] = person
	_stage.install_street_roaming(_roaming_by_id)
	_present()


func resident_foot(id: String) -> Vector2:
	return _roaming_by_id[id].foot if _roaming_by_id.has(id) else Vector2.INF


func _interaction_point(id: String) -> Vector2:
	var foot := resident_foot(id)
	return foot if foot.is_finite() else super._interaction_point(id)


func _resident_at(point: Vector2) -> String:
	var selected := ""
	var depth := -INF
	for id: String in _roaming_by_id:
		var person: Dictionary = _roaming_by_id[id]
		var foot: Vector2 = person.foot
		if id == "dock_keeper":
			foot = _stage.keeper_visual_foot()
		var height := float(person.profile.get("height", 65))
		var shape := Rect2(foot - Vector2(height * 0.29, height), Vector2(height * 0.58, height + 4.0))
		if foot.y > depth and shape.has_point(point):
			selected = id
			depth = foot.y
	return selected


func _request_interaction(id: String) -> void:
	if not _roaming_by_id.has(id):
		super._request_interaction(id)
		return
	if not _current():
		return
	_clear_input()
	cancel_walk()
	var radius := float(definition.interactions[id].radius)
	route.assign(navigation.route(player_position, _interaction_point(id), radius - 2.0))
	if route.is_empty():
		feedback.emit("那里走不到。")
		return
	_approaching_resident = id
	pending_target = id


func click_at(point: Vector2) -> bool:
	var walking := super.click_at(point)
	if _roaming_by_id.has(pending_target):
		_approaching_resident = pending_target
	return walking


func _process(delta: float) -> void:
	if _street_atmosphere != null:
		_street_atmosphere.advance(delta)
	super._process(delta)
	if not _current():
		tooltip_text = ""
		return
	if _pending_cook_talk and route.is_empty():
		_pending_cook_talk=false
		if player_position.distance_to(life.citizens.people.cook.point)<=float(life.citizens.luo.config.greet_distance):cook_talk_requested.emit()
	var person := _painted_citizen_at(local_to_logical(get_local_mouse_position()))
	tooltip_text = str(person.name)+" · "+str(person.occupation)+"\n"+str(person.activity) if not person.is_empty() else ""

func cancel_walk() -> void:
	_approaching_resident = ""
	super.cancel_walk()
	_pending_cook_talk = false
