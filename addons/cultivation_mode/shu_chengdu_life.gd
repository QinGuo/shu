extends Node2D
## District work poses and props respond to committed EngineSession choices.

const Districts := preload("res://addons/cultivation_mode/shu_chengdu_districts.gd")
const WORK := "res://assets/art/town_npc_work/catalog.json"
const PAINTED := "res://assets/art/town_npc_painted/catalog.json"
const CAT := preload("res://assets/art/ambient_life/orange-cat-painterly-v2.png")
const CAT_POSES := "res://assets/art/ambient_life/orange-cat-layout-v2.json"
const CAT_SOURCE := "res://assets/art/ambient_life/source.json"
const SCRIPT_FONT := preload("res://assets/fonts/ShuChengduDistrictSerif.ttf")
const INK := Color("#655544")
const PAPER := Color("#eee2bc")

var _walker: Control
var _profile: Dictionary
var _actor: Sprite2D
var _frames: Array[Dictionary] = []
var _work: Array = []
var _offer: Array = []
var _frame := -1
var _focus := Vector2.ZERO
var _body := Vector2.ZERO
var _clock := -1.0
var _chosen := -1
var _choice_time := -1.0
var _foreground := false
var _route_mark := -1
var _lantern_location := -1
var _trial_complete := false
var _local_flags: Dictionary


func install(walker: Control, profile: Dictionary, state: Dictionary, portraits: Dictionary, include_actor: bool = true) -> void:
	_walker = walker
	_profile = profile
	_focus = Districts.life_point(walker.scene_id, profile.focus)
	_foreground = state.event.get("id", "") == Districts.life_event(walker.scene_id)
	_track_choice(state)
	var flags: Dictionary = state.flags
	_trial_complete = flags.get("ferry_light_tested", false)
	if flags.get("ferry_light_marked", false):
		_route_mark = 1 if flags.get("ferry_light_knot", false) else 0
	if flags.get("ferry_light_closed", false):
		_lantern_location = 1 if flags.get("ferry_light_pillar", false) else 0
	_local_flags = flags
	if include_actor and not profile.body.is_empty():
		_body = Districts.life_point(walker.scene_id, profile.body)
		_load_actor(str(profile.art), portraits)
	walker.add_child(self)
	walker.move_child(self, walker._actors.get_index())
	_present()


func _track_choice(state: Dictionary) -> void:
	var stamp := ""
	var event_id := Districts.life_event(_walker.scene_id)
	for index: int in range(_profile.options.size()):
		var flag := event_id + "_" + str(_profile.options[index].id)
		if bool(state.flags.get(flag, false)):
			_chosen = index
			stamp = "%s:%d" % [flag, int(state.counts.get(flag, 0))]
			break
	var memory: Dictionary = _walker.visual_state.get("daily_life", {})
	var previous: Dictionary = memory.get(event_id, {})
	if not stamp.is_empty() and stamp != previous.get("stamp", "") and bool(previous.get("foreground", false)):
		_choice_time = float(_walker.visual_state.elapsed)
	elif stamp == previous.get("stamp", ""):
		_choice_time = float(previous.get("choice_time", -1.0))
	memory[event_id] = {"stamp": stamp, "foreground": _foreground, "choice_time": _choice_time}
	_walker.visual_state.daily_life = memory


