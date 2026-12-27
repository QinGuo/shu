extends Node3D
## Contact-depth source-pixel silhouettes, calibrated for this moving camera.
const PAINT = preload("res://assets/art/chengdu_southgate_walk_20261114/background.png")
const LOGICAL_PAINT_SIZE := Vector2(1536.0, 1024.0)
const SHADER = preload("res://addons/cultivation_mode/dock_corner_furniture.gdshader")

func setup(stage: Node, pieces: Array) -> void:
	name = "SouthgateDepthProps"
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("painting",PAINT)
	for piece: Dictionary in pieces:
		var outline := PackedVector2Array()
		var vertices := PackedVector3Array()
		var uv := PackedVector2Array()
		var ground: Vector3 = stage.logical_to_world(Vector2(0,float(piece.ground_y)))
		for point: Array in piece.polygon:
			var at := Vector2(point[0],point[1])
			outline.append(at)
			vertices.append(Vector3(at.x/stage.PIXELS,(float(piece.ground_y)-at.y)/(stage.PIXELS*cos(PI/4)),ground.z))
			uv.append(at/LOGICAL_PAINT_SIZE)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_INDEX] = Geometry2D.triangulate_polygon(outline)
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var instance := MeshInstance3D.new()
		instance.name = str(piece.id)
		instance.mesh = mesh
		instance.material_override = material
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)
