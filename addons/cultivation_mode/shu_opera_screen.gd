extends Node2D
## Original paper silhouettes, joint pivots and light cues in a 240 × 110 design.
const LINEN := preload("res://addons/cultivation_mode/shu_opera_linen.gdshader")
const GONG_TIME := 0.34
const HOLD_TIME := 2.80
const INK := Color("#382422")
const CUT := Color("#78492e")
const PIN := Color("#b77744")

var width := 240.0
var role := ""
var elapsed := 0.0
var _lamp := 0.0
var _fabric: ColorRect
var _ink: Node2D


func _init() -> void:
	_fabric = ColorRect.new()
	_fabric.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fabric.material = ShaderMaterial.new()
	_fabric.material.shader = LINEN
	add_child(_fabric)
	_ink = Node2D.new()
	_ink.draw.connect(_draw_puppets)
	add_child(_ink)


func present(span: float, prepared: bool, part: String, time: float) -> void:
	width = span
	role = part
	elapsed = time
	_lamp = smoothstep(0.02, 0.72, elapsed) if not role.is_empty() else 0.0
	_fabric.position = Vector2(-width * .5, -125.0)
	_fabric.size = Vector2(width, 109.0 if prepared else 76.0)
	_fabric.material.set_shader_parameter("lamp", _lamp)
	_fabric.material.set_shader_parameter("stage_time", elapsed)
	_ink.position = Vector2(0.0, -73.0)
	_ink.scale = Vector2.ONE * minf(width / 207.0, 1.0)
	queue_redraw()
	_ink.queue_redraw()


func _draw() -> void:
	var half := width * .5
	for side in [-1, 1]:
		var x: float = half * side
		draw_line(Vector2(x + side * 4.0, -136), Vector2(x + side * 7.0, 1), Color("#593f30"), 4, true)
		draw_line(Vector2(x + side * 3.0, -133), Vector2(x + side * 6.0, -4), Color("#b28a5a"), 1, true)
		draw_line(Vector2(x + side * 8.0, -127), Vector2(x - side * 8.0, -123), Color("#916344"), 1.5, true)
		draw_line(Vector2(x + side * 7.0, -134), Vector2(x + side * 8.0, -119), Color("#8c4d39"), 2.6, true)
	draw_line(Vector2(-half - 12, -128), Vector2(half + 11, -132), Color("#705039"), 3, true)
	draw_line(Vector2(-half - 11, -129), Vector2(half + 11, -133), Color("#bd9665"), 1, true)
	if _lamp <= 0.0:
		return
	for side in [-1, 1]:
		var x: float = side * (half - 16)
		var flame_drift := sin(elapsed * 8.7 + side) * 1.4
		for radius in [12.0, 8.0, 4.0]:
			draw_circle(Vector2(x, -9), radius, Color(1.0, .63, .25, _lamp * .09), true, -1, true)
		draw_line(Vector2(x, -8), Vector2(x + flame_drift, -14), Color(1.0, .80, .48, _lamp), 2, true)
		draw_line(Vector2(x - 4, -6), Vector2(x + 4, -6), Color("#67462f"), 2, true)


func _draw_puppets() -> void:
	if role.is_empty():
		return
	var visibility := smoothstep(0.19, 0.65, elapsed)
	var pigment := Color(INK, visibility)
	var joint := Color(PIN, visibility * .82)
	var detail := Color(CUT, visibility)
	if role == "beiwa_bird":
		_beiwa_bird(pigment, detail)
	elif role in ["blades", "lesson"]:
		_fencer(-1.0, pigment, joint, detail)
		_fencer(1.0, pigment, joint, detail)
	else:
		_hand_shadows(pigment, detail)


