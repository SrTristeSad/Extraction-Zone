extends Node3D

const Actor = preload("res://scripts/actor.gd")
const RaidMap = preload("res://scripts/raid_map.gd")
const RaidLayout = preload("res://scripts/raid_layout.gd")
const SAVE = "user://extraction_zone.json"
const LIMIT = 44.0
var rng := RandomNumberGenerator.new()
var world: Node3D
var raid_layout: Dictionary = {}
var zone_label: Label
var player: Actor
var camera: Camera3D
var enemies: Array = []
var loot: Array = []
var mode := "base"
var bank := 150
var stash := 0
var raids := 0
var wins := 0
var ammo := 24
var reserve := 72
const BAG_SLOTS := 8
const MEDKIT_LIMIT := 3
const WEAPONS := [
	{"name":"AK", "model":"AK", "mag":24, "reserve":72, "damage":24, "delay":0.16, "reload":1.25, "range":36.0, "price":0},
	{"name":"SMG", "model":"SMG", "mag":32, "reserve":96, "damage":16, "delay":0.10, "reload":1.05, "range":25.0, "price":180},
	{"name":"Rifle de precisao", "model":"Sniper", "mag":5, "reserve":25, "damage":65, "delay":0.85, "reload":1.75, "range":50.0, "price":350}
]
var inventory: Array[Dictionary] = []
var bag := 0
var weapon_index := 0
const DEPOT_LIMIT := 32
var depot: Array[Dictionary] = []
var weapon_stock: Array[int] = [0,0,0]
var armor_condition := 0
var depot_list: ItemList
var depot_info: Label
var sell_button: Button
var sell_all_button: Button
var recover_button: Button
var repair_button: Button
var armor_enabled := false
var armor := 0
var inventory_open := false
var selected_slot := 0
var inventory_panel: PanelContainer
var inventory_text: Label
var weapon_button: Button
var armor_button: Button
var weapon_choice: OptionButton
var action_lock := 0.0
var medkits := 1
var reload_time := 0.0
var fire_time := 0.0
var extraction := 0.0
var raid_time := 0.0
var notice := ""
var notice_time := 0.0
var previous := {}
var hud: Label
var hint: Label
var bag_label: Label
var hp_bar: ProgressBar
var extract_bar: ProgressBar
var overlay: CenterContainer
var base_title: Label
var base_info: Label
var start_button: Button
var buy_button: Button
var result := "Prepare-se para a primeira expedicao."
var upgrade := 0
var sprint := false
var extraction_point := Vector3(34, 0, -34)
const WEST_EXIT := Vector3(-34, 0, -34)
const RAID_LIMIT := 600.0
const CONTRACT_TARGET := 3
var exit_active := Vector3.ZERO
var contract_crates := 0
var kills := 0
var contract_label: Label
var map_display: RaidMap
var zoom_target := 21.0
var stamina := 100.0
var stamina_bar: ProgressBar
var exhausted := false

func _ready() -> void:
	rng.randomize()
	load_save()
	make_ui()
	show_base()

