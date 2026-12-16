class_name WuxiaNavPolygon
extends RefCounted

## Reusable 2D polygon navigation and obstacle-hole sliding helper for roaming stages.

static func to_poly(raw: Variant) -> PackedVector2Array:
	if raw is PackedVector2Array:
		return raw as PackedVector2Array
	var out := PackedVector2Array()
	if raw is Array:
		for v: Variant in raw as Array:
			if v is Vector2:
				out.append(v as Vector2)
	return out

static func point_in_poly(pt: Vector2, poly_raw: Variant) -> bool:
	var poly := to_poly(poly_raw)
	if poly.size() < 3:
		return false
	return Geometry2D.is_point_in_polygon(pt, poly)

static func _poly_centroid(poly: PackedVector2Array) -> Vector2:
	if poly.is_empty():
		return Vector2.ZERO
	var acc := Vector2.ZERO
	for v: Vector2 in poly:
		acc += v
	return acc / float(poly.size())

static func _closest_edge_hit(pt: Vector2, poly: PackedVector2Array) -> Dictionary:
	var n: int = poly.size()
	if n == 0:
		return {"point": pt, "tangent": Vector2.RIGHT, "dist_sq": 0.0}
	if n == 1:
		var d1 := pt.distance_squared_to(poly[0])
		return {"point": poly[0], "tangent": Vector2.RIGHT, "dist_sq": d1}
	var best_pt := pt
	var best_tan := Vector2.RIGHT
	var best_d2 := INF
	for i in range(n):
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var seg := b - a
		if seg.length_squared() < 0.0001:
			continue
		var c := Geometry2D.get_closest_point_to_segment(pt, a, b)
		var d2 := pt.distance_squared_to(c)
		if d2 < best_d2:
			best_d2 = d2
			best_pt = c
			best_tan = seg.normalized()
	return {"point": best_pt, "tangent": best_tan, "dist_sq": best_d2}

static func closest_point_on_poly(pt: Vector2, poly_raw: Variant) -> Vector2:
	return _closest_edge_hit(pt, to_poly(poly_raw))["point"] as Vector2

static func _push_inside_outer(pt: Vector2, outer: PackedVector2Array, margin: float) -> Vector2:
	var hit := _closest_edge_hit(pt, outer)
	var edge_pt := hit["point"] as Vector2
	var tan := hit["tangent"] as Vector2
	var n_a := Vector2(-tan.y, tan.x)
	var n_b := Vector2(tan.y, -tan.x)
	var center := _poly_centroid(outer)
	var primary := n_a if (center - edge_pt).dot(n_a) >= 0.0 else n_b
	var secondary := n_b if primary == n_a else n_a
	for d: float in [margin, 1.5, 0.5]:
		for dir: Vector2 in [primary, (center - edge_pt).normalized(), secondary]:
			if dir.length_squared() < 0.01:
				continue
			var cand := edge_pt + dir.normalized() * d
			if Geometry2D.is_point_in_polygon(cand, outer):
				return cand
	return edge_pt