func _beiwa_bird(pigment: Color, detail: Color) -> void:
	# A cut branch and separately hinged wing sit against the lantern cloth.
	_silhouette(Vector2.ZERO, 0.0, [
		Vector2(-99, 50), Vector2(-94, 33), Vector2(-80, 16), Vector2(-71, 2),
		Vector2(-71, -12), Vector2(-83, -28), Vector2(-96, -34), Vector2(-94, -36),
		Vector2(-78, -30), Vector2(-67, -18), Vector2(-60, -27), Vector2(-58, -41),
		Vector2(-55, -45), Vector2(-54, -28), Vector2(-61, -12), Vector2(-61, 4),
		Vector2(-50, 9), Vector2(-35, 10), Vector2(-22, 15), Vector2(-8, 16),
		Vector2(0, 14), Vector2(4, 15), Vector2(-6, 20), Vector2(-23, 19),
		Vector2(-36, 16), Vector2(-54, 17), Vector2(-69, 29), Vector2(-77, 50)
	], pigment)
	var twigs := [
		[Vector2(-83, -29), Vector2(-89, -39), Vector2(-87, -48)],
		[Vector2(-65, -17), Vector2(-49, -18), Vector2(-40, -25), Vector2(-35, -26)],
		[Vector2(-57, -31), Vector2(-45, -34), Vector2(-39, -40)],
		[Vector2(-45, 13), Vector2(-36, 1), Vector2(-27, -3)],
		[Vector2(-30, 16), Vector2(-23, 27), Vector2(-14, 30)]
	]
	for twig: Array in twigs:
		_ink.draw_polyline(PackedVector2Array(twig), pigment, 1.5, true)
	for index in range(3):
		var at := Vector2(20.0 + index * 14.0, 33.0 + index * 5.0)
		_ink.draw_line(at, at + Vector2(24 + index * 6, 0), Color(detail, detail.a * 0.29), 1.0, true)

	var arrival := smoothstep(0.43, 2.83, elapsed)
	var bird := Vector2(lerpf(99.0, -20.0, arrival),
		lerpf(-22.0, 2.0, arrival) - sin(arrival * PI) * 14.0)
	var flap := sin(elapsed * 13.0) * (1.0 - arrival) * 0.34
	_ink.draw_line(bird + Vector2(11, 8), Vector2(65, 52), Color(detail, detail.a * 0.46), 1.25, true)
	_silhouette(bird, 0.0, [
		Vector2(-23, -3), Vector2(-16, -6), Vector2(-14, -11), Vector2(-9, -15),
		Vector2(-2, -15), Vector2(4, -12), Vector2(6, -7), Vector2(12, -4),
		Vector2(21, -4), Vector2(34, -11), Vector2(36, -8), Vector2(28, 0),
		Vector2(34, 0), Vector2(28, 5), Vector2(17, 6), Vector2(12, 10),
		Vector2(3, 12), Vector2(-7, 11), Vector2(-14, 7), Vector2(-17, 1)
	], pigment)
	_silhouette(bird + Vector2(4, 2), flap, [
		Vector2(-10, 4), Vector2(-8, -3), Vector2(-1, -9), Vector2(9, -12),
		Vector2(20, -18), Vector2(22, -15), Vector2(17, -8), Vector2(27, -11),
		Vector2(26, -7), Vector2(17, 0), Vector2(12, 5), Vector2(4, 9)
	], Color("#503124", pigment.a))
	_ink.draw_circle(bird + Vector2(-10, -9), 1.6, Color(PIN, pigment.a), true, -1, true)
	_ink.draw_line(bird + Vector2(1, 5), bird + Vector2(13, 1), Color(PIN, detail.a * 0.74), 1.3, true)
	if arrival > 0.89:
		_ink.draw_polyline(PackedVector2Array([bird + Vector2(-1, 10), bird + Vector2(2, 15),
			bird + Vector2(7, 15)]), pigment, 1.5, true)


func _hand_shadows(pigment: Color, detail: Color) -> void:
	# The left hand makes the tree. The right wrist and separate thumb become a bird.
	var drift := sin(elapsed * 1.4) * .05
	var arrival := smoothstep(.58, 2.34, elapsed)
	var wing_angle := sin(elapsed * 8.2) * .19 * (1.0 - arrival) + sin(elapsed * 2.2) * .035
	_silhouette(Vector2(-45, 8), drift, [
		Vector2(-30, 36),Vector2(-20, 20),Vector2(-17, 10),Vector2(-24, 0),
		Vector2(-30, -7),Vector2(-29, -11),Vector2(-25, -13),Vector2(-19, -9),
		Vector2(-11, -1),Vector2(-13, -13),Vector2(-24, -28),Vector2(-22, -33),
		Vector2(-17, -33),Vector2(-7, -20),Vector2(-1, -9),Vector2(0, -23),
		Vector2(-3, -37),Vector2(0, -41),Vector2(5, -40),Vector2(9, -25),
		Vector2(9, -12),Vector2(15, -25),Vector2(22, -30),Vector2(27, -27),
		Vector2(24, -21),Vector2(19, -14),Vector2(17, -4),Vector2(29, -12),
		Vector2(41, -15),Vector2(46, -12),Vector2(44, -7),Vector2(31, -3),
		Vector2(21, 7),Vector2(13, 19),Vector2(9, 35)], pigment)
	_ink.draw_line(Vector2(-53, 38), Vector2(-47, 18), detail, 1.6, true)
	var bird := Vector2(lerpf(50.0, -1.0, arrival), lerpf(-16.0, 0.0, arrival) - sin(arrival * PI) * 11.0)
	_ink.draw_line(bird + Vector2(20, 14), Vector2(73.0, 43.0), Color(detail, detail.a * .59), 1.5, true)
	_silhouette(bird, 0.06, [
		Vector2(-28, -4),Vector2(-18, -10),Vector2(-14, -18),Vector2(-8, -20),
		Vector2(-2, -18),Vector2(0, -11),Vector2(10, -9),Vector2(27, -14),
		Vector2(31, -11),Vector2(21, -4),Vector2(31, -5),Vector2(33, -2),
		Vector2(21, 5),Vector2(26, 7),Vector2(24, 11),Vector2(14, 13),
		Vector2(5, 18),Vector2(-5, 16),Vector2(-13, 9),Vector2(-16, 1)], pigment)
	_silhouette(bird + Vector2(6, 2), wing_angle, [
		Vector2(-13, 0),Vector2(0, -7),Vector2(16, -19),Vector2(22, -22),
		Vector2(25, -20),Vector2(20, -11),Vector2(27, -15),Vector2(28, -12),
		Vector2(23, -5),Vector2(29, -8),Vector2(30, -4),Vector2(25, 0),
		Vector2(23, 6),Vector2(13, 10),Vector2(1, 9)], pigment)
	_ink.draw_line(bird + Vector2(3, 7), bird + Vector2(17, 2), detail, 1.5, true)
	_ink.draw_circle(bird + Vector2(-10, -13), 1.8, Color(PIN, pigment.a), true, -1, true)