func _load_actor(art: String, portraits: Dictionary) -> void:
	if art == "cat":
		var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CAT_POSES))
		for pose: Dictionary in source.frames:
			var crop: Array = pose.region
			_add_frame(CAT, Rect2(crop[0], crop[1], crop[2], crop[3]),
				_point(pose.pivot), 48.0 / float(pose.opaque_bounds[2]))
		_work = [0, 0, 1, 2, 0]
		_offer = [3, 4]
	elif art.begins_with("resident/"):
		var image := load(str(portraits[_profile.speaker].portrait)) as Texture2D
		var dimensions := image.get_size()
		_add_frame(image, Rect2(Vector2.ZERO, dimensions), Vector2(dimensions.x * 0.5, dimensions.y), 72.0 / dimensions.y)
		_work = [0]
		_offer = [0]
	else:
		var parts := art.split("/")
		var source_path := WORK if parts[0] == "work" else PAINTED
		var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(source_path))
		var entry: Dictionary = catalog.characters[parts[1]]
		var metadata: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(entry.metadata))
		var image := load(str(entry.path)) as Texture2D
		var cell := _point(metadata.cell_size)
		for index: int in range(metadata.poses.size()):
			_add_frame(image, Rect2(Vector2(cell.x * index, 0), cell),
				_point(metadata.foot_anchor), 71.0 / float(metadata.poses[index].packed_bounds[3]))
		_work = metadata.get("actions", {}).get("work", [0, 2, 0, 3])
		_offer = metadata.get("actions", {}).get("offer", [0])
	_actor = Sprite2D.new()
	_actor.name = "DistrictResident"
	_actor.centered = false
	_actor.position = _body
	_actor.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_actor.modulate = Color(0.96, 0.94, 0.88)
	add_child(_actor)


func _add_frame(image: Texture2D, crop: Rect2, foot: Vector2, amount: float) -> void:
	var texture := AtlasTexture.new()
	texture.atlas = image
	texture.region = crop
	texture.filter_clip = true
	_frames.append({"texture": texture, "offset": -foot, "scale": amount})


func _process(_delta: float) -> void:
	_present()


func _present() -> void:
	position = _walker.logical_to_local(Vector2.ZERO)
	scale = Vector2.ONE * _walker._map_scale()
	var next_clock := float(_walker.visual_state.elapsed)
	if _clock == next_clock:
		return
	_clock = next_clock
	if is_instance_valid(_actor):
		var phase := int(floor(_clock / 1.42))
		var next: int = _work[phase % _work.size()] if _walker.dynamic else _work[0]
		if _foreground or _age() < 2.8:
			next = int(_offer[0])
		if _profile.effect == "cat" and _chosen >= 0 and not _foreground:
			var cat_poses := [3, 4, 3] if _chosen == 0 else [0, 1, 0]
			next = cat_poses[mini(2, int(_age() * 1.9))] if _walker.dynamic else cat_poses[2]
		elif _age() < 2.8 and _chosen >= 0:
			next = int(_offer[_chosen % _offer.size()])
		if next != _frame:
			_frame = next
			_actor.texture = _frames[next].texture
			_actor.offset = _frames[next].offset
			_actor.scale = Vector2.ONE * float(_frames[next].scale)
	queue_redraw()


func _age() -> float:
	return _clock - _choice_time if _walker.dynamic and _choice_time >= 0.0 else 99.0


func _draw() -> void:
	if _profile.is_empty():
		return
	if is_instance_valid(_actor):
		draw_set_transform(_body, 0.0, Vector2(1.0, 0.34))
		draw_circle(Vector2.ZERO, 14.5, Color(0.20, 0.17, 0.12, 0.20), true, -1.0, true)
	draw_set_transform(_focus)
	match str(_profile.effect):
		"bowls":
			_draw_bowls()
		"flowers":
			_draw_flowers()
		"tags":
			_draw_tags()
		"clapper":
			_draw_echo()
		"boat":
			_draw_boat()
		"ink":
			_draw_ink()
		"rope":
			_draw_rope()
		"cloth":
			_draw_cloth()
		"mulberry":
			_draw_mulberry()
		"drying_paper":
			_draw_drying_paper()
		"cash_strings":
			_draw_cash_strings()
		"chrysanthemums":
			_draw_chrysanthemums()
		"confluence":
			_draw_confluence()
		"paper_study":
			_draw_paper_study()
		"beat_study":
			_draw_beat_study()
		"stone_study":
			_draw_stone_study()
		"gate_trial":
			_draw_echo()
			if _route_mark >= 0 and _lantern_location < 0:
				_draw_gate_trial()
	_draw_neighbor_outcome()
	_draw_story_outcome()


