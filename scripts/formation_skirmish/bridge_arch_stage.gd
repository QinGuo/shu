extends "res://scripts/formation_skirmish/bridge_sound_stage.gd"

const NEAR_RIVER := preload("res://scripts/formation_skirmish/bridge_near_river.gdshader")
const PIER_X := [-5.43, -3.67, 0.0, 3.67, 5.43]
const SPRING_HEIGHT := -1.13
const ARCH_RISE := 0.55
const DECK_JOIN := -0.38
const FACE_DEPTH := 3.24
const RIVER_LEVEL := -1.35

var _near_river: ShaderMaterial


func _process(delta: float) -> void:
	var previous := _river_time
	super._process(delta)
	if _river_time != previous:
		_near_river.set_shader_parameter("river_time", _river_time)


func _build_river_footings() -> void:
	var undercroft := Node3D.new()
	undercroft.name = "BridgeFootings"
	_world.add_child(undercroft)
	var masonry := _terrain_material(Color("#65695a"), 0.27)
	var cut_stone := _terrain_material(Color("#918876"), 0.17)
	for x: float in PIER_X:
		var pier := _box(undercroft, Vector3(0.62, 1.30, FACE_DEPTH * 2.0),
			Vector3(x, DECK_JOIN - 0.64, 0), Color.WHITE)
		pier.material_override = masonry
		_box(undercroft, Vector3(0.76, 0.14, FACE_DEPTH * 2.0 + 0.12),
			Vector3(x, -1.24, 0), Color.WHITE).material_override = masonry
	for span in PIER_X.size() - 1:
		var left: float = PIER_X[span]
		var right: float = PIER_X[span + 1]
		_add_arch(undercroft, span, (left + right) * 0.5, (right - left) * 0.5 - 0.28,
			masonry, cut_stone)
	_build_near_river()


func _add_arch(parent: Node3D, span: int, center: float, radius: float,
		masonry: Material, cut_stone: Material) -> void:
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blocks := SurfaceTool.new()
	blocks.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := 14 if radius > 1.0 else 9
	for index in segments:
		var begin := lerpf(-PI * 0.5, PI * 0.5, float(index) / segments)
		var end := lerpf(-PI * 0.5, PI * 0.5, float(index + 1) / segments)
		var left := _arch_point(center, radius, begin)
		var right := _arch_point(center, radius, end)
		for facing: float in [-1.0, 1.0]:
			var surface := facing * FACE_DEPTH
			_quad(body, Vector3(left.x, left.y, surface), Vector3(right.x, right.y, surface),
				Vector3(right.x, DECK_JOIN, surface), Vector3(left.x, DECK_JOIN, surface), Vector3.BACK * facing)
			var lip := surface + facing * 0.026
			var gap := 0.010
			var inner_left := _arch_point(center, radius, begin + gap)
			var inner_right := _arch_point(center, radius, end - gap)
			var outer_left := _arch_point(center, radius, begin + gap, 0.16)
			var outer_right := _arch_point(center, radius, end - gap, 0.16)
			_quad(blocks, Vector3(inner_left.x, inner_left.y, lip), Vector3(inner_right.x, inner_right.y, lip),
				Vector3(outer_right.x, outer_right.y, lip), Vector3(outer_left.x, outer_left.y, lip), Vector3.BACK * facing)
		var span_direction := Vector3(right.x - left.x, right.y - left.y, 0)
		_quad(body, Vector3(left.x, left.y, -FACE_DEPTH), Vector3(right.x, right.y, -FACE_DEPTH),
			Vector3(right.x, right.y, FACE_DEPTH), Vector3(left.x, left.y, FACE_DEPTH),
			span_direction.cross(Vector3.BACK).normalized())
	var shell := _part(parent, body.commit(), Vector3.ZERO, Color.WHITE)
	shell.name = "StoneArch_%d" % span
	shell.material_override = masonry
	var ring := _part(shell, blocks.commit(), Vector3.ZERO, Color.WHITE)
	ring.name = "ArchStones"
	ring.material_override = cut_stone


func _arch_point(center: float, radius: float, angle: float, rim := 0.0) -> Vector2:
	return Vector2(center + (radius + rim) * sin(angle), SPRING_HEIGHT + (ARCH_RISE + rim) * cos(angle))


func _quad(mesh: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3) -> void:
	var vertices := [a, b, c, a, c, d] if (c - a).cross(b - a).dot(normal) >= 0 else [a, c, b, a, d, c]
	for vertex: Vector3 in vertices:
		mesh.set_normal(normal)
		mesh.add_vertex(vertex)


func _build_near_river() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(13.5, 5.35)
	_near_river = ShaderMaterial.new()
	_near_river.shader = NEAR_RIVER
	_near_river.set_shader_parameter("river_painting", VISTA)
	var water := _part(_world, plane, Vector3(0, RIVER_LEVEL, 4.76), Color.WHITE)
	water.name = "NearRiverSurface"
	water.material_override = _near_river
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
