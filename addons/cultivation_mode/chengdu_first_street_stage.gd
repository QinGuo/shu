extends "res://addons/cultivation_mode/chengdu_southgate_stage.gd"
## Keep the original actor/prop depth pass, with this connected street's cast.
const STREET_LIFE = "res://assets/data/chengdu-first-street-life.json"
const PaintedCitizen = preload("res://addons/cultivation_mode/chengdu_first_street_citizen.gd")
var painted_citizens: Dictionary = {}
const WALK_FACINGS := ["down", "up", "left", "right"]
const WALK_ROWS := 9
const WALK_ART_HEIGHT := 132.0
const WALK_FOOT_OFFSET := 83.0
var street_residents: Dictionary = {}
var _roaming: Dictionary = {}
var _keeper_table_ground := Vector2.ZERO
const LuoActor = preload("res://addons/cultivation_mode/chengdu_first_street_luo_actor.gd")
var luo_actor: Node

func _life_config() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(STREET_LIFE))

var workers: Dictionary = {}
var city_flags: Dictionary = {}
var herb_tray: Node3D
var street_view := Rect2()

func world_to_logical(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z * sin(PI / 4)) * PIXELS

func frame(top_left: Vector2, view_size: Vector2, point: Vector2, stride: float, walking: bool, elapsed: float) -> void:
	street_view = Rect2(top_left, view_size)
	var player: Node3D = actors.player
	var finishing_step: bool = stride > player.previous_stride and point != player.ground
	super.frame(top_left, view_size, point, stride, walking or finishing_step, elapsed)

func setup(point: Vector2, keeper: Vector2) -> void:
	super.setup(point,keeper)
	var painted: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PaintedCitizen.PLACEMENTS))
	for person: Dictionary in painted.people:
		var citizen := PaintedCitizen.new()
		world.add_child(citizen)
		citizen.setup(self, person)
		citizen.contact.hide()
		painted_citizens[str(person.id)] = citizen
	luo_actor=LuoActor.new()
	add_child(luo_actor)
	luo_actor.setup(self)
	var config := _life_config()
	for profile: Dictionary in config.get("workers",[]):
		var worker := Resident.new()
		world.add_child(worker)
		var at := Vector2(profile.point[0],profile.point[1])
		worker.setup(self,str(profile.id),{"model":config.person_model,"idle":"SellerCupWork","scale":profile.scale,"anchor":[0,0.000335355,0.09],"cycle_distance":1.4*float(profile.scale)*PIXELS},at)
		worker.install_daily_clips(actors.player,profile)
		actors[str(profile.id)] = worker
		workers[str(profile.id)] = profile
		if str(profile.id)=="street_herb_apprentice":
			# An empty woven tray held where the existing reading pose supports it.
			var costume: RefCounted = worker.costume
			herb_tray = Node3D.new()
			herb_tray.name = "HerbWinnowingTray"
			costume.chest.add_child(herb_tray)
			herb_tray.position = Vector3(0,-0.05,0.30)
			costume.cone(herb_tray,Vector3.ZERO,0.23,0.25,0.026,"#ac9165")
			var rim := TorusMesh.new()
			rim.inner_radius = 0.225
			rim.outer_radius = 0.25
			rim.rings = 24
			rim.ring_segments = 8
			costume.piece(herb_tray,rim,Vector3(0,0.018,0),"#c4a875")
			for i: int in range(-3,4):
				var across := float(i)*0.056
				var half := sqrt(0.22*0.22-across*across)
				costume.line(herb_tray,Vector3(across,0.015,-half),Vector3(across,0.015,half),0.005,"#d1b481")
				costume.line(herb_tray,Vector3(-half,0.017,across),Vector3(half,0.017,across),0.005,"#806c4d")
			costume._batch(herb_tray)

	for actor: Node3D in actors.values():
		for contact: MeshInstance3D in actor.contacts:
			contact.hide()
		if actor is Resident:
			actor.plant_travel_feet = true