func _draw_story_outcome() -> void:
	var receipt: Dictionary = _profile.get("story_outcome", _profile.get("outskirts_outcome", {}))
	if receipt.is_empty() or not _local_flags.get(receipt.closed, false):
		return
	var public_result := bool(_local_flags.get(receipt.variant, false))
	var point: Array = receipt.point if public_result else receipt.get("other_point", receipt.point)
	draw_set_transform(Districts.life_point(_walker.scene_id, point), -0.05)
	var inscription: String = receipt.public_label if public_result else receipt.private_label
	_draw_story_object(str(receipt.get("kind", "")), public_result)
	_draw_local_slip(inscription)
	if public_result:
		draw_line(Vector2(-38, 14), Vector2(-38, 24), Color("#8a6d46"), 2.5, true)
		draw_line(Vector2(34, 14), Vector2(34, 24), Color("#8a6d46"), 2.5, true)
	else:
		draw_line(Vector2(-22, -9), Vector2(-22, 11), Color("#ab8e61"), 1.2, true)


func _draw_story_object(kind: String, first: bool) -> void:
	match kind:
		"jiangnan":
			if first:
				draw_line(Vector2(-57, 20), Vector2(56, 20), Color("#9d7146"), 5.0, true)
				for x: int in [-49, 48]:
					draw_line(Vector2(x, 14), Vector2(x, 35), Color("#967248"), 4.0, true)
		"jinjiang_bridge":
			if first:
				draw_arc(Vector2(-37, 16), 13.0, 0.0, TAU, 21, Color("#ab865a"), 3.5, true)
				draw_arc(Vector2(35, 16), 12.0, 0.0, TAU, 21, Color("#99764f"), 3.5, true)
				draw_line(Vector2(-26, 19), Vector2(24, 14), Color("#b08c64"), 3.0, true)
		"xue_river":
			draw_rect(Rect2(-36, 9, 31, 21), Color("#ddae97"), true)
			if not first:
				draw_rect(Rect2(5, 8, 31, 22), Color("#be7361"), true)
		"yongling":
			draw_rect(Rect2(-40, 9, 36, 21), Color("#ddc286"), true)
			if first:
				draw_rect(Rect2(6, 7, 36, 22), Color("#e5d3a0"), true)
		"silk_market":
			if first:
				for x: int in [-32, 0, 32]:
					_oval(Vector2(x, 16), Vector2(13, 5), Color("#718955"))
			else:
				_oval(Vector2(2, 20), Vector2(32, 10), Color("#b08e57"))
				draw_line(Vector2(18, 9), Vector2(20, 25), Color("#d1b780"), 2.0, true)
		"jiangdu_temple":
			if first:
				var oak := Color("#735640")
				draw_rect(Rect2(-7, 13, 14, 47), oak)
				draw_line(Vector2(-12, 26), Vector2(12, 26), Color("#c6aa77"), 3.0, true)
				draw_line(Vector2(-10, 43), Vector2(10, 43), Color("#687e68"), 3.0, true)
			else:
				draw_rect(Rect2(-29, 9, 58, 22), Color("#806347"))
				draw_rect(Rect2(-25, 9, 49, 17), PAPER)
				for y: int in [13, 17, 21]:
					draw_line(Vector2(-20, y), Vector2(18, y), Color("#b49a70"), 1.1, true)
		"banqiao":
			if first:
				draw_line(Vector2(0, 16), Vector2(1, 42), Color("#795a46"), 7.0, true)
				for x: int in [-6, 6]:
					draw_arc(Vector2(x, 23), 8.0, 0, TAU, 17, Color("#c19c62"), 2.2, true)
			else:
				_oval(Vector2(0, 32), Vector2(17, 5), Color("#a87b51"))
				draw_colored_polygon(PackedVector2Array([Vector2(-16, 19), Vector2(0, 11),
					Vector2(16, 19), Vector2(12, 32), Vector2(-12, 32)]), Color("#a66c47"))
				draw_rect(Rect2(-9, 20, 18, 10), Color("#f2c779"))
		"jiuli_dike":
			if first:
				for x: int in [-15, 15]:
					draw_rect(Rect2(x - 8, 13, 16, 22), Color("#a37a50"))
					draw_line(Vector2(x - 5, 20), Vector2(x + 5, 20), Color("#d1b987"), 2.2)
			else:
				draw_rect(Rect2(-5, 12, 10, 40), Color("#617a5d"))
				draw_line(Vector2(-8, 29), Vector2(8, 29), Color("#d3c08f"), 2.5)
		"qin_terrace":
			if first:
				draw_rect(Rect2(-32, 13, 64, 18), Color("#8c6a4b"))
				draw_rect(Rect2(-28, 14, 56, 11), PAPER)
				draw_line(Vector2(-2, 15), Vector2(-2, 25), Color("#887653"), 1.4, true)
			else:
				_oval(Vector2(0, 20), Vector2(33, 9), Color("#7e665c"))
				draw_line(Vector2(-2, 13), Vector2(3, 27), Color("#d1a778"), 2.8, true)
		"yaolin":
			if first:
				for x: int in [-17, 17]:
					draw_rect(Rect2(x - 13, 10, 26, 22), PAPER)
					draw_line(Vector2(x - 8, 27), Vector2(x + 7, 15), Color("#675341"), 2.0, true)
					draw_circle(Vector2(x + 5, 17), 2.8, Color("#bf8278"))
			else:
				draw_rect(Rect2(-26, 12, 52, 20), Color("#715c56"))
				draw_rect(Rect2(-23, 14, 45, 13), PAPER)
				draw_line(Vector2(0, 13), Vector2(0, 28), Color("#a38764"), 1.8, true)
		"jiaozi_stall":
			if first:
				draw_rect(Rect2(-32, 9, 26, 17), Color("#e3d2a0"), true)
				draw_rect(Rect2(4, 10, 26, 17), Color("#c9c4a5"), true)
			else:
				draw_rect(Rect2(-28, 9, 56, 18), Color("#806347"), true)
				draw_line(Vector2(-25, 13), Vector2(25, 13), Color("#c7a67a"), 2.0, true)