func mat(color: Color, glow: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.9
	if glow:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func box_mesh(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mesh.mesh = b
	mesh.material_override = mat(color)
	parent.add_child(mesh)
	mesh.position = pos
	return mesh

func solid_box(pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	world.add_child(body)
	body.position = pos
	var shape := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = size
	shape.shape = b
	body.add_child(shape)
	box_mesh(body, Vector3.ZERO, size, color)

func prop(asset: String, pos: Vector3, angle: float = 0.0, size: Vector3 = Vector3.ZERO) -> Node3D:
	var node: Node3D = load("res://assets/Environment/glTF/" + asset + ".gltf").instantiate()
	world.add_child(node)
	node.position = pos
	node.rotation.y = angle
	if size != Vector3.ZERO:
		var body := StaticBody3D.new()
		node.add_child(body)
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = size
		cs.shape = b
		body.add_child(cs)
		cs.position.y = size.y * 0.5
	return node

func make_world() -> void:
	if is_instance_valid(world):
		world.free()
	world = Node3D.new()
	add_child(world)
	var env := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_COLOR
	settings.background_color = Color("80929a")
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("e2edf1")
	settings.ambient_light_energy = 0.85
	env.environment = settings
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -32, 0)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	world.add_child(sun)
	solid_box(Vector3(0,-0.2,0), Vector3(94,0.4,94), Color("777c62"))
	var road_x := float(raid_layout.road_x)
	var road_z := float(raid_layout.road_z)
	box_mesh(world, Vector3(road_x,0.015,0), Vector3(11,0.025,88), Color("555c60"))
	box_mesh(world, Vector3(0,0.02,road_z), Vector3(88,0.025,9), Color("555c60"))
	for i in range(-8,9):
		if absf(float(i)*5.0-road_z) > 5.0:
			box_mesh(world, Vector3(road_x,0.04,i*5), Vector3(0.16,0.02,2.4), Color("c4bda3"))
		if absf(float(i)*5.0-road_x) > 6.0:
			box_mesh(world, Vector3(i*5,0.04,road_z), Vector3(2.4,0.02,0.16), Color("c4bda3"))
	for x in [-45,45]:
		solid_box(Vector3(x,0.65,0), Vector3(1,1.3,92), Color("59605c"))
	for z in [-45,45]:
		solid_box(Vector3(0,0.65,z), Vector3(90,1.3,1), Color("59605c"))
	for sector in raid_layout.sectors:
		var center: Vector3 = sector.center
		box_mesh(world, center+Vector3(0,0.035,0), Vector3(24,0.05,24), Color(str(sector.color)))
		var sign := Label3D.new()
		sign.text = str(sector.name)
		sign.font_size = 60
		sign.pixel_size = 0.013
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sign.modulate = Color("e3e6d5")
		world.add_child(sign)
		sign.position = center + Vector3(0,3.4,0)
	for entry in raid_layout.props:
		prop(str(entry.asset),entry.position,float(entry.angle),entry.size)
	for entry in raid_layout.trees:
		prop(str(entry.asset),entry.position,float(entry.angle),Vector3(0.8,3,0.8))
	map_display.configure(raid_layout)
	mark_exit(extraction_point, "NASCENTE")
	mark_exit(WEST_EXIT, "POENTE")
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = zoom_target
	camera.current = true
	world.add_child(camera)

func mark_exit(point: Vector3, title: String) -> void:
	var ring := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 3.5
	cylinder.bottom_radius = 3.5
	cylinder.height = 0.05
	ring.mesh = cylinder
	ring.material_override = mat(Color("4cae72"),true)
	world.add_child(ring)
	ring.position = point + Vector3(0,0.06,0)
	var sign := Label3D.new()
	sign.text = "EXTRACAO / " + title
	sign.font_size = 65
	sign.pixel_size = 0.012
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	world.add_child(sign)
	sign.position = point + Vector3(0,2.2,0)

func spawn_actor(pos: Vector3, hostile: bool) -> Actor:
	var actor := Actor.new()
	world.add_child(actor)
	actor.position = pos
	actor.setup(hostile)
	actor.origin = pos
	actor.patrol = pos
	return actor

func weapon() -> Dictionary:
	return WEAPONS[weapon_index]

func start_raid() -> void:
	if mode != "base":
		return
	if weapon_index != 0 and weapon_stock[weapon_index] <= 0:
		weapon_index = 0
	if weapon_index != 0:
		weapon_stock[weapon_index] -= 1
	armor = armor_condition if armor_enabled else 0
	if armor_enabled:
		armor_condition = 0
	# Debit equipment before entry so closing the game cannot undo a loss.
	save_game()
	mode = "raid"
	overlay.hide()
	raid_layout = RaidLayout.build(rng.randi())
	make_world()
	enemies.clear()
	loot.clear()
	ammo = int(weapon().mag)
	reserve = int(weapon().reserve)
	inventory.clear()
	inventory_open = false
	inventory_panel.hide()
	selected_slot = 0
	action_lock = 0.25
	bag = 0
	medkits = 1
	reload_time = 0
	fire_time = 0.3
	extraction = 0
	raid_time = 0
	contract_crates = 0
	kills = 0
	stamina = 100.0
	exhausted = false
	exit_active = Vector3.ZERO
	previous.clear()
	player = spawn_actor(raid_layout.spawn, false)
	player.set_weapon(str(weapon().model))
	for pos in raid_layout.enemies:
		var hostile := spawn_actor(pos, true)
		var enemy_weapon := rng.randi_range(0,2)
		hostile.set_meta("weapon_index",enemy_weapon)
		hostile.set_weapon(str(WEAPONS[enemy_weapon].model))
		hostile.health = 70
		hostile.cooldown = rng.randf_range(0.3,1.2)
		enemies.append(hostile)
	for crate in raid_layout.crates:
		spawn_loot(crate.position,int(crate.value),"Crate")
	for pos in raid_layout.health:
		spawn_loot(pos,0,"Health")
	update_camera(1.0)
	announce(str(raid_layout.name) + " | Contrato: 3 caixas. Saidas ao norte.")

func spawn_loot(pos: Vector3, value: int, kind: String, saved: Dictionary = {}) -> void:
	var data := saved.duplicate()
	if data.is_empty():
		data = {"kind":kind, "value":value, "name":"Suprimentos", "model":"Crate"}
		match kind:
			"Health":
				data.name = "Kit medico"
				data.model = "Health"
			"Weapon":
				data.name = "AK recuperada"
				data.weapon_index = 0
				data.model = "CardboardBoxes_1"
			"Salvage":
				data.name = "Pecas de equipamento"
				data.model = "CardboardBoxes_2"
	var node: Node3D
	if data.kind == "Weapon":
		var recovered_index := clampi(int(data.get("weapon_index",0)),0,WEAPONS.size()-1)
		node = load("res://assets/Guns/glTF/" + str(WEAPONS[recovered_index].model) + ".gltf").instantiate()
		world.add_child(node)
		node.position = pos + Vector3(0,0.15,0)
	else:
		node = prop(str(data.model),pos)
	var label := Label3D.new()
	label.text = str(data.name).to_upper()
	label.font_size = 42
	label.pixel_size = 0.007
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("ffe3a0")
	node.add_child(label)
	label.position.y = 1.25
	loot.append({"node": node, "data": data})

func recount_bag() -> void:
	bag = 0
	contract_crates = 0
	for item in inventory:
		bag += int(item.value)
		if item.kind == "Crate":
			contract_crates += 1

func refresh_inventory() -> void:
	var lines := PackedStringArray(["MOCHILA | %d/%d slots | %d creditos" % [inventory.size(),BAG_SLOTS,bag], ""])
	for i in range(BAG_SLOTS):
		var line := "Vazio"
		if i < inventory.size():
			line = "%s  |  %d cr" % [inventory[i].name,inventory[i].value]
		lines.append(("> " if selected_slot == i else "   ") + "%d. %s" % [i+1,line])
	lines.append("\n1-8 selecionar | G largar | TAB fechar\nO combate continua enquanto a mochila esta aberta.")
	inventory_text.text = "\n".join(lines)

func drop_selected() -> void:
	if selected_slot >= inventory.size():
		return
	var item: Dictionary = inventory.pop_at(selected_slot)
	spawn_loot(player.position + Vector3(0.8,0,0.0), int(item.value), str(item.kind), item)
	recount_bag()
	refresh_inventory()
	announce("Item largado: " + str(item.name))

func pressed_once(key: Key) -> bool:
	var now := Input.is_physical_key_pressed(key)
	var before: bool = previous.get(key,false)
	previous[key] = now
	return now and not before

func _physics_process(delta: float) -> void:
	if mode != "raid":
		return
	raid_time += delta
	if raid_time >= RAID_LIMIT:
		finish(false,"Tempo esgotado. Evacuacao encerrada.")
		return
	fire_time = maxf(0,fire_time-delta)
	notice_time = maxf(0,notice_time-delta)
	if pressed_once(KEY_ESCAPE):
		finish(false,"Expedicao abandonada.")
		return
	action_lock = maxf(0.0,action_lock-delta)
	if pressed_once(KEY_TAB):
		inventory_open = not inventory_open
		inventory_panel.visible = inventory_open
		action_lock = 0.25
		refresh_inventory()
	for i in range(BAG_SLOTS):
		if pressed_once([KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8][i]) and inventory_open:
			selected_slot = i
			refresh_inventory()
	if pressed_once(KEY_G) and inventory_open:
		drop_selected()
	var movement := Vector3(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),0,float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))).normalized()
	var aim := mouse_ground()
	if not inventory_open:
		player.face(aim)
	else:
		movement = Vector3.ZERO
	if exhausted and stamina >= 25.0:
		exhausted = false
	sprint = Input.is_physical_key_pressed(KEY_SHIFT) and movement.length_squared() > 0.01 and not exhausted
	if sprint:
		stamina = maxf(0.0, stamina - delta * 19.0)
		if stamina <= 0.0:
			exhausted = true
			sprint = false
	else:
		stamina = minf(100.0, stamina + delta * 13.0)
	var firing := not inventory_open and action_lock <= 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not sprint and reload_time <= 0 and ammo > 0
	player.move_actor(movement, 7.0 if sprint else 4.7, firing)
	if reload_time > 0:
		reload_time -= delta
		if reload_time <= 0:
			var count := mini(int(weapon().mag)-ammo,reserve)
			ammo += count
			reserve -= count
	if pressed_once(KEY_R) and not inventory_open:
		begin_reload()
	if not inventory_open and action_lock <= 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and ammo <= 0 and not sprint:
		begin_reload()
	if firing and fire_time <= 0 and reload_time <= 0:
		if ammo > 0:
			ammo -= 1
			fire_time = float(weapon().delay)
			shoot(player,aim,int(weapon().damage)+upgrade*5,float(weapon().range))
			for hostile in enemies:
				if is_instance_valid(hostile) and not hostile.dead and hostile.position.distance_to(player.position) < 23:
					hostile.alert = 5.0
					hostile.last_seen = player.position
		else:
			begin_reload()
	if pressed_once(KEY_E) and not inventory_open:
		collect_nearby()
	if pressed_once(KEY_H) and not inventory_open and medkits > 0 and player.health < 100:
		medkits -= 1
		player.health = mini(100,player.health+45)
		announce("Tratamento aplicado.")
	for hostile in enemies:
		if is_instance_valid(hostile) and not hostile.dead:
			update_enemy(hostile,delta)
			if player.health <= 0:
				finish(false,"Voce morreu na zona hostil.")
				return
	var nearest := nearest_exit()
	if player.position.distance_to(nearest) < 3.5:
		if exit_active != nearest:
			extraction = 0.0
			exit_active = nearest
		extraction += delta
		if extraction >= 5.0:
			finish(true,"Extracao concluida.")
			return
	else:
		extraction = 0
		exit_active = Vector3.ZERO
	update_camera(delta)
	update_hud()

