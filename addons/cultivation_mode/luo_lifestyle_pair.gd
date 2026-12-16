extends Node2D
const Actor = preload("res://addons/cultivation_mode/luo_lifestyle_actor.gd")
const DATA = preload("res://assets/data/luo_lifestyle/rigs.json")
const CROUCH = preload("res://assets/data/luo_lifestyle/crouch.json")
var mode := "talk"
var chef: Node2D
var companion: Node2D
var sampled_time := 0.0
var debug_rig := false
var cat_scale := .35
var pet_contact := false
var finger_target := Vector2.ZERO

func configure(id: String) -> void:
	mode = id
	chef = Actor.new()
	chef.name = "Luo"
	add_child(chef)
	chef.configure(DATA.data.actors.talk if id=="talk" else CROUCH.data.actors.chef)
	companion = Actor.new()
	companion.name = "Lin" if id=="talk" else "Cat"
	add_child(companion)
	companion.configure(DATA.data.actors.partner if id=="talk" else CROUCH.data.actors.cat)
	if id=="talk":
		chef.position = Vector2(-108,0)
		companion.position = Vector2(105,0)
	else:
		# Both actors come from the same selected reference and share one ground plane.
		cat_scale = float(CROUCH.data.art_scale)
		chef.scale = Vector2.ONE*cat_scale
		companion.scale = Vector2.ONE*cat_scale
		chef.position = Vector2(-115,0)
		companion.position = chef.position+Vector2(686*cat_scale,0)

	sample(0)

func duration() -> float:
	return 7.2 if mode=="talk" else 7.6

func window(t: float, start: float, end: float) -> float:
	return smoothstep(start,start+.35,t)*(1.0-smoothstep(end-.35,end,t))

func relative(point: Vector2) -> Vector2:
	return global_transform.basis_xform(point)

func sample(seconds: float) -> void:
	if chef==null:
		return
	sampled_time = fposmod(seconds,duration())
	var t := sampled_time
	chef.reset_pose()
	companion.reset_pose()
	chef.debug_rig = debug_rig
	companion.debug_rig = debug_rig
	if mode=="talk":
		var speak := window(t,.35,2.95)
		var reply := window(t,3.15,5.35)
		var agree := window(t,5.45,6.75)
		var torso: Bone2D = chef.bones.Torso
		torso.rotation = deg_to_rad(.6*speak-.35*reply)
		torso.position.y -= .6*(.5-.5*cos(TAU*t/duration()))
		(chef.bones.Head as Bone2D).rotation = deg_to_rad(-1.4*speak+2.2*agree+.7*sin(TAU*t/1.4)*reply)
		var rest: Dictionary = chef.definition.markers.finger
		var finger: Vector2 = chef.point(rest.point)
		var rest_hand: Vector2 = chef.board.to_global(finger)
		finger_target = rest_hand+relative(Vector2(7*sin(TAU*t/1.5)*speak,-5*speak+2*sin(TAU*t/1.0)*speak))
		chef.place_finger(finger_target,deg_to_rad(-3*speak+2*sin(TAU*t/1.5)*speak))
		if chef.bones.has("Jaw"):
			(chef.bones.Jaw as Bone2D).position.y += 1.2*speak*pow(sin(TAU*t/.42),2)
		(companion.bones.Head as Bone2D).rotation = deg_to_rad(2.2*sin(PI*clampf((t-3.15)/2.2,0,1))*reply)
		(companion.bones.Torso as Bone2D).rotation = deg_to_rad(-.6*reply+.3*agree)
		pet_contact = false
	else:
		var reach := window(t,.5,5.9)
		var tease := window(t,1.2,3.0)
		var paw := window(t,2.5,4.6)
		var settle := window(t,4.9,6.3)
		(companion.bones.Head as Bone2D).rotation = deg_to_rad(-4.0*reach+1.2*settle)
		(companion.bones.Hand as Bone2D).position += Vector2(-20,-32)*paw
		(companion.bones.Hand as Bone2D).rotation = deg_to_rad(24*paw)
		(companion.bones.Tail as Bone2D).rotation = deg_to_rad(5.5*sin(TAU*t/1.8)*reach)
		(chef.bones.Head as Bone2D).rotation = deg_to_rad(2.0*reach+1.2*settle)
		(chef.bones.Torso as Bone2D).rotation = deg_to_rad(.5*reach)
		var resting: Dictionary = chef.definition.markers.finger
		var rest_world: Vector2 = chef.board.to_global(chef.point(resting.point))
		# The painted elbow is already almost extended. Start retracted and reach
		# toward its original pose, never demand a longer-than-painted arm.
		var gesture := Vector2(-30*(1.0-reach)-18*(.5+.5*sin(TAU*t/1.3))*tease,-14*(1.0-reach)-12*reach+8*sin(TAU*t/1.3)*tease)
		finger_target = rest_world+chef.board.global_transform.basis_xform(gesture)
		chef.place_finger(finger_target,deg_to_rad(-4.0*reach+4.5*sin(TAU*t/1.3)*tease))
		# This reference depicts teasing with a small nose gap, not a forehead touch.
		pet_contact = false
	chef.refresh()
	companion.refresh()

func phase_label() -> String:
	if mode=="talk":
		if sampled_time<.35:return "两位街坊停下来"
		if sampled_time<2.95:return "罗师傅边说边比划"
		if sampled_time<5.35:return "林绣娘回应，罗师傅倾听"
		return "点头收势"
	if sampled_time<1.2:return "蹲下来，伸手逗逗小猫"
	if sampled_time<3.0:return "指尖轻晃，小猫抬头"
	if sampled_time<4.6:return "小猫伸爪回应"
	if sampled_time<6.3:return "收手，等小猫放下爪子"
	return "一起安静待一会儿"