func _draw_neighbor_outcome() -> void:
	var points: Array = _profile.get("neighbor_prop", [])
	if points.is_empty():
		return
	match _walker.scene_id:
		"chengdu_lanes":
			if not _local_flags.get("yard_door_closed", false):
				return
			var door_detail: Array = points[0] if _local_flags.yard_door_wedged else points[1]
			draw_set_transform(Districts.life_point(_walker.scene_id, door_detail))
			if _local_flags.yard_door_wedged:
				_oval(Vector2(0, 4), Vector2(19, 5), Color(0.19, 0.16, 0.12, 0.18))
				draw_colored_polygon(PackedVector2Array([Vector2(-15, 0), Vector2(15, -9), Vector2(15, 5)]), Color("#99714e"))
				draw_line(Vector2(-14, 0), Vector2(15, -9), Color("#d4aa73"), 2.0, true)
			else:
				draw_arc(Vector2(0, -7), 10, 0.0, TAU, 20, Color("#8b4e41"), 4.0, true)
				draw_line(Vector2(-3, -15), Vector2(-7, -25), Color("#8b4e41"), 3.0, true)
		"chengdu_willow":
			if not _local_flags.get("lamp_shadow_closed", false):
				return
			draw_set_transform(Districts.life_point(_walker.scene_id, points[0]))
			if _local_flags.lamp_shadow_signed:
				draw_line(Vector2(4, 1), Vector2(4, -39), Color("#674d3d"), 5.0, true)
				draw_colored_polygon(PackedVector2Array([Vector2(-13, -26), Vector2(3, -48), Vector2(19, -26)]), Color("#d6bd8b"))
			else:
				draw_line(Vector2(-24, 1), Vector2(27, -11), Color("#825e42"), 5.0, true)
				_oval(Vector2(-22, 1), Vector2(10, 4.5), Color("#a67a50"))
				draw_line(Vector2(16, -9), Vector2(20, -6), Color("#edcea1"), 1.6, true)
		"chengdu_garden":
			if not _local_flags.get("garden_bench_closed", false):
				return
			var seat: Array = points[0] if _local_flags.garden_bench_by_pool else points[1]
			draw_set_transform(Districts.life_point(_walker.scene_id, seat))
			_oval(Vector2(0, 2), Vector2(29, 6), Color(0.19, 0.16, 0.12, 0.21))
			for x: float in [-19.0, 17.0]:
				draw_line(Vector2(x, -16), Vector2(x - 2, 3), Color("#73523c"), 5.0, true)
			draw_colored_polygon(PackedVector2Array([Vector2(-25, -15), Vector2(-17, -22), Vector2(27, -22), Vector2(20, -15)]), Color("#b18c62"))
			draw_line(Vector2(-24, -15), Vector2(21, -15), Color("#785842"), 3.0, true)