func nearest_exit() -> Vector3:
	return WEST_EXIT if player.position.distance_squared_to(WEST_EXIT) < player.position.distance_squared_to(extraction_point) else extraction_point

func _unhandled_input(event: InputEvent) -> void:
	if mode != "raid":
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_target = maxf(14.0, zoom_target - 2.0)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_target = minf(38.0, zoom_target + 2.0)

func mouse_ground() -> Vector3:
	var mouse := get_viewport().get_mouse_position()
	var origin := camera.project_ray_origin(mouse)
	var direction := camera.project_ray_normal(mouse)
	var hit: Variant = Plane(Vector3.UP,0).intersects_ray(origin,direction)
	return hit if hit != null else player.position + Vector3.FORWARD

func update_camera(delta: float) -> void:
	var target: Vector3 = player.position + Vector3(0,23,19)
	camera.position = camera.position.lerp(target, minf(1,delta*8))
	camera.size = lerpf(camera.size, zoom_target, minf(1,delta*8))
	camera.look_at(camera.position-Vector3(0,23,19),Vector3.UP)

func begin_reload() -> void:
	if ammo < int(weapon().mag) and reserve > 0 and reload_time <= 0:
		reload_time = float(weapon().reload)

func ray(from: Vector3, to: Vector3, shooter: Actor) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from,to,3,[shooter.get_rid()])
	return world.get_world_3d().direct_space_state.intersect_ray(query)

