extends Node2D
## A native skin over one coherent painted pose; local movement never flattens a standing pose into a crouch.
var board := Node2D.new()
var skeleton := Skeleton2D.new()
var mesh := Polygon2D.new()
var overlay := Node2D.new()
var bones: Dictionary = {}
var rest_points: Dictionary = {}
var definition: Dictionary
var debug_rig := false
var weights_cache: Dictionary = {}

func configure(entry: Dictionary) -> void:
	definition = entry
	board.name = "Artwork"
	board.position = -point(entry.foot)
	add_child(board)
	skeleton.name = "Skeleton2D"
	board.add_child(skeleton)
	for row: Array in entry.bones:
		var bone := Bone2D.new()
		var id := str(row[0])
		bone.name = id
		bone.set_autocalculate_length_and_angle(false)
		bone.set_length(20)
		var at := Vector2(float(row[2]),float(row[3]))
		if str(row[1]).is_empty():
			skeleton.add_child(bone)
			bone.position = at
		else:
			var parent: Bone2D = bones[str(row[1])]
			parent.add_child(bone)
			bone.position = at-Vector2(rest_points[str(row[1])])
		bone.rest = bone.transform
		bones[id] = bone
		rest_points[id] = at
	mesh.name = "PaintedMesh"
	mesh.texture = load(str(entry.texture))
	mesh.antialiased = true
	board.add_child(mesh)
	mesh.skeleton = mesh.get_path_to(skeleton)
	var points := PackedVector2Array()
	var faces: Array[PackedInt32Array] = []
	var width := int(entry.cell[0])
	var height := int(entry.cell[1])
	var step := 10
	var columns := ceili(float(width)/step)+1
	var rows := ceili(float(height)/step)+1
	for y: int in range(rows):
		for x: int in range(columns):
			points.append(Vector2(mini(x*step,width),mini(y*step,height)))
	for y: int in range(rows-1):
		for x: int in range(columns-1):
			var a := y*columns+x
			faces.append(PackedInt32Array([a,a+1,a+columns]))
			faces.append(PackedInt32Array([a+1,a+columns+1,a+columns]))
	mesh.polygon = points
	mesh.polygons = faces
	var uv := points.duplicate()
	for i: int in range(uv.size()):
		uv[i] += point(entry.region)
	mesh.uv = uv
	for id: String in bones:
		var values := PackedFloat32Array()
		values.resize(points.size())
		weights_cache[id] = values
	for i: int in range(points.size()):
		var location := points[i]
		var torso := 1.0-smoothstep(float(entry.hip_y)-12,float(entry.hip_y)+12,location.y)
		var head := 1.0-smoothstep(float(entry.neck_y)-8,float(entry.neck_y)+8,location.y)
		if entry.has("head_box"):
			var box: Array = entry.head_box
			var rect := Rect2(float(box[0]),float(box[1]),float(box[2]),float(box[3]))
			head *= smoothstep(rect.position.x,rect.position.x+14,location.x)*(1.0-smoothstep(rect.end.x-14,rect.end.x,location.x))
		var values := {"Root":1.0-torso,"Torso":torso*(1.0-head),"Head":torso*head}
		for zone: Dictionary in entry.get("zones",[]):
			var polygon := PackedVector2Array()
			for pair: Array in zone.polygon:
				polygon.append(point(pair))
			if not Geometry2D.is_point_in_polygon(location,polygon):
				continue
			var edge_distance := INF
			for edge: int in range(polygon.size()):
				var closest := Geometry2D.get_closest_point_to_segment(location,polygon[edge],polygon[(edge+1)%polygon.size()])
				edge_distance = minf(edge_distance,closest.distance_to(location))
			var strength := smoothstep(0,float(zone.get("feather",8)),edge_distance)
			for id: String in values:
				values[id] *= 1.0-strength
			var chain: Array = zone.chain
			if chain.size()==1:
				values[str(chain[0])] = float(values.get(str(chain[0]),0.0))+strength
			else:
				var first: Vector2 = rest_points[str(chain[0])]
				var last: Vector2 = rest_points[str(chain[-1])]
				var blend := clampf((location-first).dot(last-first)/(last-first).length_squared(),0,1)
				for c: int in range(chain.size()):
					var weight := maxf(0.0,1.0-absf(blend*(chain.size()-1)-c))
					var id := str(chain[c])
					values[id] = float(values.get(id,0.0))+strength*weight
		for id: String in values:
			weights_cache[id][i] = float(values[id])
	for id: String in bones:
		mesh.add_bone(skeleton.get_path_to(bones[id]),weights_cache[id])
	overlay.name = "RigOverlay"
	overlay.z_index = 10
	add_child(overlay)
	overlay.draw.connect(draw_overlay)