func _oval(at: Vector2, size_at: Vector2, color: Color) -> void:
	# Draw the small props in the same projected plane as the stone and tables.
	var polygon := PackedVector2Array()
	for step in range(24):
		var angle := TAU * float(step) / 24.0
		polygon.append(at + Vector2(cos(angle), sin(angle)) * size_at)
	draw_colored_polygon(polygon, color)


func _draw_bowls() -> void:
	for index in range(3):
		var at := Vector2(float(index) * 15.0 - 15.0, 0.0)
		if _chosen == 1 or (_chosen == 0 and index < 2):
			at = Vector2(-15.0, -float(index) * 4.0)
		_oval(at + Vector2(0, 4), Vector2(6.5, 2.7), Color("#6d8779"))
		_oval(at, Vector2(8.0, 3.7), Color("#cfddc7"))
		_oval(at, Vector2(5.0, 2.5), Color("#829489"))
	if _chosen < 1:
		draw_line(Vector2(11, -5), Vector2(21, 2), INK, 1.1, true)
		draw_line(Vector2(14, -7), Vector2(24, 0), INK, 1.1, true)


func _draw_flowers() -> void:
	var sway := sin(_clock * 1.35) * (1.4 if _chosen == 0 else 4.0)
	var width := 10.0 if _chosen == 0 else 6.0
	_oval(Vector2(0, 1), Vector2(width + 3.0, 3.8), Color(0.20, 0.17, 0.12, 0.20))
	_oval(Vector2(0, -10), Vector2(width, 10.0), Color("#9e7654"))
	_oval(Vector2(0, -20), Vector2(width * 0.7, 3.0), Color("#745039"))
	for index in range(5):
		var head := Vector2(float(index - 2) * 5.0 + sway, -34.0 - float(index % 3) * 4.0)
		draw_line(Vector2(0, -20), head, Color("#647351"), 1.4, true)
		_oval(head, Vector2(4.1, 3.2), Color("#b46753") if index % 2 == 0 else PAPER)


func _draw_tags() -> void:
	for index in range(2):
		var at := Vector2(float(index) * 27.0 - 13.5, 0.0)
		_oval(at, Vector2(12.0, 6.0), Color("#8c6748"))
		_oval(at + Vector2(0, -1), Vector2(10.0, 4.5), Color("#c18d57"))
		for seed in range(4):
			var p := at + Vector2(float(seed) * 4.1 - 5.0, sin(float(seed)) * 2.0 - 1.0)
			draw_line(p, p + Vector2(3, -1.4), Color("#785337"), 1.6, true)
		if _chosen >= 0:
			var label_at := at + Vector2(-9, -18)
			draw_rect(Rect2(label_at, Vector2(18, 11)), PAPER)
			draw_string(SCRIPT_FONT, label_at + Vector2(4, 9), "陈" if index == 0 else "桂", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, INK)
	if _chosen == 1:
		draw_arc(Vector2(-20, -8), 3, 0, TAU, 12, Color("#a14e3f"), 1.1, true)


func _draw_echo() -> void:
	var age := _age()
	var phase := fmod(_clock, 7.8) if age > 2.8 else age + 0.15
	for index in range(3):
		var pulse: float = phase - [0.0, 0.30, 0.86][index]
		if pulse < 0.0 or pulse > 0.74:
			continue
		var heavy := index == (0 if _chosen == 1 and age < 2.8 else 2)
		var radius := 6.0 + pulse * (39.0 if heavy else 24.0)
		draw_arc(Vector2(0, -34), radius, -1.4, 0.8, 24,
			Color(0.64, 0.48, 0.31, 0.39 * (1.0 - pulse / 0.74)), 1.5, true)


