extends RefCounted
## Independent local pedestrians. The scene clock advances their routes; the session owns play state.

const CONFIG := "res://assets/data/hangzhou-qiantang-residents.json"
const NAVIGATION := "res://assets/data/hangzhou-qiantang-resident-navigation.json"
const StreetNavigation := preload("res://addons/cultivation_mode/chengdu_southgate_navigation.gd")

var people: Array[Dictionary] = []
var navigation := StreetNavigation.new()
var _rng := RandomNumberGenerator.new()
var _clock := 0.0
var _depth: Array = []


func setup(scene_clock: float, layout: Dictionary = {}, walk: Dictionary = {}, shared_navigation: RefCounted = null) -> void:
	var config: Dictionary = layout
	var ground: Dictionary = walk
	if layout.is_empty():
		config = JSON.parse_string(FileAccess.get_file_as_string(CONFIG))
		ground = JSON.parse_string(FileAccess.get_file_as_string(NAVIGATION))
	if shared_navigation == null:
		navigation.configure(ground)
	else:
		navigation = shared_navigation
	_rng.seed = int(config.seed)
	_clock = scene_clock
	_depth = config.get("depth", [])
	for profile: Dictionary in config.people:
		var home := _point(profile.home)
		var goals: Array[Vector2] = []
		for area: String in profile.areas:
			for coordinates: Array in config.destinations[area]:
				var goal := _point(coordinates)
				if not navigation.blocked(goal):
					goals.append(goal)
		people.append({"profile": profile, "home": home, "goals": goals, "foot": home,
			"route": [], "wait": float(profile.delay), "facing": str(profile.facing),
			"age": 0.0, "stride": 0.0, "walking": false, "blocked_for": 0.0,
			"trips": 0, "work_frame": -1, "goal": home})


func advance(scene_clock: float, player: Vector2, conversation: String = "") -> void:
	var step := clampf(scene_clock - _clock, 0.0, 0.05)
	_clock = scene_clock
	if step <= 0.0:
		return
	for citizen: Dictionary in people:
		if citizen.profile.id == conversation:
			citizen.walking = false
			citizen.work_frame = -1
			citizen.facing = _facing(player - citizen.foot, citizen.facing)
			continue
		_advance_citizen(citizen, player, step)


func height_at(foot: Vector2) -> float:
	if not _depth.is_empty():
		return lerpf(float(_depth[1]), float(_depth[3]),
			clampf(inverse_lerp(float(_depth[0]), float(_depth[2]), foot.y), 0.0, 1.0))
	if foot.y < 725.0:
		return lerpf(33.0, 104.0, clampf((foot.y - 639.0) / 86.0, 0.0, 1.0))
	return lerpf(104.0, 135.0, clampf((foot.y - 725.0) / 155.0, 0.0, 1.0))


