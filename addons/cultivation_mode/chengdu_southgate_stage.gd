extends Node
## Transparent, camera-matched actor pass; the authored painting owns architecture.
const Actor = preload("res://addons/cultivation_mode/chengdu_actor.gd")
const Props = preload("res://addons/cultivation_mode/chengdu_southgate_props.gd")
const Resident = preload("res://addons/cultivation_mode/dock_corner_resident.gd")
const Cat = preload("res://addons/cultivation_mode/dock_corner_cat.gd")
const LAYOUT = "res://assets/data/chengdu-southgate-layout.json"
const LIFE = "res://assets/data/chengdu-southgate-life.json"
const PIXELS := 52.0
var viewport: SubViewport
var camera: Camera3D
var actors: Dictionary = {}
var world: Node3D
var props: Node3D
var cat: Node3D
var greeting: RefCounted
var sun: DirectionalLight3D
var include_street_cast := true
var player_visual_scale := 1.0
var viewport_oversample := 1.0

func logical_to_world(point: Vector2) -> Vector3:
	return Vector3(point.x / PIXELS, 0, point.y / (PIXELS * sin(PI / 4)))

func _life_config() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(LIFE))

func setup(point: Vector2, keeper: Vector2) -> void:
	viewport = SubViewport.new()
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	world = Node3D.new()
	viewport.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#d6d5c6")
	env.environment.ambient_light_energy = 0.72
	world.add_child(env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_color = Color("#ffe7c6")
	sun.light_energy = 0.65
	world.add_child(sun)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees = Vector3(-45, 0, 0)
	camera.current = true
	world.add_child(camera)
	var scale := 1.55 / 2.096427 * player_visual_scale
	_add("player", {"model":"res://assets/art/town_volume_character/jiang-town.glb","idle":"TownIdle","walk":"TownWalk","scale":scale,"anchor":[0,0.000216,0],"cycle_distance":1.4*scale*PIXELS}, point)
	if not include_street_cast:
		return
	props = Props.new()
	world.add_child(props)
	props.setup(self,JSON.parse_string(FileAccess.get_file_as_string(LAYOUT)).depth_props)
	_add("keeper", {"model":"res://assets/art/town_volume_cast/tea-seller.glb","idle":"SellerCupWork","scale":0.76,"anchor":[0,0.000335355,0.09],"yaw":-1.8}, keeper)
	var life: Dictionary = _life_config()
	for profile: Dictionary in life.people:
		var resident := Resident.new()
		world.add_child(resident)
		resident.setup(self,str(profile.id),{"model":life.person_model,"idle":"SellerCupWork","scale":profile.scale,"anchor":[0,0.000335355,0.09],"cycle_distance":1.4*float(profile.scale)*PIXELS},Vector2(profile.path[0][0],profile.path[0][1]))
		resident.install_daily_clips(actors.player,profile)
		actors[str(profile.id)] = resident
	cat = Cat.new()
	world.add_child(cat)
	cat.setup()

func _add(id: String, profile: Dictionary, point: Vector2) -> void:
	var actor := Actor.new()
	world.add_child(actor)
	actor.setup(self, id, profile, point)
	actors[id] = actor

func frame(top_left: Vector2, view_size: Vector2, point: Vector2, stride: float, walking: bool, elapsed: float) -> void:
	var eff_scale := clampf(viewport_oversample, 1.0, 3.0)
	var vp_w := maxi(1, int(round(view_size.x * eff_scale)))
	var vp_h := maxi(1, int(round(view_size.y * eff_scale)))
	var want_vp := Vector2i(vp_w, vp_h)
	if viewport.size != want_vp:
		viewport.size = want_vp
	camera.size = (float(vp_h) / eff_scale) / PIXELS
	camera.position = logical_to_world(top_left + view_size * 0.5) + Vector3(0, 12, 12)
	for actor: Node3D in actors.values():
		actor.sync(point, stride, walking, elapsed)

func present_life(life: RefCounted) -> void:
	for id: String in life.people:
		actors[id].present(life.people[id])
	cat.present(self,life.cat,float(life.config.cat.width))
	# The reused atlas adapter's original 80 px/unit belongs to the dock.
	cat.sprite.pixel_size *= 80.0/PIXELS

func face_keeper() -> void:
	var heading := atan2(actors.keeper.position.x-actors.player.position.x, actors.keeper.position.z-actors.player.position.z)
	actors.player.rotation.y = heading
	actors.player.yaw = heading
	actors.keeper.rotation.y = heading+PI