func install_street_roaming(people: Dictionary) -> void:
	_roaming = people
	_keeper_table_ground = actors.keeper.ground
	actors.keeper.copy_walk_from(actors.player)
	for id: String in people:
		var profile: Dictionary = people[id].profile
		if not profile.has("atlas"):
			continue
		var texture := load("res://assets/art/chengdu_first_street_walk/" + str(profile.atlas) + ".png") as Texture2D
		var height := float(profile.height)
		var sprite := Sprite3D.new()
		sprite.name = "StreetResident_" + id
		sprite.texture = texture
		sprite.hframes = WALK_FACINGS.size()
		sprite.vframes = WALK_ROWS
		sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.alpha_scissor_threshold = 0.15
		sprite.pixel_size = height / WALK_ART_HEIGHT / PIXELS
		sprite.offset = Vector2(0, WALK_FOOT_OFFSET)
		sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(sprite)
		street_residents[id] = {"sprite": sprite, "height": height, "ground": Vector2.ZERO}


func keeper_at_counter() -> bool:
	if not _roaming.has("dock_keeper"):
		return true
	var seller: Dictionary = _roaming.dock_keeper
	var foot: Vector2 = seller.foot
	return foot.distance_to(seller.home) <= 8.0


func keeper_visual_foot() -> Vector2:
	var seller: Dictionary = _roaming.dock_keeper
	var foot: Vector2 = seller.foot
	var shift := 1.0 - smoothstep(0.0, 38.0, foot.distance_to(seller.home))
	# At work the keeper stands behind his own table. Customers approach its open side.
	var offset := _keeper_table_ground + Vector2(0, 800) - Vector2(seller.home)
	return foot + offset * shift


func _resident_yaw(facing: String) -> float:
	match facing:
		"up": return PI
		"left": return -PI / 2.0
		"right": return PI / 2.0
		_: return 0.0


func present_life(life: RefCounted) -> void:
	super.present_life(life)
	for id: String in painted_citizens:
		painted_citizens[id].present_activity(life.citizens.people[id], life.elapsed)
	luo_actor.present(life)
	for id: String in street_residents:
		var person: Dictionary = _roaming[id]
		var resident: Dictionary = street_residents[id]
		var sprite: Sprite3D = resident.sprite
		resident.ground = person.foot - Vector2(0, 800)
		sprite.position = logical_to_world(resident.ground)
		var stride_row := 1 + posmod(floori(float(person.stride) / 7.0), WALK_ROWS - 1) if person.walking else 0
		sprite.frame = stride_row * WALK_FACINGS.size() + WALK_FACINGS.find(person.facing)
	for id: String in workers:
		var profile: Dictionary = workers[id]
		var worker: Node3D = actors[id]
		var foot := Vector2(profile.point[0], profile.point[1])
		var phase := fposmod(life.elapsed + float(profile.phase), 14.0)
		var yaw := float(profile.yaw)
		var person: Dictionary = _roaming.get(id, {})
		var walking := false
		var working := true
		if not person.is_empty():
			var live: Vector2 = person.foot
			foot = live - Vector2(0, 800)
			walking = person.walking
			working = live.distance_to(person.home) <= 8.0
			if not working:
				yaw = _resident_yaw(person.facing)
		var helped := bool(city_flags.get(id + "_helped", false))
		worker.present({"point": foot, "walking": walking, "stride": 0.0,
			"yaw": worker.yaw if life.busy else yaw, "quiet": not working,
			"rest_age": 4.0 + 0.5 * sin(phase * 0.5), "wait": 8.0,
			"idle_action": "look" if id == "street_herb_apprentice" and helped else str(profile.idle_actions[0])})
		if id == "street_herb_apprentice":
			worker.costume.book.visible = false
			herb_tray.visible = working and not walking and not helped
	if _roaming.has("dock_keeper"):
		var seller: Dictionary = _roaming.dock_keeper
		var keeper: Node3D = actors.keeper
		keeper.ground = keeper_visual_foot() - Vector2(0, 800)
		keeper.position = logical_to_world(keeper.ground)
		if not life.busy:
			keeper.yaw = -1.8 if keeper_at_counter() else _resident_yaw(seller.facing)
			keeper.rotation.y = keeper.yaw
		if seller.walking:
			var phase := fposmod(float(seller.stride) / 63.0, 1.0)
			keeper._sample(keeper.walk_clip, phase * keeper.animator.get_animation(keeper.walk_clip).length)


func face_worker(id: String) -> void:
	if not workers.has(id):return
	var target: Node3D = actors[id]
	var heading := atan2(target.position.x-actors.player.position.x,target.position.z-actors.player.position.z)
	actors.player.yaw = heading
	actors.player.rotation.y = heading
	target.yaw = heading+PI
	target.rotation.y = heading+PI

func set_city_flags(flags: Dictionary) -> void:
	city_flags = flags.duplicate()