func _draw_boat() -> void:
	var wave := fmod(_clock * 0.38, 1.0)
	var p := Vector2(-12, -5) if _chosen != 1 else Vector2(-46, 16)
	var path := Vector2(-98, -43) if _chosen == 0 else Vector2(-31, 11)
	var progress := smoothstep(0.0, 4.3, _age())
	if _chosen >= 0:
		p += path * progress
	draw_set_transform(_focus + p, 0.18 * sin(_clock * 1.2) if _chosen == 1 else 0.0)
	_oval(Vector2(-1, 1), Vector2(15.0 + wave * 12, 2.0), Color(0.86, 0.92, 0.80, 0.18 - wave * 0.09))
	if _chosen >= 0:
		draw_colored_polygon(PackedVector2Array([Vector2(-12, -2), Vector2(0, 3), Vector2(11, -3), Vector2(0, -9)]), PAPER)
		draw_line(Vector2(-10, -1), Vector2(2, 1), Color("#9f8963"), 1.0, true)


func _draw_ink() -> void:
	draw_set_transform(_focus, -0.08)
	draw_rect(Rect2(-25, -7, 50, 15), Color("#ab8b5d"))
	draw_rect(Rect2(-23, -11, 45, 14), PAPER)
	var line: String = ["风翻竹页", "影过石阶", "钟落纸窗"][_chosen + 1]
	draw_string(SCRIPT_FONT, Vector2(-19, 0), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, INK)
	draw_circle(Vector2(23, -5), 4, Color("#574b42"), true, -1.0, true)


func _draw_rope() -> void:
	var pull := smoothstep(0.0, 2.1, _age())
	var droop := 4.0 if _chosen < 0 else (7.5 if _chosen == 0 else 2.5)
	var bow := Vector2(65.0, -36.0 + pull * (7.0 if _chosen == 0 else -5.0))
	var center := bow * 0.5 + Vector2(0.0, droop + sin(_clock * 1.3) * 2.2)
	draw_polyline(PackedVector2Array([Vector2.ZERO, center, bow]), Color("#796044"), 2.4, true)
	draw_circle(Vector2.ZERO, 2.8, Color("#a28457"), true, -1.0, true)
	if _chosen >= 0:
		var wave := fmod(_clock * 0.38, 1.0)
		_oval(bow, Vector2(13.0 + wave * 8.0, 2.0), Color(0.91, 0.91, 0.74, 0.17))


func _draw_cloth() -> void:
	var swing := sin(_clock * 1.6) * 0.10
	draw_set_transform(_focus, swing)
	draw_line(Vector2(-23, -19), Vector2(23, -19), Color("#785942"), 2.4, true)
	var linen := Color("#496681") if _chosen == 0 else Color("#e3d2aa")
	var thread := Color("#e4dfc3") if _chosen == 0 else Color("#9e4e47")
	draw_colored_polygon(PackedVector2Array([Vector2(-18, -18), Vector2(18, -18), Vector2(19, 1), Vector2(-17, 4)]), linen)
	for x in range(-14, 16, 6):
		if _chosen >= 0:
			draw_polyline(PackedVector2Array([Vector2(x, -8), Vector2(x + 3, -5), Vector2(x + 6, -8)]), thread, 1.25, true)
	draw_line(Vector2(-18, 0), Vector2(19, -2), thread.darkened(0.24), 1.1, true)


func _draw_mulberry() -> void:
	_oval(Vector2.ZERO, Vector2(23, 9), Color("#967348"))
	_oval(Vector2(0, -2), Vector2(20, 7), Color("#be945c"))
	for index in 3:
		var leaf := Vector2(index * 10 - 10, -5 - index * 2)
		if _chosen == 0:
			leaf.x *= 0.4
		_oval(leaf, Vector2(7, 3.8), Color("#738c59") if index % 2 == 0 else Color("#526b48"))
		if _chosen == 1:
			draw_line(leaf, leaf + Vector2(4, 5), Color("#e6cd91"), 1.2, true)