func point(pair: Array) -> Vector2:
	return Vector2(float(pair[0]),float(pair[1]))

func reset_pose() -> void:
	for bone: Bone2D in bones.values():
		bone.apply_rest()

func skin_point(at: Vector2, id: String) -> Vector2:
	var bone: Bone2D = bones[id]
	var deform := skeleton.global_transform.affine_inverse()*bone.global_transform*bone.get_skeleton_rest().affine_inverse()
	return board.to_global(deform*at)

func marker(id: String) -> Vector2:
	var entry: Dictionary = definition.markers[id]
	return skin_point(point(entry.point),str(entry.bone))

func aim_hand(target_global: Vector2, angle: float) -> void:
	var upper: Bone2D = bones.Upper
	var fore: Bone2D = bones.Fore
	var hand: Bone2D = bones.Hand
	var target := board.to_local(target_global)
	var shoulder := board.to_local(upper.global_position)
	var a: Vector2 = rest_points.Upper
	var b: Vector2 = rest_points.Fore
	var c: Vector2 = rest_points.Hand
	var first := a.distance_to(b)
	var second := b.distance_to(c)
	var delta := target-shoulder
	var reach := clampf(delta.length(),absf(first-second)+.01,first+second-.01)
	var along := (first*first-second*second+reach*reach)/(2.0*reach)
	var height := sqrt(maxf(0,first*first-along*along))
	var direction := delta.normalized()
	var elbow := shoulder+direction*along+Vector2(-direction.y,direction.x)*height*float(definition.get("elbow_side",1))
	upper.global_rotation = global_rotation+(elbow-shoulder).angle()-(b-a).angle()
	fore.global_rotation = global_rotation+(target-elbow).angle()-(c-b).angle()
	hand.global_rotation = global_rotation+angle

func place_finger(at: Vector2, angle: float) -> void:
	var finger: Dictionary = definition.markers.finger
	var offset := point(finger.point)-Vector2(rest_points.Hand)
	var local_offset := offset.rotated(angle)*Vector2(absf(global_scale.x),absf(global_scale.y))
	aim_hand(at-local_offset.rotated(global_rotation),angle)

func refresh() -> void:
	overlay.queue_redraw()

func draw_overlay() -> void:
	if not debug_rig:
		return
	var positions := PackedVector2Array()
	positions.resize(mesh.polygon.size())
	for id: String in bones:
		var bone: Bone2D = bones[id]
		var deform := skeleton.global_transform.affine_inverse()*bone.global_transform*bone.get_skeleton_rest().affine_inverse()
		var weights: PackedFloat32Array = weights_cache[id]
		for i: int in range(positions.size()):
			positions[i] += (deform*mesh.polygon[i])*weights[i]
	for index: int in range(0,mesh.polygons.size(),8):
		var line := PackedVector2Array()
		for vertex: int in mesh.polygons[index]:
			line.append(positions[vertex]-point(definition.foot))
		line.append(line[0])
		overlay.draw_polyline(line,Color(.1,.4,.4,.28),.6,true)
	for bone: Bone2D in bones.values():
		var at := to_local(bone.global_position)
		if bone.get_parent() is Bone2D:
			overlay.draw_line(to_local((bone.get_parent() as Bone2D).global_position),at,Color("#b25431"),1.2,true)
		overlay.draw_circle(at,2.0,Color("#fff2a9"))
