extends CharacterBody3D

var visual: Node3D
var gun: Node3D
var animator: AnimationPlayer
var health: int = 100
var enemy: bool = false
var cooldown: float = 0.0
var origin: Vector3
var patrol: Vector3
var alert: float = 0.0
var last_seen: Vector3
var dead: bool = false
# Faction 0 = player; 1 = guards; 2 = raiders.
var faction := 0
var ai_target: Node3D
var ai_scan := 0.0
var ai_state := "PATROL"
var ai_search_time := 0.0
var ai_search_point := Vector3.ZERO
var ai_cover := Vector3.ZERO
var ai_cover_valid := false
var ai_cover_time := 0.0
var ai_block_time := 0.0
var ai_detour := Vector3.ZERO
var faction_marker: MeshInstance3D

func set_faction_marker() -> void:
	if faction == 0:
		return
	faction_marker = MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.43
	ring.outer_radius = 0.51
	faction_marker.mesh = ring
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("55b9f4") if faction == 1 else Color("f3a04c")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	faction_marker.material_override = material
	add_child(faction_marker)
	faction_marker.position.y = 0.08

func hide_faction_marker() -> void:
	if is_instance_valid(faction_marker):
		faction_marker.hide()


func setup(is_enemy: bool) -> void:
	enemy = is_enemy
	collision_layer = 2
	collision_mask = 3
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.37
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)
	var asset := "Character_Enemy" if enemy else "Character_Soldier"
	visual = load("res://assets/Characters/glTF/" + asset + ".gltf").instantiate()
	add_child(visual)
	animator = find_animator(visual)
	if animator:
		for key in animator.get_animation_list():
			if String(key).get_file() in ["Idle", "Run", "Run_Gun", "Walk", "Idle_Shoot", "Run_Shoot"]:
				animator.get_animation(key).loop_mode = Animation.LOOP_LINEAR
	set_weapon("AK")
	play_anim("Idle")

func set_weapon(model: String) -> void:
	if is_instance_valid(gun):
		visual.remove_child(gun)
		gun.queue_free()
	gun = load("res://assets/Guns/glTF/" + model + ".gltf").instantiate()
	visual.add_child(gun)
	gun.position = Vector3(-0.32, 1.17, 0.55)
	gun.rotation.y = -PI / 2.0
	gun.scale = Vector3.ONE * 0.72

func find_animator(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var result := find_animator(child)
		if result:
			return result
	return null

func play_anim(state: String) -> void:
	if not animator:
		return
	for key in animator.get_animation_list():
		if String(key).get_file() == state:
			if animator.current_animation != key or not animator.is_playing():
				animator.play(key, 0.12)
			return

func face(point: Vector3) -> void:
	var target := Vector3(point.x, global_position.y, point.z)
	if global_position.distance_squared_to(target) > 0.001:
		look_at(target, Vector3.UP, true)

func move_actor(direction: Vector3, speed: float, shooting: bool = false) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	velocity.y = -1.0
	move_and_slide()
	if direction.length_squared() > 0.01:
		play_anim("Run_Shoot" if shooting else "Run_Gun")
	else:
		play_anim("Idle_Shoot" if shooting else "Idle")
