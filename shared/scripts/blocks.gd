extends RefCounted

static func box(parent: Node3D, pos: Vector3, size: Vector3, color: String, solid := false, tilt := 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mesh.material = mat
	var node := MeshInstance3D.new()
	node.mesh = mesh
	parent.add_child(node)
	node.position = pos
	node.rotation.x = tilt
	if solid:
		var body := StaticBody3D.new()
		node.add_child(body)
		var shape := BoxShape3D.new()
		shape.size = size
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
	return node
