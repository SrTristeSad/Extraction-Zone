extends Node3D
## Short-lived visual effects only. No hit detection or game-state changes.
var lifetime := 0.14
var age := 0.0
var parts: Array[MeshInstance3D] = []
var spark_velocity: Array[Vector3] = []

func material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = color
	return m

func make_mesh(mesh: Mesh, color: Color, pos: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material(color)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	node.position = pos
	parts.append(node)
	return node

func configure(start: Vector3, end: Vector3, impact: bool, actor_hit: bool, heavy: bool) -> void:
	var distance := start.distance_to(end)
	if distance < 0.01:
		return
	var direction := (end-start)/distance
	# The tracer is aligned with the gameplay ray and does not extend past the collision.
	var length := minf(distance,5.0 if heavy else 3.5)
	var beam := BoxMesh.new()
	beam.size = Vector3(0.025,0.025,length)
	var tracer := make_mesh(beam,Color(1.0,0.83,0.40,0.90),start+direction*length*0.5)
	tracer.look_at(start+direction*length,Vector3.UP)
	var flash := SphereMesh.new()
	flash.radius = 0.13 if heavy else 0.085
	flash.height = flash.radius*2.0
	var muzzle := make_mesh(flash,Color(1.0,0.79,0.30,1.0),start)
	muzzle.scale = Vector3(1.0,1.0,2.2)
	muzzle.look_at(start+direction,Vector3.UP)
	# Zero velocities distinguish muzzle/tracer from moving impact particles.
	spark_velocity.append(Vector3.ZERO)
	spark_velocity.append(Vector3.ZERO)
	if impact:
		for i in range(5 if heavy else 3):
			var sphere := SphereMesh.new()
			sphere.radius = 0.045
			sphere.height = 0.09
			var color := Color(1.0,0.88,0.55,0.9) if actor_hit else Color(0.95,0.72,0.35,0.9)
			make_mesh(sphere,color,end)
			var offset := Vector3(cos(float(i)*2.4),0.5+float(i)*0.13,sin(float(i)*2.4))
			spark_velocity.append((-direction+offset*0.8)*2.5)

func _process(delta: float) -> void:
	age += delta
	if age >= lifetime:
		queue_free()
		return
	var fade := 1.0-age/lifetime
	for i in range(parts.size()):
		var mesh := parts[i]
		var m := mesh.material_override as StandardMaterial3D
		var color := m.albedo_color
		color.a = fade
		m.albedo_color = color
		if i < spark_velocity.size():
			mesh.position += spark_velocity[i]*delta
