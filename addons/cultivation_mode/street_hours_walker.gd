extends "res://addons/cultivation_mode/painted_town_walker.gd"

const TimePresenter := preload("res://scripts/environment_presenter.gd")
const Walks := preload("res://addons/cultivation_mode/walks_contract.gd")
const Grade := preload("res://addons/cultivation_mode/street_time_grade.gdshader")
const STREET_TIME := {
	"mao": {"brightness": 0.78, "world_tint": Color("#c4d5ed"), "sky_tint": Color("#ffdbc7"), "sky_strength": 0.47},
	"chen": {"brightness": 0.94, "world_tint": Color("#f0f6ff"), "sky_tint": Color("#ffe9ce"), "sky_strength": 0.30},
	"si": {"brightness": 0.99, "world_tint": Color("#f8fbff")},
	"wu": {"brightness": 1.0},
	"shen": {"brightness": 0.87, "world_tint": Color("#ffe3bb"), "sky_tint": Color("#ffbe8c"), "sky_strength": 0.33},
	"you": {"brightness": 0.73, "world_tint": Color("#b1c2f4"), "sky_tint": Color("#dbd7f7"), "sky_strength": 0.34},
}
const SLOT_PROFILE := {"卯时": "mao", "辰时": "chen", "巳时": "si", "午时": "wu", "申时": "shen", "酉时": "you"}

var _wall := ColorRect.new()
var _picture := TextureRect.new()
var _grade: Dictionary = {}
var _profile_id := ""
var _captions: Dictionary = {}


func add_residents(pack: Dictionary, heights: Dictionary) -> void:
	var state: Dictionary = session.call("snapshot")
	var slots: Array = pack.rules.clock.slots
	_profile_id = SLOT_PROFILE.get(slots[int(state.slot)], "wu")
	_grade = TimePresenter.compose(STREET_TIME[_profile_id], {})
	_captions = _shop_captions(pack, state)
	_install_picture()
	super.add_residents(pack, heights)


func _shop_captions(pack: Dictionary, state: Dictionary) -> Dictionary:
	var flags: Dictionary = state.flags
	if flags.empty_tray_returned:
		return {"su_ahe": "空匾已还"}
	if flags.empty_tray_carried:
		return {"su_ahe": "等还匾", "luo_songnian": "收匾"}
	if flags.herb_delivery_done:
		return {"su_ahe": "已验货"}
	var contract := Walks.new()
	var drugstore := contract.interaction(pack, "su_ahe")
	var offer := contract.window_position(state, drugstore.event_window)
	match offer:
		Walks.WindowPosition.BEFORE:
			return {"su_ahe": "未开簿"}
		Walks.WindowPosition.OPEN:
			return {"su_ahe": "收货中"}
		_:
			return {"su_ahe": "已收簿"}


func _target_label(id: String, label: String) -> String:
	if _captions.has(id):
		return label + " · " + str(_captions[id])
	return label


func _install_picture() -> void:
	_wall.color = Color("#394f48").lerp(Color("#172834"), (1.0 - float(_grade.brightness)) * 1.8)
	_wall.show_behind_parent = true
	_wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_wall)
	_wall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var material_grade := ShaderMaterial.new()
	material_grade.shader = Grade
	for parameter: String in ["brightness", "world_tint", "sky_tint", "sky_strength"]:
		material_grade.set_shader_parameter(parameter, _grade[parameter])
	_picture.texture = Painting
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.material = material_grade
	_wall.add_child(_picture)
	# Keep silhouettes readable after dusk while picking up the street color.
	var tint: Color = _grade.world_tint
	_actor_tint = Color.WHITE.lerp(tint, 0.42) * lerpf(1.0, float(_grade.brightness), 0.40)
	_actor_tint.a = 1.0
	resized.connect(_layout_picture)
	_layout_picture()


func _layout_picture() -> void:
	_picture.position = _map_offset()
	_picture.size = FRAME * _map_scale()


func _draw_backdrop() -> void:
	pass


func audit() -> Dictionary:
	var result := super.audit()
	var texts: Dictionary = {}
	for target: Dictionary in _targets:
		texts[target.id] = target.label
	result.painted["profile"] = _profile_id
	result.painted["captions"] = texts
	result.painted["background_rect"] = _picture.get_rect()
	return result