func shoot(shooter: Actor, target: Vector3, damage: int, distance: float) -> void:
	var start := shooter.position + Vector3(0,1.15,0)
	var dir := Vector3(target.x-start.x,0,target.z-start.z).normalized()
	if dir.length_squared() < 0.001:
		return
	var end := start + dir * distance
	var hit := ray(start,end,shooter)
	if not hit.is_empty():
		end = hit.position
		var victim = hit.collider
		if victim is Actor and victim != shooter and not victim.dead:
			if victim == player and armor > 0:
				var absorbed := mini(armor,ceili(damage * 0.5))
				armor -= absorbed
				damage -= absorbed
			victim.health -= damage
			if victim.health <= 0 and victim.enemy:
				victim.dead = true
				if shooter == player:
					kills += 1
				victim.collision_layer = 0
				victim.collision_mask = 0
				victim.play_anim("Death")
				if rng.randf() < 0.35:
					var idx := int(victim.get_meta("weapon_index",0))
					var price := maxi(45,int(WEAPONS[idx].price * 0.4))
					spawn_loot(victim.position,price,"Weapon",{"kind":"Weapon","value":price,"name":str(WEAPONS[idx].name)+" recuperada","model":"CardboardBoxes_1","weapon_index":idx})
				else:
					spawn_loot(victim.position,rng.randi_range(35,60),"Salvage")
	var length := start.distance_to(end)
	if length > 0.05:
		var tracer := box_mesh(world,(start+end)*0.5,Vector3(0.045,0.045,length),Color("ffd26f"))
		tracer.material_override = mat(Color("ffd26f"),true)
		tracer.look_at(end)
		get_tree().create_timer(0.08).timeout.connect(func():
			if is_instance_valid(tracer):
				tracer.queue_free())