static func _push_outside_hole(pt: Vector2, hole: PackedVector2Array, foot_radius: float, outer: PackedVector2Array = PackedVector2Array()) -> Vector2:
	var hit := _closest_edge_hit(pt, hole)
	var edge_pt := hit["point"] as Vector2
	var in_hole := Geometry2D.is_point_in_polygon(pt, hole)
	var has_outer := outer.size() >= 3
	if not in_hole:
		if foot_radius <= 0.0:
			return pt
		var dist := pt.distance_to(edge_pt)
		if dist >= foot_radius:
			return pt
		var away := pt - edge_pt
		if away.length_squared() < 0.0001:
			away = edge_pt - _poly_centroid(hole)
		if away.length_squared() < 0.0001:
			away = Vector2.DOWN
		var cand_r := edge_pt + away.normalized() * foot_radius
		if not has_outer or Geometry2D.is_point_in_polygon(cand_r, outer):
			return cand_r
		return pt

	var center := _poly_centroid(hole)
	var push := maxf(foot_radius, 2.0) + 1.0
	var best_valid := pt
	var best_valid_d2 := INF
	var best_any := pt
	var best_any_d2 := INF
	var n := hole.size()
	for i in range(n):
		var a := hole[i]
		var b := hole[(i + 1) % n]
		var seg := b - a
		if seg.length_squared() < 0.0001:
			continue
		var c := Geometry2D.get_closest_point_to_segment(pt, a, b)
		var tan := seg.normalized()
		var n_a := Vector2(-tan.y, tan.x)
		var n_b := Vector2(tan.y, -tan.x)
		var outward := (c - center).normalized()
		if outward.length_squared() < 0.01:
			outward = n_a
		var primary := n_a if outward.dot(n_a) >= 0.0 else n_b
		var secondary := n_b if primary == n_a else n_a
		for dir: Vector2 in [primary, outward, secondary]:
			if dir.length_squared() < 0.01:
				continue
			var cand := c + dir.normalized() * push
			if not Geometry2D.is_point_in_polygon(cand, hole):
				var d2 := pt.distance_squared_to(cand)
				if d2 < best_any_d2:
					best_any_d2 = d2
					best_any = cand
				if not has_outer or Geometry2D.is_point_in_polygon(cand, outer):
					if d2 < best_valid_d2:
						best_valid_d2 = d2
						best_valid = cand
	if best_valid_d2 < INF:
		return best_valid
	if best_any_d2 < INF:
		return best_any
	return edge_pt + (edge_pt - center).normalized() * push

static func clamp_walkable_poly(
	pt: Vector2,
	outer_raw: Variant,
	holes: Array = [],
	foot_radius: float = 0.0
) -> Vector2:
	var outer := to_poly(outer_raw)
	var cur := pt
	for hole_raw: Variant in holes:
		var hole := to_poly(hole_raw)
		if hole.size() >= 3:
			cur = _push_outside_hole(cur, hole, foot_radius, outer)
	if outer.size() >= 3 and not Geometry2D.is_point_in_polygon(cur, outer):
		cur = _push_inside_outer(cur, outer, clampf(foot_radius * 0.25, 0.5, 3.0))
	for hole_raw: Variant in holes:
		var hole2 := to_poly(hole_raw)
		if hole2.size() >= 3 and Geometry2D.is_point_in_polygon(cur, hole2):
			cur = _push_outside_hole(cur, hole2, foot_radius, outer)
	return cur

static func slide_move_poly(
	from_pt: Vector2,
	to_pt: Vector2,
	outer_raw: Variant,
	holes: Array = [],
	foot_radius: float = 0.0
) -> Vector2:
	var outer := to_poly(outer_raw)
	var direct := clamp_walkable_poly(to_pt, outer, holes, foot_radius)
	var req := to_pt - from_pt
	if req.length_squared() <= 0.0001:
		return direct
	if direct.distance_to(from_pt) > 0.25 and (direct - from_pt).dot(req) > -0.05:
		return direct
	var slide_x := clamp_walkable_poly(Vector2(to_pt.x, from_pt.y), outer, holes, foot_radius)
	var slide_y := clamp_walkable_poly(Vector2(from_pt.x, to_pt.y), outer, holes, foot_radius)
	var score_d := (direct - from_pt).dot(req)
	var score_x := (slide_x - from_pt).dot(req)
	var score_y := (slide_y - from_pt).dot(req)
	var best := direct
	var best_score := score_d
	if slide_x.distance_to(from_pt) > 0.25 and score_x > best_score:
		best = slide_x
		best_score = score_x
	if slide_y.distance_to(from_pt) > 0.25 and score_y > best_score:
		best = slide_y
		best_score = score_y
	if best.distance_to(from_pt) <= 0.25:
		return clamp_walkable_poly(from_pt, outer, holes, foot_radius)
	return best