func _draw_drying_paper() -> void:
	var height := -28.0 if _chosen == 0 else -20.0
	draw_line(Vector2(-28, height), Vector2(28, height), Color("#8a6746"), 2.5, true)
	var sheet := Color("#e3d5ad") if _chosen == 1 else PAPER
	draw_rect(Rect2(-18, height + 3.0, 36, 27), sheet)
	for x: int in [-12, 12]:
		draw_line(Vector2(x, height - 3.0), Vector2(x, height + 8.0), Color("#997450"), 2.5, true)


func _draw_cash_strings() -> void:
	for row in 2:
		var y := -14.0 + row * (14.0 if _chosen == 0 else 8.0)
		draw_line(Vector2(-23, y), Vector2(21, y), Color("#a9814e"), 1.6, true)
		for index in 5:
			var x := -15.0 + 7.0 * index
			var radius := 3.4 if _chosen != 0 or row == 0 else 2.3
			draw_circle(Vector2(x, y), radius, Color("#5d5548"), false, 1.5, true)


func _draw_chrysanthemums() -> void:
	var stem := Vector2(-6.0 if _chosen == 0 else 6.0, -13.0 if _chosen == 0 else -5.0)
	_oval(stem + Vector2(0, 5), Vector2(16.0, 5.5), Color("#876a45"))
	_oval(stem, Vector2(13.0, 4.4), Color("#ae8550"))
	for index in range(5):
		var bloom := stem + Vector2(float(index - 2) * 5, -10.0 - float(index % 3) * 5.0)
		draw_line(stem, bloom, Color("#647046"), 1.5, true)
		for petal in range(6):
			var angle := float(petal) * TAU / 6.0
			draw_circle(bloom + Vector2.from_angle(angle) * 3.0, 2.4, Color("#d7a84d"), true, -1.0, true)
		draw_circle(bloom, 1.6, Color("#f1d68b"), true, -1.0, true)
	if _route_mark >= 0:
		_draw_route_mark(stem + Vector2(13, -1))


func _draw_route_mark(at: Vector2) -> void:
	if _route_mark == 1:
		draw_line(at, at + Vector2(1, 18), Color("#a34f3e"), 2.2, true)
		for height: int in [9, 15]:
			_oval(at + Vector2(1, height), Vector2(3.5, 2.3), Color("#b2533c"))
	else:
		draw_colored_polygon(PackedVector2Array([at, at + Vector2(12, 0), at + Vector2(13, 16),
			at + Vector2(7, 11), at + Vector2(2, 17)]), Color("#e3bc60"))


func _draw_confluence() -> void:
	draw_set_transform(_focus, -0.12)
	draw_rect(Rect2(-22, -11, 45, 22), Color("#947854"))
	draw_rect(Rect2(-20, -9, 41, 18), PAPER)
	draw_polyline(PackedVector2Array([Vector2(-17, -6), Vector2(-4, -1), Vector2(6, 2), Vector2(15, 6)]),
		Color("#486a6b") if _chosen != 1 else Color("#96a69c"), 2.2, true)
	draw_polyline(PackedVector2Array([Vector2(-11, 6), Vector2(-4, 5), Vector2(6, 2)]),
		Color("#486a6b") if _chosen != 0 else Color("#96a69c"), 2.2, true)
	if _lantern_location < 0:
		return
	var mount: Array = _profile.pillar if _lantern_location == 1 else _profile.steps
	_draw_lantern(Districts.life_point(_walker.scene_id, mount), true)


func _draw_gate_trial() -> void:
	if not _trial_complete:
		_draw_lantern(Districts.life_point(_walker.scene_id, _profile.trial_low), false)
	var high := Districts.life_point(_walker.scene_id, _profile.trial_high)
	if _trial_complete:
		_draw_lantern(high, false)
	else:
		draw_circle(high, 5.0, Color("#79513b"), false, 2.0, true)