func update_enemy(hostile: Actor, delta: float) -> void:
	hostile.cooldown -= delta
	hostile.alert = maxf(0,hostile.alert-delta)
	var distance := hostile.position.distance_to(player.position)
	var visible := false
	if distance < 18:
		var hit := ray(hostile.position+Vector3(0,1.1,0),player.position+Vector3(0,1.1,0),hostile)
		visible = not hit.is_empty() and hit.collider == player
	if visible:
		hostile.alert = 6
		hostile.last_seen = player.position
	var target: Vector3 = hostile.patrol
	var speed := 1.8
	if hostile.alert > 0:
		target = hostile.last_seen
		speed = 3.3
	elif hostile.position.distance_to(target) < 1.1:
		hostile.patrol = hostile.origin + Vector3(rng.randf_range(-5,5),0,rng.randf_range(-5,5))
		target = hostile.patrol
	hostile.face(player.position if visible else target)
	var direction := (target-hostile.position).normalized()
	direction.y = 0
	if visible and distance < 10:
		direction = Vector3.ZERO
		if hostile.cooldown <= 0:
			var idx := int(hostile.get_meta("weapon_index",0))
			hostile.cooldown = rng.randf_range(0.85,1.5) * [1.0,0.75,1.6][idx]
			shoot(hostile,player.position+Vector3(rng.randf_range(-0.8,0.8),0,rng.randf_range(-0.8,0.8)),[9,6,16][idx],20.0)
	elif hostile.position.distance_to(target) < 0.6:
		direction = Vector3.ZERO
	if direction.length_squared() > 0.01:
		var ahead := hostile.position + Vector3(0,0.65,0)
		var block := ray(ahead,ahead+direction*1.5,hostile)
		if not block.is_empty() and block.collider is StaticBody3D:
			var left := direction.rotated(Vector3.UP,PI/2)
			var right := -left
			var left_hit := ray(ahead,ahead+left*2.2,hostile)
			var right_hit := ray(ahead,ahead+right*2.2,hostile)
			if left_hit.is_empty() and right_hit.is_empty():
				direction = left if (ahead+left*2.2).distance_to(target) <= (ahead+right*2.2).distance_to(target) else right
			elif left_hit.is_empty():
				direction = left
			elif right_hit.is_empty():
				direction = right
			else:
				direction = -direction
	hostile.move_actor(direction,speed,visible and distance < 10)

func nearest_loot() -> int:
	var best := -1
	var distance := 2.3
	for i in range(loot.size()):
		var d: float = player.position.distance_to(loot[i].node.position)
		if d < distance:
			best = i
			distance = d
	return best

func collect_nearby() -> void:
	var best := nearest_loot()
	if best < 0:
		announce("Nenhum item ao alcance.")
		return
	var entry: Dictionary = loot[best]
	var item: Dictionary = entry.data
	if item.kind == "Health":
		if medkits >= MEDKIT_LIMIT:
			announce("Cinto medico cheio.")
			return
		medkits += 1
		announce("Kit medico coletado.")
	else:
		if inventory.size() >= BAG_SLOTS:
			announce("Mochila cheia. TAB para gerenciar os slots.")
			return
		inventory.append(item)
		recount_bag()
		var extra := 0
		if item.kind == "Crate" and not item.get("opened",false):
			extra = 8
			item.opened = true
		elif item.kind != "Crate" and not item.get("opened",false):
			extra = 12
			item.opened = true
		reserve += extra
		announce("%s | +%d creditos | +%d municao" % [item.name,item.value,extra])
	entry.node.queue_free()
	loot.remove_at(best)
	refresh_inventory()

func announce(message: String) -> void:
	notice = message
	notice_time = 3.5

func finish(success: bool, message: String) -> void:
	raids += 1
	if success:
		wins += 1
		stash += bag
		var bonus := 75 if contract_crates >= CONTRACT_TARGET else 0
		var overflow := 0
		var stored := 0
		for item in inventory:
			if depot.size() < DEPOT_LIMIT:
				depot.append(item.duplicate(true))
				stored += 1
			else:
				overflow += int(item.value)
		bank += bonus + overflow
		if weapon_index != 0:
			weapon_stock[weapon_index] += 1
		if armor_enabled:
			armor_condition = maxi(0,armor)
		result = "%s\nItens guardados: %d | Venda excedente: %d cr\nContrato: +%d | Abates: %d" % [message,stored,overflow,bonus,kills]
	else:
		result = "%s\nSaque perdido: %d cr | Abates: %d\nEquipamento levado foi perdido (AK inicial gratuita)." % [message,bag,kills]
	if armor_condition <= 0:
		armor_enabled = false
	if weapon_index != 0 and weapon_stock[weapon_index] <= 0:
		weapon_index = 0
	result = "%s | Zona %s\n%s" % [str(raid_layout.name),str(raid_layout.seed),result]
	inventory.clear()
	bag = 0
	save_game()
	show_base()

func load_save() -> void:
	if not FileAccess.file_exists(SAVE):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not data is Dictionary:
		return
	bank = maxi(0,int(data.get("bank",150)))
	stash = int(data.get("stash",0))
	raids = int(data.get("raids",0))
	wins = int(data.get("wins",0))
	upgrade = clampi(int(data.get("upgrade",0)),0,4)
	if data.has("weapon_stock"):
		var saved_stock: Array = data.get("weapon_stock",[])
		for idx in range(1,mini(saved_stock.size(),WEAPONS.size())):
			weapon_stock[idx] = maxi(0,int(saved_stock[idx]))
	else:
		# Migrate each purchased weapon from v0.3 into a physical copy.
		for idx in data.get("unlocked",[0]):
			var n := int(idx)
			if n > 0 and n < WEAPONS.size():
				weapon_stock[n] = 1
	armor_condition = clampi(int(data.get("armor_condition",60 if data.get("armor_unlocked",false) else 0)),0,60)
	armor_enabled = armor_condition > 0 and bool(data.get("armor_enabled",false))
	weapon_index = clampi(int(data.get("weapon_index",0)),0,WEAPONS.size()-1)
	if weapon_index > 0 and weapon_stock[weapon_index] <= 0:
		weapon_index = 0
	for item in data.get("depot",[]):
		if item is Dictionary and item.has("name") and item.has("value") and item.has("kind") and depot.size() < DEPOT_LIMIT:
			depot.append(item)

