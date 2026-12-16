extends RefCounted
## One authored visit, owned by the existing citizen observer. No gameplay authority.
const CONFIG = "res://assets/data/chengdu-first-street-noodle-service.json"
const ART = "res://assets/art/town_noodle_service/catalog.json"
var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CONFIG))
var phase := "prepare"
var age := 0.0
var cycles := 0
var route_index := 0
var courtesy_age := 0.0
var valid := false
var errors: Array[String] = []
var path: Array[Vector2] = []

func reset() -> void:
	phase = "prepare"
	age = 0.0
	cycles = 0
	route_index = 0
	courtesy_age = 0.0

func bind_navigation(nav: RefCounted, people: Dictionary) -> void:
	errors.clear()
	path.clear()
	for raw: Array in config.route: path.append(Vector2(raw[0],raw[1]))
	var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ART))
	for id: String in [config.vendor,config.customer]:
		if not catalog.characters.has(id) or not ResourceLoader.exists(catalog.characters[id].path): errors.append("missing pose: "+id)
	if not people.has(config.vendor) or not people.has(config.customer) or path.size()<2:
		errors.append("missing actors or route")
	else:
		if path[0] != people[config.customer].home: errors.append("route must return to the existing patrol home")
		for i: int in range(path.size()):
			if nav.blocked(path[i]) or (i>0 and not nav.clear_segment(path[i-1],path[i])):errors.append("invalid meal route: "+str(i))
		for at: Vector2 in people[config.customer].route:
			if not nav.clear_segment(at,path[0]):errors.append("unsafe patrol departure")
	valid = errors.is_empty()

func claims(id: String) -> bool:
	if not valid: return false
	return id == config.vendor or (id == config.customer and phase not in ["prepare","clean","cooldown"])

func advance(step: float, people: Dictionary, player: Vector2) -> void:
	if not valid or step<=0.0:return
	var cook: Dictionary = people[config.vendor]
	var customer: Dictionary = people[config.customer]
	# Reading either participant briefly holds this visit without dropping its bowl.
	if (claims(config.vendor) and float(cook.hold)>0.0) or (claims(config.customer) and float(customer.hold)>0.0):
		cook.gait = 0.0
		customer.gait = 0.0
		return
	if phase in ["approach","leave"]:
		courtesy_age = courtesy_age+step if customer.point.distance_to(player)<38.0 else 0.0
		if courtesy_age>0.0 and courtesy_age<1.5:
			customer.gait = 0.0
			return
	age += step
	if phase in ["approach","leave"]:
		var goal: Vector2 = path[route_index]
		var before: Vector2 = customer.point
		customer.point = before.move_toward(goal,float(config.speed)*step)
		var delta: Vector2 = customer.point-before
		customer.walking = delta.length_squared()>0.0
		customer.gait = move_toward(float(customer.gait),1.0,step*6.0)
		customer.stride += delta.length()
		if delta.length_squared()>0.0:customer.facing = ("right" if delta.x>0 else "left") if absf(delta.x)>absf(delta.y) else ("down" if delta.y>0 else "up")
		if customer.point.is_equal_approx(goal):
			if phase == "approach":
				route_index += 1
				if route_index>=path.size():_enter("greet")
			else:
				route_index -= 1
				if route_index<0:
					customer.target = 1
					customer.direction = 1
					customer.wait = 4.0
					customer.gait = 0.0
					_enter("clean")
	else:
		if age>=float(config.seconds[phase]):
			match phase:
				"prepare":
					route_index = 0
					_enter("approach")
				"greet":_enter("serve")
				"serve":_enter("eat")
				"eat":_enter("return_bowl")
				"return_bowl":
					route_index = path.size()-2
					_enter("leave")
				"clean":
					cycles += 1
					_enter("cooldown")
				"cooldown":_enter("prepare")
	_present(people)

func _enter(next: String) -> void:
	phase = next
	age = 0.0
	courtesy_age = 0.0

func bowl_owner() -> String:
	if not valid:return ""
	if phase in ["prepare","approach","greet","leave","clean"]:return str(config.vendor)
	if phase == "serve":return str(config.vendor) if age<float(config.seconds.serve)*0.5 else str(config.customer)
	if phase == "eat":return str(config.customer)
	if phase == "return_bowl":return str(config.customer) if age<float(config.seconds.return_bowl)*0.5 else str(config.vendor)
	return ""

func _present(people: Dictionary) -> void:
	var cook: Dictionary = people[config.vendor]
	var customer: Dictionary = people[config.customer]
	if claims(config.vendor):
		cook.work_frame = -1
		cook.meal_frame = -1
		cook.work_mode = "service"
		cook.facing = "down"
		cook.gait = 0.0
		cook.label = str(config.labels[phase])
		match phase:
			"prepare","approach":cook.work_frame = posmod(floori(age*1.25),2)
			"greet":cook.work_frame = 2+posmod(floori(age*1.25),2)
			"serve":
				if bowl_owner()==config.vendor:cook.work_frame = 3
				else:cook.meal_frame = 3
			"eat","cooldown":cook.meal_frame = 3
			"return_bowl":
				if bowl_owner()==config.vendor:cook.meal_frame = 0
				else:cook.meal_frame = 2
			"leave","clean":cook.meal_frame = posmod(floori(age*1.25),2)
	if claims(config.customer):
		customer.work_frame = -1
		customer.meal_frame = -1
		customer.work_mode = "service"
		customer.label = str(config.customer_labels[phase])
		if phase not in ["approach","leave"]:
			customer.facing = "right"
			customer.walking = false
			customer.gait = 0.0
			match phase:
				"greet":customer.meal_frame = 0
				"serve":customer.meal_frame = 1 if bowl_owner()==config.customer else 0
				"eat":customer.meal_frame = 2+posmod(floori(age*1.25),2)
				"return_bowl":customer.meal_frame = 1 if bowl_owner()==config.customer else -1

func audit() -> Dictionary:
	return {"phase":phase,"age":age,"cycles":cycles,"route_index":route_index,"courtesy_age":courtesy_age,"valid":valid,"errors":errors.duplicate(),"bowl_owner":bowl_owner()}
