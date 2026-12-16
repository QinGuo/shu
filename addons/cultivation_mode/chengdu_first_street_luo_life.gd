extends RefCounted
## One local cook/cat encounter; the existing CitizenLife owns it, never Session.
const CONFIG = "res://assets/data/chengdu-first-street-luo-cat.json"
var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CONFIG))
var phase := "idle"
var age := 0.0
var pose_time := 0.0
var quiet := false
var valid := false
var errors: Array[String] = []
var seen_cycle := -1
var talk_requested := false
var notice_latched := false
var interruption := ""
var cat_saved: Dictionary = {}
var cat_point := Vector2.ZERO
var cat_home := Vector2.ZERO
var navigation: RefCounted
var completed := 0

func reset() -> void:
	phase="idle"
	age=0
	pose_time=0
	seen_cycle=-1
	talk_requested=false
	notice_latched=false
	interruption=""
	cat_saved.clear()
	completed=0

func bind_navigation(nav: RefCounted, people: Dictionary) -> void:
	navigation=nav
	errors.clear()
	var spot := point(config.spot)
	var cat_spot := point(config.cat_spot)
	if not people.has(str(config.vendor)):
		errors.append("missing cook")
	elif nav.blocked(spot) or not nav.clear_segment(people[config.vendor].home,spot):
		errors.append("unsafe cook route")
	if nav.blocked(cat_spot):errors.append("unsafe cat contact")
	for file: String in ["chef","cat"]:
		if not ResourceLoader.exists("res://assets/art/luo_cat_crouch/"+file+".png"):errors.append("missing crouch art")
	valid=errors.is_empty()

func point(raw: Array) -> Vector2:
	return Vector2(float(raw[0]),float(raw[1]))

func owns_cat() -> bool:
	return not cat_saved.is_empty()

func claims_vendor() -> bool:
	return phase!="idle" and (phase!="return" or not bool(cat_saved.get("cook_home",false)))

func native_cook() -> bool:
	return phase in ["settle","play","withdraw"]

func native_cat() -> bool:
	return owns_cat() and phase in ["settle","play","withdraw","greet","attention"]

func request_talk() -> bool:
	if not valid:return false
	talk_requested=true
	return true

func finish_talk() -> void:
	talk_requested=false
	if phase=="greet":
		_enter("settle" if owns_cat() else "return")

func _enter(next: String) -> void:
	phase=next
	age=0

func _move(person: Dictionary, goal: Vector2, speed: float, step: float) -> bool:
	var before: Vector2=person.point
	person.point=before.move_toward(goal,speed*step)
	var delta: Vector2=person.point-before
	person.walking=delta.length_squared()>0
	person.stride+=delta.length()
	person.gait=1.0 if person.walking else 0.0
	if person.walking:person.facing=("right" if delta.x>0 else "left") if absf(delta.x)>absf(delta.y) else ("down" if delta.y>0 else "up")
	return person.point.is_equal_approx(goal)

func advance(step: float, people: Dictionary, player: Vector2, meal: RefCounted, cat: Dictionary) -> void:
	quiet=step<=0
	if not valid or cat.is_empty():return
	var cook: Dictionary=people[config.vendor]
	if player.distance_to(cook.point)>float(config.resume_distance):notice_latched=false
	if step<=0:return
	if phase=="idle":
		if talk_requested and meal.phase=="cooldown":_enter("greet")
		elif meal.valid and meal.phase=="cooldown" and meal.age>=float(config.idle_delay) and seen_cycle!=meal.cycles:
			seen_cycle=meal.cycles
			cat_home=cat.point+Vector2(0,800)
			if navigation.blocked(cat_home) or not navigation.clear_segment(cat_home,point(config.cat_spot)):return
			cat_saved=cat.duplicate()
			cat_point=cat_home
			_enter("walk_out")
		else:return
	age+=step
	if owns_cat() and phase not in ["return","greet","withdraw"]:
		var work_due: bool=meal.phase!="cooldown" or meal.age>=float(meal.config.seconds.cooldown)-float(config.work_return_lead)
		var near: bool=not notice_latched and player.distance_to(cook.point)<float(config.notice_distance)
		if work_due:
			talk_requested=false
			interruption="work"
			_enter("withdraw" if native_cook() else "return")
		elif (talk_requested or near) and phase not in ["withdraw","attention"]:
			notice_latched=true
			interruption="talk" if talk_requested else "near"
			_enter("withdraw" if native_cook() else ("greet" if talk_requested else "attention"))
	match phase:
		"walk_out":
			if _move(cook,point(config.spot),float(config.cook_speed),step):_enter("cat_approach")
		"cat_approach":
			cat_point=cat_point.move_toward(point(config.cat_spot),float(config.cat_speed)*step)
			if cat_point.is_equal_approx(point(config.cat_spot)):_enter("settle")
		"settle":
			pose_time=0
			if age>=float(config.settle_seconds):_enter("play")
		"play":
			pose_time=minf(age,float(config.play_seconds)-0.01)
			if age>=float(config.play_seconds):
				interruption="complete"
				_enter("withdraw")
		"withdraw":
			pose_time=lerpf(6.3,7.59,clampf(age/float(config.withdraw_seconds),0,1))
			if age>=float(config.withdraw_seconds):
				_enter("greet" if talk_requested else ("attention" if interruption=="near" else "return"))
		"attention":
			pose_time=0
			if talk_requested:_enter("greet")
			elif age>=2.5:_enter("settle")
		"greet":pose_time=0
		"return":
			var home: Vector2=cook.home
			var at_home:=_move(cook,home,float(config.cook_speed),step)
			if owns_cat():
				cat_saved.cook_home=at_home
				cat_point=cat_point.move_toward(cat_home,float(config.cat_speed)*step)
			if at_home and (not owns_cat() or cat_point.is_equal_approx(cat_home)):
				if owns_cat():
					cat_saved.erase("cook_home")
					cat.clear()
					cat.merge(cat_saved,true)
					cat_saved.clear()
				completed+=1
				_enter("idle")
	if owns_cat():
		cat.point=cat_point-Vector2(0,800)
		cat.facing=1.0 if phase=="return" else -1.0
		cat.pose=8+posmod(floori(age*6),4) if phase in ["cat_approach","return"] else 12
	present(people,player)

func present(people: Dictionary, player: Vector2) -> void:
	if not claims_vendor():return
	var cook: Dictionary=people[config.vendor]
	cook.work_mode="cat"
	cook.work_frame=-1
	cook.meal_frame=-1
	cook.label=str(config.labels.get(phase,"歇手"))
	if phase not in ["walk_out","return"]:
		cook.walking=false
		cook.gait=0
		cook.facing="right"
		if phase in ["greet","attention"]:
			var delta: Vector2=player-cook.point
			cook.facing=("right" if delta.x>0 else "left") if absf(delta.x)>absf(delta.y) else ("down" if delta.y>0 else "up")

func audit() -> Dictionary:
	return {"phase":phase,"age":age,"pose_time":pose_time,"valid":valid,"errors":errors.duplicate(),"completed":completed,"cat_point":cat_point,"owns_cat":owns_cat(),"claims_vendor":claims_vendor(),"talk_requested":talk_requested}