func _fencer(side: float, pigment: Color, joint: Color, detail: Color) -> void:
	var index := 0.0 if side < 0.0 else .15
	var drive := smoothstep(.51 + index, 1.32 + index, elapsed)
	var sheathe := smoothstep(1.42 + index, 2.70, elapsed)
	var sway := sin(elapsed * 2.5 + index * 8.0) * .034
	var origin := Vector2(side * (55.0 - drive * 15.0 + sheathe * 9.0), 26.0)
	var lead := smoothstep(.25 + index, .60 + index, elapsed) - sheathe
	var shoulder := origin + Vector2(-side * (6.0 + lead * 4.5), -34.0 - lead * 2.0)
	var elbow := shoulder + Vector2(-side * (10.0 + drive * 6.0 - sheathe * 5.0), 11.0 - drive * 4.0)
	var wrist := elbow + Vector2(-side * (10.0 + drive * 2.0 - sheathe * 4.0), -3.0 - drive * 8.0 + sheathe * 19.0)
	_silhouette(origin, sway, [
		Vector2(-18, 13),Vector2(-13, 4),Vector2(-10, -12),Vector2(-13, -26),
		Vector2(-10, -37),Vector2(-5, -41),Vector2(-8, -49),Vector2(-9, -56),
		Vector2(-5, -63),Vector2(-2, -68),Vector2(4, -66),Vector2(9, -58),
		Vector2(13, -55),Vector2(8, -52),Vector2(6, -43),Vector2(12, -38),
		Vector2(12, -22),Vector2(7, -12),Vector2(13, 1),Vector2(17, 10),
		Vector2(12, 14),Vector2(2, 9),Vector2(-1, 1),Vector2(-4, 11)], pigment,
		Vector2(-side, 1))
	_ink.draw_line(origin + Vector2(side * 7, 11), origin + Vector2(side * 12, 19), pigment, 4.2, true)
	_ink.draw_line(origin + Vector2(-side * 8, 8), origin + Vector2(-side * 14, 19), pigment, 4.2, true)
	_ink.draw_line(origin + Vector2(-side * 9, -27), origin + Vector2(side * 8, -23), detail, 2, true)
	_ink.draw_line(origin + Vector2(side * 6, -52), origin + Vector2(side * 19, -45), pigment, 2.3, true)
	_ink.draw_line(shoulder, elbow, pigment, 9.0, true)
	_ink.draw_line(elbow, wrist, pigment, 6.0, true)
	_ink.draw_circle(shoulder, 4.6, pigment, true, -1, true)
	_ink.draw_circle(elbow, 3.8, pigment, true, -1, true)
	_ink.draw_circle(elbow, 1.4, joint, true, -1, true)
	_ink.draw_circle(wrist, 3.0, pigment, true, -1, true)
	_ink.draw_line(wrist, origin + Vector2(side * 21.0, 21.0), Color(detail, detail.a * .57), 1.1, true)
	var angle := lerpf(-1.15, -.22, drive) + sheathe * .68
	var axis := Vector2(-side * cos(angle), sin(angle))
	axis *= 1.0 - sheathe * .21
	var edge := axis.orthogonal()
	_silhouette(wrist, 0.0, [
		-axis * 7.0 - edge * 1.5, axis * 36.0 - edge * 1.9, axis * 43.0,
		axis * 37.0 + edge * 1.5, -axis * 7.0 + edge * 1.4], pigment)
	_ink.draw_line(wrist - edge * 5.0, wrist + edge * 5.0, pigment, 2.6, true)
	_ink.draw_line(wrist + axis * 8.0, wrist + axis * 33.0, joint, 0.8, true)


func _silhouette(origin: Vector2, angle: float, points: PackedVector2Array, color: Color, flip := Vector2.ONE) -> void:
	var outline := PackedVector2Array()
	for point in points:
		outline.append(origin + (point * flip).rotated(angle))
	_ink.draw_colored_polygon(outline, color)
	outline.append(outline[0])
	_ink.draw_polyline(outline, color, 1.0, true)