func save_game() -> void:
	var file := FileAccess.open(SAVE,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"version":4,"bank":bank,"stash":stash,"raids":raids,"wins":wins,"upgrade":upgrade,"weapon_stock":weapon_stock,"weapon_index":weapon_index,"armor_condition":armor_condition,"armor_enabled":armor_enabled,"depot":depot}))

func buy_upgrade() -> void:
	var cost := 100 + upgrade*80
	if bank >= cost and upgrade < 4:
		bank -= cost
		upgrade += 1
		save_game()
		show_base()

func choose_weapon(index: int) -> void:
	if index == 0 or weapon_stock[index] > 0:
		weapon_index = index
		save_game()
	refresh_loadout()

func buy_weapon() -> void:
	var idx := weapon_choice.selected
	if mode != "base" or idx <= 0:
		return
	var cost := int(WEAPONS[idx].price)
	if bank >= cost:
		bank -= cost
		weapon_stock[idx] += 1
		weapon_index = idx
		save_game()
		show_base()

func toggle_armor() -> void:
	if armor_condition <= 0:
		if bank < 160:
			return
		bank -= 160
		armor_condition = 60
		armor_enabled = true
	else:
		armor_enabled = not armor_enabled
	save_game()
	show_base()

func repair_armor() -> void:
	var cost := (60-armor_condition)*2
	if mode == "base" and armor_condition > 0 and cost > 0 and bank >= cost:
		bank -= cost
		armor_condition = 60
		save_game()
		show_base()

func refresh_loadout() -> void:
	var idx := weapon_choice.selected
	if idx < 0:
		return
	var data: Dictionary = WEAPONS[idx]
	weapon_button.disabled = idx == 0 or bank < int(data.price)
	weapon_button.text = "AK de emergencia (gratuita)" if idx == 0 else "Comprar %s (%d cr) | Estoque: %d" % [data.name,data.price,weapon_stock[idx]]
	armor_button.text = ("%s colete (%d/60)" % ["Remover" if armor_enabled else "Equipar",armor_condition]) if armor_condition > 0 else "Comprar colete (160 cr)"
	armor_button.disabled = armor_condition <= 0 and bank < 160
	var repair_cost := (60-armor_condition)*2
	repair_button.text = "Reparar colete (%d cr)" % repair_cost
	repair_button.disabled = armor_condition <= 0 or armor_condition >= 60 or bank < repair_cost
	var unavailable := idx != 0 and weapon_stock[idx] <= 0
	start_button.disabled = unavailable
	start_button.text = "SEM ESTOQUE: compre ou selecione outra arma" if unavailable else "INICIAR EXPEDICAO | " + str(weapon().name)

func selected_depot_index() -> int:
	var selection := depot_list.get_selected_items()
	return selection[0] if not selection.is_empty() else -1

func refresh_depot() -> void:
	depot_list.clear()
	var total := 0
	for item in depot:
		total += int(item.value)
		depot_list.add_item("%s | %d cr" % [item.name,item.value])
	depot_info.text = "%d/%d slots | Valor: %d cr" % [depot.size(),DEPOT_LIMIT,total]
	sell_all_button.disabled = depot.is_empty()
	refresh_depot_actions()

func refresh_depot_actions() -> void:
	var idx := selected_depot_index()
	var valid := idx >= 0 and idx < depot.size()
	sell_button.disabled = not valid
	recover_button.disabled = true
	if valid and depot[idx].kind == "Weapon":
		var recovered := int(depot[idx].get("weapon_index",0))
		recover_button.disabled = recovered <= 0 or recovered >= WEAPONS.size()

func sell_depot(all_items: bool) -> void:
	if mode != "base":
		return
	if all_items:
		for item in depot:
			bank += int(item.value)
		depot.clear()
	else:
		var idx := selected_depot_index()
		if idx < 0 or idx >= depot.size():
			return
		bank += int(depot[idx].value)
		depot.remove_at(idx)
	save_game()
	show_base()

