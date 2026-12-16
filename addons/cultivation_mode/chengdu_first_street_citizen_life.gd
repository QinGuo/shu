extends RefCounted
## View-owned, deterministic street activity. No Session or save authority.
const Noodle = preload("res://addons/cultivation_mode/chengdu_first_street_noodle_service.gd")
var noodle := Noodle.new()
const Luo = preload("res://addons/cultivation_mode/chengdu_first_street_luo_life.gd")
var luo := Luo.new()
const CONFIG = "res://assets/data/chengdu-first-street-citizen-life.json"
const WORK_CATALOG = "res://assets/art/town_npc_work/catalog.json"
const PLACEMENTS = "res://assets/data/chengdu-first-street-painted-citizens.json"
var definitions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CONFIG))
var people: Dictionary = {}
var navigation: RefCounted
var route_errors: Array[String] = []
var rng := RandomNumberGenerator.new()
var elapsed := 0.0

func _init() -> void:
	reset()

func reset() -> void:
	noodle.reset()
	luo.reset()
	rng.seed = int(definitions.seed)
	elapsed = 0.0
	people.clear()
	var work_catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WORK_CATALOG))
	var available: Array = work_catalog.characters.keys().filter(func(id: String):return ResourceLoader.exists(work_catalog.characters[id].path))
	var placements: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PLACEMENTS))
	for person: Dictionary in placements.people:
		var activity: Dictionary = definitions.people[str(person.id)]
		var route: Array[Vector2] = [Vector2(person.x,person.y)]
		for point: Array in activity.get("route",[]): route.append(Vector2(point[0],point[1]))
		people[str(person.id)] = {"activity_id":str(person.id),"has_work":available.has(str(person.id)),"point":route[0],"home":route[0],"route":route,"target":1,"direction":1,"facing":str(person.facing),"home_facing":str(person.facing),"walking":false,"gait":0.0,"stride":0.0,"wait":float(activity.first_wait),"age":0.0,"hold":0.0,"label":str(activity.rest),"activity":activity,"near_age":0.0,"work_mode":"","work_frame":-1,"work_start":0.0,"meal_frame":-1,"route_valid":route.size() == 1}
	if navigation != null: bind_navigation(navigation)

func bind_navigation(value: RefCounted) -> void:
	navigation = value
	route_errors.clear()
	for id: String in people:
		var person: Dictionary = people[id]
		person.route_valid = true
		var route: Array = person.route
		for i: int in range(route.size()):
			if navigation.blocked(route[i]) or (i > 0 and not navigation.clear_segment(route[i-1],route[i])):
				person.route_valid = false
		if not person.route_valid: route_errors.append(id)
	noodle.bind_navigation(navigation,people)
	luo.bind_navigation(navigation,people)

static func facing_for(delta: Vector2, previous: String) -> String:
	if delta.length_squared() < 0.01: return previous
	return ("right" if delta.x > 0 else "left") if absf(delta.x) > absf(delta.y) else ("down" if delta.y > 0 else "up")

func notice(id: String, player: Vector2) -> void:
	if not people.has(id): return
	var person: Dictionary = people[id]
	person.hold = 3.0
	if id==str(luo.config.vendor) and (luo.claims_vendor() or noodle.phase=="cooldown"):
		luo.request_talk()
		return
	if noodle.claims(id):
		person.walking = false
		person.gait = 0.0
		return
	person.walking = false
	person.gait = 0.0
	person.facing = facing_for(player-person.point,person.facing)
	person.label = "看向你"
	_set_work(person,true)

