extends CharacterBody3D

var visual: Node3D
var gun: Node3D
var embedded_guns: Dictionary = {}
var fallback_gun: Node3D
const GUN_NAMES := ["AK","GrenadeLauncher","Knife_1","Knife_2","Pistol","Revolver","Revolver_Small","RocketLauncher","ShortCannon","Shotgun","Shovel","SMG","Sniper","Sniper_2"]
var hit_timer := 0.0
var reload_animation := ""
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
var ai_route := PackedVector3Array()
var ai_route_goal := Vector3.INF
var ai_route_timer := 0.0
var ai_patrol_wait := 0.0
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
	find_embedded_guns(visual)
	animator = find_animator(visual)
	if animator:
		for key in animator.get_animation_list():
			if String(key).get_file() in ["Reload","Reload_Gun","Gun_Reload"]:
				reload_animation = String(key)
			if String(key).get_file() in ["Idle", "Run", "Run_Gun", "Walk", "Idle_Shoot", "Run_Shoot", "Walk_Shoot"]:
				animator.get_animation(key).loop_mode = Animation.LOOP_LINEAR
	set_weapon("AK")
	play_anim("Idle")

func find_embedded_guns(node: Node) -> void:
	# glTF includes named meshes parented to the animated right-hand bone.
	if node is MeshInstance3D:
		var key := String(node.name)
		if key in GUN_NAMES:
			embedded_guns[key] = node
			node.hide()
	for child in node.get_children():
		find_embedded_guns(child)

func set_weapon(model: String) -> void:
	if is_instance_valid(fallback_gun):
		fallback_gun.queue_free()
		fallback_gun = null
	for key in embedded_guns:
		var mesh: Node3D = embedded_guns[key]
		mesh.visible = key == model
	if embedded_guns.has(model):
		gun = embedded_guns[model]
		return
	# Older imported variants may not retain the embedded nodes.
	fallback_gun = load("res://assets/Guns/glTF/"+model+".gltf").instantiate()
	visual.add_child(fallback_gun)
	fallback_gun.position = Vector3(-0.32,1.17,0.55)
	fallback_gun.rotation.y = -PI/2.0
	fallback_gun.scale = Vector3.ONE*0.72
	gun = fallback_gun

func react_hit() -> void:
	if not dead and health > 0:
		hit_timer = 0.15
		play_anim("HitReact")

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
				animator.play(key, 0.08)
			return

func begin_reload_anim(duration: float) -> void:
	if animator == null or reload_animation.is_empty():
		return
	var clip := animator.get_animation(reload_animation)
	if clip != null:
		animator.play(reload_animation,0.08,clip.length/maxf(duration,0.05))

func face(point: Vector3) -> void:
	var target := Vector3(point.x, global_position.y, point.z)
	if global_position.distance_squared_to(target) > 0.001:
		look_at(target, Vector3.UP, true)

func move_actor(direction: Vector3, speed: float, shooting: bool = false, running: bool = false, hard_stop: bool = false, reloading: bool = false) -> void:
	var delta := get_physics_process_delta_time()
	var target := direction*speed
	var flat := Vector2(velocity.x,velocity.z)
	var desired := Vector2(target.x,target.z)
	flat = Vector2.ZERO if hard_stop else flat.move_toward(desired,((55.0 if not enemy else 32.0) if direction.length_squared()>0.01 else (72.0 if not enemy else 42.0))*delta)
	velocity.x = flat.x
	velocity.z = flat.y
	velocity.y = -1.0
	move_and_slide()
	var actual := get_real_velocity()
	flat = Vector2(actual.x,actual.z)
	if reloading and animator != null and not reload_animation.is_empty() and String(animator.current_animation) == reload_animation and animator.is_playing():
		return
	hit_timer = maxf(0.0,hit_timer-delta)
	if hit_timer > 0.0 and not shooting:
		return
	if flat.length_squared() > 0.25:
		if shooting:
			play_anim("Walk_Shoot" if speed < 5.5 else "Run_Shoot")
		elif running or speed >= 5.5:
			play_anim("Run_Gun")
		else:
			play_anim("Walk")
	else:
		play_anim("Idle_Shoot" if shooting else "Idle")