func _draw_lantern(at: Vector2, with_mark: bool) -> void:
	draw_set_transform(at)
	var glow := 0.90 + sin(_clock * 2.1) * 0.10
	for layer: int in range(5, 0, -1):
		draw_circle(Vector2(0, 15), float(layer) * 5.0 + 8.0, Color(0.98, 0.70, 0.29, 0.035 * glow), true, -1.0, true)
	draw_polyline(PackedVector2Array([Vector2(-5, 8), Vector2(-5, 3), Vector2(0, 0),
		Vector2(5, 3), Vector2(5, 8)]), Color("#634a37"), 2.0, true)
	draw_rect(Rect2(-9, 8, 18, 18), Color("#80513d"))
	draw_rect(Rect2(-7, 10, 14, 14), Color("#f1c16a"))
	draw_line(Vector2(-3, 10), Vector2(-3, 24), Color("#c48d4d"), 0.9, true)
	draw_line(Vector2(3, 10), Vector2(3, 24), Color("#c48d4d"), 0.9, true)
	if with_mark:
		_draw_route_mark(Vector2(8, 26))


func _draw_paper_study() -> void:
	draw_set_transform(_focus, -0.05 if _chosen != 1 else 0.09)
	var title: String = _profile.titles[_chosen + 1]
	var readable := false
	match _walker.scene_id:
		"chengdu_west_gate":
			readable = _local_flags.get("rain_page_collected", false)
			if readable:
				title = "修门记已拾"
		"chengdu_qingyang":
			readable = _local_flags.get("rain_page_protected", false)
			if readable:
				title = "摹下雨边" if _local_flags.rain_page_traced else "原纸留白"
		"chengdu_baihua":
			readable = _local_flags.get("rain_page_dry", false)
			if readable:
				title = "辛家先到"
		"chengdu_wuhou":
			readable = _local_flags.get("rain_page_closed", false)
			if readable:
				title = "廊下翻阅" if _local_flags.rain_page_posted else "簿中留白"
	draw_rect(Rect2(-39, -14, 80, 28), Color("#8a7354"))
	draw_rect(Rect2(-37, -17, 75, 27), PAPER if readable else Color("#ccbf9a"))
	if _local_flags.get("rain_page_traced", false) and readable:
		draw_polyline(PackedVector2Array([Vector2(-35, 4), Vector2(-25, 2), Vector2(-11, 5),
			Vector2(-3, 3), Vector2(14, 6), Vector2(31, 4)]), Color("#7c927d"), 1.0, true)
	draw_string(SCRIPT_FONT, Vector2(-33, 0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)


func _draw_beat_study() -> void:
	draw_set_transform(_focus, 0.08 if _chosen == 1 else -0.08)
	var display: String = _profile.titles[_chosen + 1]
	if _walker.scene_id == "chengdu_fuchun" and _local_flags.get("beat_note_learned", false):
		display = "轻轻重"
	elif _walker.scene_id == "chengdu_wanli" and _local_flags.get("beat_note_closed", false):
		display = "桥边合练" if _local_flags.beat_note_public else "三折入袋"
	_draw_local_slip(display)
	if _local_flags.get("beat_note_learned", false):
		for mark in range(3):
			var at := Vector2(10.0 * mark - 13.0, 13.0)
			draw_circle(at, 3.6 if mark == 2 else 1.8, Color("#775340"), true, -1.0, true)


func _draw_stone_study() -> void:
	draw_set_transform(_focus, -0.04 if _chosen != 1 else 0.10)
	var display: String = _profile.titles[_chosen + 1]
	if _walker.scene_id == "chengdu_dongyu" and _local_flags.get("stone_note_ready", false):
		display = "缺笔留圈"
	elif _walker.scene_id == "chengdu_tongjin" and _local_flags.get("stone_note_closed", false):
		display = "原样待考" if _local_flags.stone_note_cautious else "空砖临写"
	_draw_local_slip(display)
	draw_arc(Vector2(29, 9), 4.0, 0.2, 6.0, 15, Color("#7e4e3b"), 1.1, true)


func _draw_local_slip(label: String) -> void:
	draw_rect(Rect2(-37, -14, 75, 30), Color("#967851"))
	draw_rect(Rect2(-35, -15, 70, 28), PAPER)
	draw_string(SCRIPT_FONT, Vector2(-29, 5), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)


static func _point(value: Array) -> Vector2:
	return Vector2(float(value[0]), float(value[1]))