func advance(delta: float, dynamic: bool, busy: bool, player: Vector2, ambient_cat: Dictionary = {}) -> void:
	var step := clampf(delta,0.0,0.05) if dynamic and not busy else 0.0
	elapsed += step
	for person: Dictionary in people.values():
		person.walking = false
		if step <= 0.0:
			person.gait = 0.0
			continue
		person.age += step
		person.hold = maxf(0.0,float(person.hold)-step)
		if noodle.claims(str(person.activity_id)): continue
		person.work_mode = ""
		person.work_frame = -1
		person.meal_frame = -1
		var distance: float = person.point.distance_to(player)
		person.near_age = float(person.near_age)+step if distance < 54.0 else 0.0
		if distance < 54.0 or float(person.hold)>0.0:
			person.facing = facing_for(player-person.point,person.facing)
			person.label = "看向你"
			if float(person.near_age)>=3.0 and float(person.hold)<=0.0:
				_set_work(person)
			else:
				_set_work(person,true)
			person.gait = 0.0
			continue
		var activity: Dictionary = person.activity
		var route: Array = person.route
		if route.size() == 1 or not person.route_valid or navigation == null:
			person.label = str(activity.rest)
			# A shop-side glance, separated by long rests rather than constant spinning.
			var cycle := fposmod(float(person.age)+float(activity.first_wait),float(activity.get("look_cycle",14.0)))
			person.facing = str(activity.look_facing) if cycle < 2.8 else str(person.home_facing)
			person.gait = 0.0
			_set_work(person)
			continue
		if float(person.wait)>0.0:
			person.wait = maxf(0.0,float(person.wait)-step)
			person.label = str(activity.rest)
			person.gait = 0.0
			if float(person.wait)>1.8 or (activity.get("work_at_home", false) and person.point == person.home):
				person.facing = str(activity.look_facing)
				_set_work(person)
			continue
		var before: Vector2 = person.point
		var goal: Vector2 = route[int(person.target)]
		var next := before.move_toward(goal,float(activity.speed)*step)
		# Each whole linear segment was checked against this navigation at bind.
		# Interpolation cannot leave it; do not scan every building per render frame.
		person.point = next
		person.stride += before.distance_to(next)
		person.facing = facing_for(next-before,person.facing)
		person.walking = not next.is_equal_approx(before)
		person.gait = move_toward(float(person.gait),1.0,step*6.0)
		person.label = str(activity.travel)
		if next.is_equal_approx(goal):
			if int(person.target) == route.size()-1 or int(person.target) == 0:
				person.direction = -int(person.direction)
				person.wait = rng.randf_range(float(activity.rest_min),float(activity.rest_max))
				if int(person.target) == 0 and activity.get("work_at_home", false):
					person.work_start = person.age
					person.wait += float(activity.work.work_seconds) + float(activity.work.offer_seconds)
			person.target += int(person.direction)
	var meal_step := step
	if luo.claims_vendor() and noodle.phase=="cooldown" and noodle.age+step>=float(noodle.config.seconds.cooldown):
		meal_step=0.0
	noodle.advance(meal_step,people,player)
	luo.advance(step,people,player,noodle,ambient_cat)

func audit() -> Dictionary:
	var result := {}
	for id: String in people:
		var p: Dictionary = people[id]
		result[id] = {"point":p.point,"facing":p.facing,"walking":p.walking,"gait":p.gait,"stride":p.stride,"wait":p.wait,"age":p.age,"hold":p.hold,"label":p.label,"work_mode":p.work_mode,"work_frame":p.work_frame,"near_age":p.near_age,"meal_frame":p.meal_frame}
	return {"elapsed":elapsed,"people":result,"route_errors":route_errors.duplicate(),"noodle":noodle.audit(),"luo":luo.audit()}

func _set_work(person: Dictionary, customer: bool = false) -> void:
	if not person.has_work: return
	var work: Dictionary = person.activity.get("work",{})
	if work.is_empty(): return
	if person.activity.get("work_at_home", false) and person.point != person.home:
		return
	if customer:
		# Work sheets face the street/camera. From other sides keep the true four-view turn.
		if not bool(work.sell) or person.facing != "down":
			person.work_mode = ""
			person.work_frame = -1
			return
		person.work_mode = "offer"
		person.label = str(work.offer)
	else:
		var work_clock := float(person.age) + float(person.activity.first_wait)
		if person.activity.get("work_at_home", false):
			work_clock = float(person.age) - float(person.work_start)
		var phase := fposmod(work_clock,float(work.work_seconds)+float(work.offer_seconds)+float(work.rest_seconds))
		if phase >= float(work.work_seconds)+float(work.offer_seconds): return
		person.work_mode = "work" if phase < float(work.work_seconds) else "offer"
		person.facing = "down"
		person.label = str(work.label) if person.work_mode == "work" else str(work.offer)
	var frames: Array = [0,1] if person.work_mode == "work" else work.get("offer_frames",[2,3])
	person.work_frame = int(frames[posmod(floori(float(person.age)*1.25),frames.size())])