func _advance_citizen(citizen: Dictionary, player: Vector2, step: float) -> void:
	citizen.age += step
	citizen.walking = false
	citizen.work_frame = -1
	var foot: Vector2 = citizen.foot
	var profile: Dictionary = citizen.profile
	if float(citizen.wait) > 0.0:
		citizen.wait = maxf(0.0, float(citizen.wait) - step)
		if foot.distance_to(player) < 32.0:
			citizen.facing = _facing(player - foot, citizen.facing)
		elif profile.has("work") and foot.distance_to(citizen.home) < 6.0:
			citizen.facing = "down"
			citizen.work_frame = posmod(floori(float(citizen.age) * 1.5), 2)
		return
	if citizen.route.is_empty():
		_assign_goal(citizen)
		return
	var waypoint: Vector2 = citizen.route[0]
	var height := height_at(foot)
	var distance := lerpf(13.0, 43.0, height / 135.0) * float(profile.speed) * step
	var forward := (waypoint - foot).normalized()
	var target := foot.move_toward(waypoint, distance)
	if not _can_pass(citizen, target, player):
		var side := forward.orthogonal()
		target = foot + (forward * 0.35 + side).normalized() * distance
		if not _can_pass(citizen, target, player):
			target = foot + (forward * 0.35 - side).normalized() * distance
			if not _can_pass(citizen, target, player):
				citizen.blocked_for += step
				if float(citizen.blocked_for) >= 0.75:
					citizen.route.clear()
					citizen.wait = _rng.randf_range(0.12, 0.55)
				return
		# A sidestep can move off the original corridor. Replan from the actual foot.
		if not navigation.clear_segment(target, waypoint):
			citizen.route = navigation.route(target, citizen.goal)
			if citizen.route.is_empty():
				return
	citizen.blocked_for = 0.0
	citizen.walking = true
	citizen.facing = _facing(target - foot, citizen.facing)
	citizen.stride += foot.distance_to(target) * 97.0 / height
	citizen.foot = target
	if target.is_equal_approx(waypoint):
		citizen.route.pop_front()
		if citizen.route.is_empty():
			citizen.trips += 1
			var at_work: bool = (profile.has("work") or profile.get("return_home", false)) and target.distance_to(citizen.home) < 6.0
			citizen.wait = _rng.randf_range(2.1, 4.3) if at_work else _rng.randf_range(0.45, 1.8)


func _assign_goal(citizen: Dictionary) -> void:
	var goals: Array[Vector2] = citizen.goals
	var foot: Vector2 = citizen.foot
	var home: Vector2 = citizen.home
	if citizen.trips == 0 and citizen.profile.has("opening_goal"):
		var opening := _point(citizen.profile.opening_goal)
		var opening_route := navigation.route(foot, opening)
		if foot.distance_to(opening) > 1.0 and not opening_route.is_empty() and not _occupied(citizen, opening):
			citizen.route = opening_route
			citizen.goal = opening
			citizen.blocked_for = 0.0
			return
	var work_at_home: bool = citizen.profile.has("work") or citizen.profile.get("return_home", false)
	var picks_home: bool = work_at_home and foot.distance_to(home) > 18.0 and _rng.randf() < 0.58
	for index in range(mini(goals.size(), 6)):
		var goal := home if picks_home and index == 0 else goals[_rng.randi_range(0, goals.size() - 1)]
		if goal != home:
			var nearby := goal + Vector2(_rng.randf_range(-9.0, 9.0), _rng.randf_range(-6.0, 6.0))
			if not navigation.blocked(nearby):
				goal = nearby
		if goal.distance_to(foot) < 17.0 or _occupied(citizen, goal):
			continue
		var route := navigation.route(foot, goal)
		if not route.is_empty():
			citizen.route = route
			citizen.goal = goal
			citizen.blocked_for = 0.0
			return
	citizen.wait = _rng.randf_range(0.25, 0.65)


func _can_pass(citizen: Dictionary, point: Vector2, player: Vector2) -> bool:
	if not navigation.clear_segment(citizen.foot, point):
		return false
	if _approaching_contact(citizen.foot, point, player, 15.0):
		return false
	for other: Dictionary in people:
		if other.profile.id != citizen.profile.id and _approaching_contact(citizen.foot, point, other.foot, 8.0):
			return false
	return true


func _occupied(citizen: Dictionary, goal: Vector2) -> bool:
	for other: Dictionary in people:
		if other.profile.id != citizen.profile.id and goal.distance_squared_to(other.foot) < 100.0:
			return true
	return false


func _approaching_contact(before: Vector2, point: Vector2, other: Vector2, margin: float) -> bool:
	var distance := point.distance_squared_to(other)
	return distance < margin * margin and distance < before.distance_squared_to(other)


func _facing(delta: Vector2, previous: String) -> String:
	if delta.length_squared() < 0.01:
		return previous
	if absf(delta.x) > absf(delta.y) * 1.15:
		return "right" if delta.x > 0.0 else "left"
	return "down" if delta.y > 0.0 else "up"


func _point(coordinates: Array) -> Vector2:
	return Vector2(float(coordinates[0]), float(coordinates[1]))