func recover_weapon() -> void:
	if mode != "base":
		return
	var idx := selected_depot_index()
	if idx < 0 or idx >= depot.size() or depot[idx].kind != "Weapon":
		return
	var recovered := int(depot[idx].get("weapon_index",0))
	if recovered <= 0 or recovered >= WEAPONS.size():
		return
	weapon_stock[recovered] += 1
	weapon_index = recovered
	depot.remove_at(idx)
	save_game()
	show_base()

func show_base() -> void:
	mode = "base"
	inventory_open = false
	inventory_panel.hide()
	if is_instance_valid(world):
		remove_child(world)
		world.queue_free()
		world = null
	overlay.show()
	hud.hide()
	bag_label.hide()
	hp_bar.hide()
	extract_bar.hide()
	hint.hide()
	contract_label.hide()
	zone_label.hide()
	map_display.hide()
	stamina_bar.hide()
	base_info.text = "%s\n\nCreditos: %d   |   Valor extraido historico: %d\nExpedicoes: %d   |   Extracoes: %d\nArma: nivel %d" % [result,bank,stash,raids,wins,upgrade+1]
	buy_button.text = "Melhorar arma — %d creditos" % (100+upgrade*80) if upgrade < 4 else "Arma no nivel maximo"
	buy_button.disabled = bank < 100+upgrade*80 or upgrade >= 4
	for idx in range(WEAPONS.size()):
		weapon_choice.set_item_text(idx,"%s | %s" % [WEAPONS[idx].name,"gratuita" if idx == 0 else str(weapon_stock[idx])+" em estoque"])
	weapon_choice.select(weapon_index)
	refresh_loadout()
	refresh_depot()

func update_hud() -> void:
	hud.show()
	bag_label.show()
	hp_bar.show()
	hint.show()
	hud.text = "VIDA %d/100 | COLETE %d | %s %d/%d%s | KITS %d" % [maxi(0,player.health),armor,weapon().name,ammo,reserve," RECARGA" if reload_time>0 else "",medkits]
	hp_bar.value = player.health
	var dir: Vector3 = nearest_exit()-player.position
	var compass := "N" if dir.z < 0 else "S"
	compass += "L" if dir.x > 0 else "O"
	bag_label.text = "MOCHILA %d/%d (%d cr) | EXTRACAO %dm %s" % [inventory.size(),BAG_SLOTS,bag,int(dir.length()),compass]
	var remaining := maxi(0,ceili(RAID_LIMIT-raid_time))
	contract_label.show()
	contract_label.text = "EVACUACAO %02d:%02d | CONTRATO %d/%d | ABATES %d" % [int(remaining/60.0),remaining%60,mini(contract_crates,CONTRACT_TARGET),CONTRACT_TARGET,kills]
	contract_label.modulate = Color("ff8a75") if remaining < 60 else Color.WHITE
	stamina_bar.show()
	stamina_bar.value = stamina
	zone_label.show()
	zone_label.text = "%s | Zona %s" % [str(raid_layout.name),str(raid_layout.seed)]
	map_display.show()
	map_display.refresh(player.position, [extraction_point, WEST_EXIT])
	var nearby := nearest_loot()
	var idle_hint := "WASD | Mouse | R recarga | E coletar | H curar | Shift correr | TAB mochila"
	if nearby >= 0:
		idle_hint = "E - Coletar: " + str(loot[nearby].data.name)
	hint.text = notice if notice_time > 0 else idle_hint
	extract_bar.visible = extraction > 0
	extract_bar.value = extraction

func make_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	hud = Label.new()
	hud.position = Vector2(25,18)
	hud.add_theme_font_size_override("font_size",22)
	hud.add_theme_color_override("font_outline_color",Color.BLACK)
	hud.add_theme_constant_override("outline_size",6)
	root.add_child(hud)
	hp_bar = ProgressBar.new()
	hp_bar.position = Vector2(25,50)
	hp_bar.size = Vector2(240,14)
	hp_bar.show_percentage = false
	hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hp_bar)
	bag_label = Label.new()
	bag_label.position = Vector2(25,74)
	bag_label.add_theme_font_size_override("font_size",19)
	bag_label.add_theme_color_override("font_outline_color",Color.BLACK)
	bag_label.add_theme_constant_override("outline_size",6)
	root.add_child(bag_label)
	contract_label = Label.new()
	contract_label.position = Vector2(25,105)
	contract_label.add_theme_font_size_override("font_size",18)
	contract_label.add_theme_color_override("font_outline_color",Color.BLACK)
	contract_label.add_theme_constant_override("outline_size",6)
	root.add_child(contract_label)
	stamina_bar = ProgressBar.new()
	stamina_bar.position = Vector2(25,131)
	stamina_bar.size = Vector2(240,10)
	stamina_bar.show_percentage = false
	stamina_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stamina_style := StyleBoxFlat.new()
	stamina_style.bg_color = Color("e4bb58")
	stamina_bar.add_theme_stylebox_override("fill",stamina_style)
	root.add_child(stamina_bar)
	zone_label = Label.new()
	zone_label.position = Vector2(25,147)
	zone_label.add_theme_font_size_override("font_size",16)
	zone_label.add_theme_color_override("font_outline_color",Color.BLACK)
	zone_label.add_theme_constant_override("outline_size",5)
	zone_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(zone_label)
	map_display = RaidMap.new()
	root.add_child(map_display)
	map_display.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	map_display.offset_left = -205
	map_display.offset_right = -15
	map_display.offset_top = 15
	map_display.offset_bottom = 205
	hint = Label.new()
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -50
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",18)
	hint.add_theme_color_override("font_outline_color",Color.BLACK)
	hint.add_theme_constant_override("outline_size",6)
	root.add_child(hint)
	extract_bar = ProgressBar.new()
	extract_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	extract_bar.offset_left = -180
	extract_bar.offset_right = 180
	extract_bar.offset_top = -100
	extract_bar.offset_bottom = -70
	extract_bar.max_value = 5
	extract_bar.show_percentage = true
	extract_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(extract_bar)
	inventory_panel = PanelContainer.new()
	root.add_child(inventory_panel)
	inventory_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	inventory_panel.offset_left = -260
	inventory_panel.offset_right = 260
	inventory_panel.offset_top = -185
	inventory_panel.offset_bottom = 185
	inventory_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inv_margin := MarginContainer.new()
	for side in ["left","right","top","bottom"]:
		inv_margin.add_theme_constant_override("margin_"+side,18)
	inventory_panel.add_child(inv_margin)
	inventory_text = Label.new()
	inventory_text.add_theme_font_size_override("font_size",20)
	inv_margin.add_child(inventory_text)
	inventory_panel.hide()
	overlay = CenterContainer.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(overlay)
	var background := ColorRect.new()
	background.color = Color("18262d")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(background)
	root.move_child(background,0)
	overlay.visibility_changed.connect(func(): background.visible = overlay.visible)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1000,400)
	overlay.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side,32)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation",24)
	margin.add_child(columns)
	column.custom_minimum_size.x = 475
	columns.add_child(column)
	base_title = Label.new()
	base_title.text = "EXTRACTION ZONE"
	base_title.add_theme_font_size_override("font_size",38)
	base_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(base_title)
	var sub := Label.new()
	sub.text = "POSTO DE COMANDO  /  SINGLE PLAYER"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(sub)
	base_info = Label.new()
	base_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	base_info.add_theme_font_size_override("font_size",18)
	base_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(base_info)
	start_button = Button.new()
	start_button.text = "INICIAR EXPEDICAO"
	start_button.custom_minimum_size.y = 48
	column.add_child(start_button)
	start_button.pressed.connect(start_raid)
	buy_button = Button.new()
	buy_button.custom_minimum_size.y = 40
	column.add_child(buy_button)
	buy_button.pressed.connect(buy_upgrade)
	weapon_choice = OptionButton.new()
	for data in WEAPONS:
		weapon_choice.add_item(str(data.name))
	column.add_child(weapon_choice)
	weapon_choice.item_selected.connect(choose_weapon)
	weapon_button = Button.new()
	column.add_child(weapon_button)
	weapon_button.pressed.connect(buy_weapon)
	armor_button = Button.new()
	column.add_child(armor_button)
	armor_button.pressed.connect(toggle_armor)
	repair_button = Button.new()
	column.add_child(repair_button)
	repair_button.pressed.connect(repair_armor)
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 405
	right.add_theme_constant_override("separation",10)
	columns.add_child(right)
	var depot_title := Label.new()
	depot_title.text = "DEPOSITO / COMERCIANTE"
	depot_title.add_theme_font_size_override("font_size",24)
	right.add_child(depot_title)
	depot_info = Label.new()
	right.add_child(depot_info)
	depot_list = ItemList.new()
	depot_list.custom_minimum_size = Vector2(405,260)
	depot_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(depot_list)
	depot_list.item_selected.connect(func(_idx): refresh_depot_actions())
	sell_button = Button.new()
	sell_button.text = "Vender selecionado"
	right.add_child(sell_button)
	sell_button.pressed.connect(func(): sell_depot(false))
	recover_button = Button.new()
	recover_button.text = "Incorporar arma ao estoque"
	right.add_child(recover_button)
	recover_button.pressed.connect(recover_weapon)
	sell_all_button = Button.new()
	sell_all_button.text = "Vender tudo"
	right.add_child(sell_all_button)
	sell_all_button.pressed.connect(func(): sell_depot(true))
	var note := Label.new()
	note.text = "Excedente do deposito e vendido na extracao."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(note)
	var exit := Button.new()
	exit.text = "Sair"
	column.add_child(exit)
	exit.pressed.connect(func(): get_tree().quit())
