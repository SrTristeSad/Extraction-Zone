extends Node3D

const Actor = preload("res://scripts/actor.gd")
const RaidMap = preload("res://scripts/raid_map.gd")
const RaidLayout = preload("res://scripts/raid_layout.gd")
const EnemyAI = preload("res://scripts/enemy_ai.gd")
const RaidNavigation = preload("res://scripts/raid_navigation.gd")
const Medical = preload("res://scripts/medical.gd")
const Workshop = preload("res://scripts/workshop.gd")
const AssetCheck = preload("res://scripts/asset_check.gd")
const RaidDirector = preload("res://scripts/raid_director.gd")
const CombatFeedback = preload("res://scripts/combat_feedback.gd")
const RaidAudio = preload("res://scripts/raid_audio.gd")
const ShotFX = preload("res://scripts/shot_fx.gd")
const SHOT_HEIGHT := 1.15
const SAVE = "user://extraction_zone.json"
var save_path := SAVE
const LIMIT = 44.0
var rng := RandomNumberGenerator.new()
var world: Node3D
var raid_layout: Dictionary = {}
var region_choice: OptionButton
var region_info: Label
var sound_choice: CheckButton
var raid_audio: RaidAudio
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
var workshop := Workshop.new()
var raid_weapon: Dictionary = {}
var module_choice: OptionButton
var module_info: Label
var module_buy: Button
var module_equip: Button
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
var bandages := 1
var splints := 0
var medical := Medical.new()
var medical_label: Label
const SUPPLY_LIMIT := 3
const CRATE_CONTENTS := ["Alimentos","Pecas eletronicas","Ferramentas","Suprimentos militares"]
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
var director := RaidDirector.new()
var event_label: Label
var event_status := ""
var cache_marker: Node3D
var exit_active := Vector3.ZERO
var contract_crates := 0
var kills := 0
var faction_kills := 0
var enemy_ai := EnemyAI.new()
var navigation := RaidNavigation.new()
var contract_label: Label
var map_display: RaidMap
var zoom_target := 18.0
const CAMERA_OFFSET := Vector3(0,23,19)
var camera_center := Vector3.ZERO
var combat_feedback: CombatFeedback
var player_shot_time := 0.0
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
	if asset.begins_with("res://"):
		return expanded_prop(asset,pos,angle,size)
	var node: Node3D = load(RaidLayout.asset_path(asset)).instantiate()
	world.add_child(node)
	node.position = pos
	node.rotation.y = angle
	if size != Vector3.ZERO:
		var body := StaticBody3D.new()
		if asset.begins_with("Container") or asset in ["Tank","GasTank","WaterTank_Floor","Debris_BrokenCar"]:
			body.set_meta("impact_sound","impactMetal_light")
		elif asset.begins_with("Tree"):
			body.set_meta("impact_sound","impactWood_light")
		node.add_child(body)
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = size
		cs.shape = b
		body.add_child(cs)
		cs.position.y = size.y * 0.5
	return node

# Fit imported scenery to its reserved footprint without stretching geometry.
func expanded_prop(asset: String, pos: Vector3, angle: float, footprint: Vector3) -> Node3D:
	var root := Node3D.new()
	world.add_child(root)
	var model: Node3D = (load(asset) as PackedScene).instantiate()
	root.add_child(model)
	var bounds := AABB()
	var found := false
	for child in model.find_children("*","MeshInstance3D",true,false):
		var mesh := child as MeshInstance3D
		if mesh.mesh == null:
			continue
		var local := root.global_transform.affine_inverse()*mesh.global_transform
		var box: AABB = local * mesh.get_aabb()
		bounds = bounds.merge(box) if found else box
		found = true
	if model is MeshInstance3D:
		var mesh := model as MeshInstance3D
		if mesh.mesh != null:
			var box: AABB = (root.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
			bounds = bounds.merge(box) if found else box
			found = true
	if found and footprint != Vector3.ZERO:
		var is_tree := asset.contains("/nature/")
		var factor := footprint.y/maxf(bounds.size.y,0.01)
		if not is_tree:
			factor = minf(factor,minf(footprint.x/maxf(bounds.size.x,0.01),footprint.z/maxf(bounds.size.z,0.01)))
		var center := bounds.get_center()
		model.scale *= factor
		model.position = (model.position-Vector3(center.x,bounds.position.y,center.z))*factor
		var collider_size := footprint if is_tree else bounds.size*factor
		var body := StaticBody3D.new()
		if is_tree:
			body.set_meta("impact_sound","impactWood_light")
		root.add_child(body)
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(maxf(collider_size.x,0.05),maxf(collider_size.y,0.05),maxf(collider_size.z,0.05))
		cs.shape = shape
		cs.position.y = shape.size.y*0.5
		body.add_child(cs)
	root.position = pos
	root.rotation.y = angle
	return root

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
	solid_box(Vector3(0,-0.2,0), Vector3(94,0.4,94), Color(str(raid_layout.ground)))
	var road_x := float(raid_layout.road_x)
	var road_z := float(raid_layout.road_z)
	var widths: Array = raid_layout.road_widths
	var road_color := Color(str(raid_layout.road))
	box_mesh(world, Vector3(road_x,0.015,0), Vector3(float(widths[0]),0.025,88), road_color)
	box_mesh(world, Vector3(0,0.02,road_z), Vector3(88,0.025,float(widths[1])), road_color)
	for i in range(-8,9):
		if road_color != Color("555c60"):
			break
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
	if mode == "raid" and not raid_weapon.is_empty():
		return raid_weapon
	return workshop.configure(WEAPONS[weapon_index],workshop.selected)

func show_asset_errors(errors: PackedStringArray) -> void:
	for message in errors:
		push_warning(message)
	var lines := PackedStringArray()
	for i in range(mini(errors.size(),5)):
		lines.append(errors[i].replace("res://",""))
	if errors.size() > 5:
		lines.append("... e mais %d arquivos (consulte a saida do Godot)." % (errors.size()-5))
	var dialog := AcceptDialog.new()
	dialog.title = "Modelos 3D ausentes ou nao importados"
	dialog.dialog_text = "A expedicao nao foi iniciada. Nenhum equipamento foi consumido.\nExtraia a pasta assets ao lado de project.godot e aguarde a importacao no editor.\n\n" + "\n".join(lines)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered(Vector2i(720,320))

func start_raid() -> void:
	if mode != "base":
		return
	var errors := AssetCheck.problems()
	if not errors.is_empty():
		show_asset_errors(errors)
		return
	var available := RaidLayout.available_profiles()
	var chosen := region_choice.get_selected_id()-1
	var candidate: Dictionary = {}
	var nature := RaidLayout.nature_ready()
	for attempt in range(6):
		var plan := RaidLayout.build_for(rng.randi(),available,chosen,nature)
		navigation.build(plan)
		if navigation.connected(plan):
			candidate = plan
			break
	if candidate.is_empty():
		result = "Nao foi possivel gerar uma zona conectada. Tente novamente. Nenhum equipamento consumido."
		show_base()
		return
	var scenery_paths := PackedStringArray()
	for entry in candidate.props + candidate.trees:
		var path := RaidLayout.asset_path(str(entry.asset))
		if not scenery_paths.has(path):
			scenery_paths.append(path)
	for path in scenery_paths:
		if not ResourceLoader.exists(path,"PackedScene"):
			errors.append("Cenario nao importado: "+path)
		else:
			var scene := ResourceLoader.load(path,"PackedScene") as PackedScene
			if scene == null or not scene.can_instantiate():
				errors.append("Cenario invalido: "+path)
	if not errors.is_empty():
		show_asset_errors(errors)
		return
	if weapon_index != 0 and weapon_stock[weapon_index] <= 0:
		weapon_index = 0
	if weapon_index != 0:
		weapon_stock[weapon_index] -= 1
	armor = armor_condition if armor_enabled else 0
	if armor_enabled:
		armor_condition = 0
	workshop.deploy()
	raid_weapon = workshop.configure(WEAPONS[weapon_index],workshop.deployed)
	# Debit equipment before entry so closing the game cannot undo a loss.
	save_game()
	mode = "raid"
	overlay.hide()
	raid_layout = candidate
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
	bandages = 1
	splints = 0
	medical.reset()
	reload_time = 0
	fire_time = 0.3
	extraction = 0
	raid_time = 0
	contract_crates = 0
	director.reset(rng)
	event_status = "Nenhum evento registrado."
	cache_marker = null
	kills = 0
	faction_kills = 0
	stamina = 100.0
	exhausted = false
	exit_active = Vector3.ZERO
	previous.clear()
	player = spawn_actor(raid_layout.spawn, false)
	player.set_weapon(str(weapon().model))
	raid_audio = RaidAudio.new()
	raid_audio.enabled = sound_choice.button_pressed
	world.add_child(raid_audio)
	camera_center = player.position
	camera.position = camera_center+CAMERA_OFFSET
	player_shot_time = 0.0
	combat_feedback.reset()
	combat_feedback.show()
	for pos in raid_layout.enemies:
		var sector_index := 0
		var best_distance := INF
		for i in range(raid_layout.sectors.size()):
			var distance: float = pos.distance_squared_to(raid_layout.sectors[i].center)
			if distance < best_distance:
				best_distance = distance
				sector_index = i
		add_hostile(pos,1+sector_index%2)
	for crate in raid_layout.crates:
		var crate_value := int(crate.value)
		var contents := str(CRATE_CONTENTS[rng.randi_range(0,CRATE_CONTENTS.size()-1)])
		spawn_loot(crate.position,crate_value,"Crate",{"kind":"Crate","value":crate_value,"name":contents,"model":"Crate"})
	# One additional workshop item per expedition, offset from a supply crate.
	if not raid_layout.crates.is_empty():
		var source: Dictionary = raid_layout.crates[rng.randi_range(0,raid_layout.crates.size()-1)]
		var module_data := workshop.module_loot(rng.randi_range(1,Workshop.MODULES.size()-1))
		spawn_loot(source.position+Vector3(0.9,0,0.7),int(module_data.value),"Module",module_data)
	var medical_kinds := ["Health","Bandage","Splint"]
	for i in range(raid_layout.health.size()):
		spawn_loot(raid_layout.health[i],0,medical_kinds[i % medical_kinds.size()])
	update_camera(1.0)
	announce(str(raid_layout.name)+" | Contrato: "+str(director.goal().name))

func add_hostile(pos: Vector3, faction: int) -> void:
	var hostile := spawn_actor(pos,true)
	var idx := rng.randi_range(0,WEAPONS.size()-1)
	hostile.set_meta("weapon_index",idx)
	hostile.set_weapon(str(WEAPONS[idx].model))
	hostile.faction = faction
	hostile.ai_scan = rng.randf_range(0.0,0.25)
	hostile.set_faction_marker()
	hostile.health = 70
	hostile.cooldown = rng.randf_range(0.3,1.2)
	enemies.append(hostile)

func event_position_clear(point: Vector3) -> bool:
	if point.distance_to(player.position) < 14.0:
		return false
	if point.distance_to(extraction_point) < 9.0 or point.distance_to(WEST_EXIT) < 9.0:
		return false
	for hostile in enemies:
		if is_instance_valid(hostile) and not hostile.dead and point.distance_to(hostile.position) < 3.0:
			return false
	for entry in loot:
		if is_instance_valid(entry.node) and point.distance_to(entry.node.position) < 2.0:
			return false
	# Ensure a small clear area against actual scenery collisions.
	var space := world.get_world_3d().direct_space_state
	var shape := SphereShape3D.new()
	shape.radius = 0.8
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY,point+Vector3.UP*1.0)
	query.collision_mask = 3
	return space.intersect_shape(query,1).is_empty()

func update_raid_events() -> void:
	var kind := director.due(raid_time)
	if kind.is_empty() or raid_time > RAID_LIMIT-60.0:
		return
	var road_x := float(raid_layout.road_x)
	var road_z := float(raid_layout.road_z)
	var points: Array[Vector3] = []
	for offset in [-30.0,-20.0,20.0,30.0]:
		points.append(Vector3(road_x,0,float(offset)))
		points.append(Vector3(float(offset),0,road_z))
	# Rotate candidate order using the raid RNG, without mutating the layout.
	var start := rng.randi_range(0,points.size()-1)
	for i in range(points.size()):
		var point := points[(start+i)%points.size()]
		if not event_position_clear(point):
			continue
		if kind == "cache":
			var data := {"kind":"Rare","value":125,"name":"Carga rara","model":"CardboardBoxes_1"}
			spawn_loot(point,125,"Rare",data)
			cache_marker = loot.back().node
			event_status = "Carga rara localizada (125 cr). Veja o minimapa."
			announce(event_status)
		else:
			var offset := Vector3(0,0,2.8) if absf(point.x-road_x)<0.1 else Vector3(2.8,0,0)
			var second := point+offset
			if not event_position_clear(second):
				continue
			var faction := rng.randi_range(1,2)
			add_hostile(point,faction)
			add_hostile(second,faction)
			event_status = "Reforcos: "+("guardas" if faction == 1 else "saqueadores")+" (+2)."
			announce(event_status)
		director.resolve(raid_time,true)
		return
	director.resolve(raid_time,false)

func spawn_loot(pos: Vector3, value: int, kind: String, saved: Dictionary = {}) -> void:
	var data := saved.duplicate()
	if data.is_empty():
		data = {"kind":kind, "value":value, "name":"Suprimentos", "model":"Crate"}
		match kind:
			"Health":
				data.name = "Kit medico"
				data.model = "Health"
			"Bandage":
				data.name = "Bandagem"
				data.model = "Health"
			"Splint":
				data.name = "Tala"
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
	label.modulate = Color("8ee6bd") if data.kind in ["Health","Bandage","Splint"] else Color("ffe3a0")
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
	player.health = maxi(0,player.health-medical.tick_bleeding(delta))
	if player.health <= 0:
		finish(false,"Voce morreu por ferimentos na zona hostil.")
		return
	if raid_time >= RAID_LIMIT:
		finish(false,"Tempo esgotado. Evacuacao encerrada.")
		return
	fire_time = maxf(0,fire_time-delta)
	player_shot_time = maxf(0.0,player_shot_time-delta)
	notice_time = maxf(0,notice_time-delta)
	if pressed_once(KEY_ESCAPE):
		finish(false,"Expedicao abandonada.")
		return
	action_lock = maxf(0.0,action_lock-delta)
	if pressed_once(KEY_TAB):
		if medical.cancel():
			announce("Tratamento cancelado.")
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
	var heal_pressed := pressed_once(KEY_H)
	var bandage_pressed := pressed_once(KEY_B)
	var splint_pressed := pressed_once(KEY_J)
	if movement.length_squared() > 0.01 or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if medical.cancel():
			announce("Tratamento interrompido.")
	elif not inventory_open and reload_time <= 0.0:
		if heal_pressed:
			begin_treatment("medkit",medkits)
		elif bandage_pressed:
			begin_treatment("bandage",bandages)
		elif splint_pressed:
			begin_treatment("splint",splints)
	var treating := not medical.pending.is_empty()
	var completed := medical.advance(delta)
	if not completed.is_empty():
		complete_treatment(completed)
	if exhausted and stamina >= 25.0:
		exhausted = false
	sprint = Input.is_physical_key_pressed(KEY_SHIFT) and movement.length_squared() > 0.01 and not exhausted and not medical.injury
	if sprint:
		stamina = maxf(0.0, stamina - delta * 19.0)
		if stamina <= 0.0:
			exhausted = true
			sprint = false
	else:
		stamina = minf(100.0, stamina + delta * 13.0)
	var firing := not treating and not inventory_open and action_lock <= 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not sprint and reload_time <= 0 and ammo > 0
	if sprint:
		player.face(player.position+movement)
	var show_shoot := firing and (fire_time <= 0.0 or player_shot_time > 0.0)
	var show_reload := reload_time > 0.0 and not treating and not inventory_open
	var previous_position := player.position
	player.move_actor(movement,(7.0 if sprint else 4.7)*medical.speed_factor(),show_shoot,sprint,inventory_open or treating,show_reload)
	raid_audio.footstep(previous_position,player.position,sprint,RaidLayout.surface_at(raid_layout,player.position))
	if reload_time > 0:
		reload_time -= delta
		if reload_time <= 0:
			var count := mini(int(weapon().mag)-ammo,reserve)
			ammo += count
			reserve -= count
	if pressed_once(KEY_R) and not inventory_open and not treating:
		begin_reload()
	if not treating and not inventory_open and action_lock <= 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and ammo <= 0 and not sprint:
		begin_reload()
	if firing and fire_time <= 0 and reload_time <= 0:
		if ammo > 0:
			ammo -= 1
			fire_time = float(weapon().delay)
			player_shot_time = 0.12
			combat_feedback.shot(1.6 if weapon_index == 2 else (0.65 if weapon_index == 1 else 1.0))
			shoot(player,aim,int(weapon().damage)+upgrade*5,float(weapon().range))
		else:
			begin_reload()
	if pressed_once(KEY_E) and not inventory_open and not treating:
		collect_nearby()
	for hostile in enemies:
		if is_instance_valid(hostile) and not hostile.dead:
			enemy_ai.tick(self,hostile,delta)
			if player.health <= 0:
				finish(false,"Voce morreu na zona hostil.")
				return
	update_raid_events()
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
	combat_feedback.usable = not inventory_open
	combat_feedback.reload_progress = clampf(1.0-reload_time/float(weapon().reload),0.0,1.0) if reload_time > 0.0 else -1.0
	var desired_mouse_mode := Input.MOUSE_MODE_VISIBLE if inventory_open else Input.MOUSE_MODE_HIDDEN
	if Input.mouse_mode != desired_mouse_mode:
		Input.mouse_mode = desired_mouse_mode
	# Orange reticle when the aimed ray ends on scenery before an opponent.
	if not inventory_open:
		var start := player.position+Vector3.UP*SHOT_HEIGHT
		var direction := Vector3(aim.x-start.x,0,aim.z-start.z).normalized()
		if direction.length_squared() > 0.001:
			var aim_hit := ray(start,start+direction*float(weapon().range),player)
			combat_feedback.blocked = not aim_hit.is_empty() and aim_hit.collider is StaticBody3D
	update_hud()

func begin_treatment(kind: String, count: int) -> void:
	if count <= 0:
		announce("Suprimento medico indisponivel.")
		return
	if medical.begin(kind,player.health):
		announce("Tratando... fique parado e nao dispare.")
	elif medical.pending.is_empty():
		announce("Este tratamento nao e necessario agora.")

func complete_treatment(kind: String) -> void:
	match kind:
		"medkit":
			medkits -= 1
		"bandage":
			bandages -= 1
		"splint":
			splints -= 1
	player.health = medical.apply(kind,player.health)
	announce("Tratamento concluido.")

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
	var hit: Variant = Plane(Vector3.UP,SHOT_HEIGHT).intersects_ray(origin,direction)
	return hit if hit != null else player.position + Vector3.FORWARD

func update_camera(delta: float) -> void:
	var follow := 1.0-exp(-10.0*delta)
	camera_center = camera_center.lerp(player.position,follow)
	camera.position = camera_center+CAMERA_OFFSET
	camera.size = lerpf(camera.size,zoom_target,follow)
	camera.look_at(camera_center,Vector3.UP)

func begin_reload() -> void:
	if ammo < int(weapon().mag) and reserve > 0 and reload_time <= 0:
		reload_time = float(weapon().reload)
		player.begin_reload_anim(reload_time)

func ray(from: Vector3, to: Vector3, shooter: Actor) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from,to,3,[shooter.get_rid()])
	return world.get_world_3d().direct_space_state.intersect_ray(query)

func shoot(shooter: Actor, target: Vector3, damage: int, distance: float) -> void:
	var start := shooter.position + Vector3.UP*SHOT_HEIGHT
	var dir := Vector3(target.x-start.x,0,target.z-start.z).normalized()
	if dir.length_squared() < 0.001:
		return
	enemy_ai.on_shot(self,shooter)
	var end := start + dir * distance
	var hit := ray(start,end,shooter)
	if not hit.is_empty():
		end = hit.position
		var victim = hit.collider
		if victim is StaticBody3D:
			raid_audio.effect(str(victim.get_meta("impact_sound","impactGeneric_light")),end,player.position,-12.0)
		if victim is Actor and victim != shooter and not victim.dead:
			if victim == player and armor > 0:
				var absorbed := mini(armor,ceili(damage * 0.5))
				armor -= absorbed
				damage -= absorbed
			if victim == player and damage > 0:
				var interrupted := not medical.pending.is_empty()
				medical.hit(damage,rng.randf(),rng.randf())
				if interrupted:
					announce("Tratamento interrompido por dano.")
			raid_audio.effect("impactSoft_medium",end,player.position,-9.0)
			victim.health -= damage
			if damage > 0:
				victim.react_hit()
				if shooter == player:
					combat_feedback.hit(victim.health <= 0)
				if victim == player:
					combat_feedback.hurt()
			if victim.enemy and victim.health > 0 and enemy_ai.is_opponent(victim,shooter):
				enemy_ai.remember(victim,shooter.position,5.0)
			if victim == player and victim.health <= 0:
				victim.health = 0
				victim.play_anim("Death")
			if victim.health <= 0 and victim.enemy:
				victim.dead = true
				if shooter == player:
					kills += 1
				elif shooter.faction != victim.faction:
					faction_kills += 1
				victim.hide_faction_marker()
				victim.collision_layer = 0
				victim.collision_mask = 0
				victim.play_anim("Death")
				if rng.randf() < 0.35:
					var idx := int(victim.get_meta("weapon_index",0))
					var price := maxi(45,int(WEAPONS[idx].price * 0.4))
					spawn_loot(victim.position,price,"Weapon",{"kind":"Weapon","value":price,"name":str(WEAPONS[idx].name)+" recuperada","model":"CardboardBoxes_1","weapon_index":idx})
				else:
					spawn_loot(victim.position,rng.randi_range(35,60),"Salvage")
				if rng.randf() < 0.25:
					spawn_loot(victim.position+Vector3(0.9,0,0.5),0,["Health","Bandage","Splint"][rng.randi_range(0,2)])
	if shooter == player and not hit.is_empty() and hit.collider is StaticBody3D:
		combat_feedback.blocked = true
	var fx := ShotFX.new()
	world.add_child(fx)
	var actor_hit := not hit.is_empty() and hit.collider is Actor
	var heavy := weapon_index == 2 if shooter == player else int(shooter.get_meta("weapon_index",0)) == 2
	fx.configure(start,end,not hit.is_empty(),actor_hit,heavy)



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
	elif item.kind == "Bandage":
		if bandages >= SUPPLY_LIMIT:
			announce("Limite de bandagens atingido.")
			return
		bandages += 1
		announce("Bandagem coletada.")
	elif item.kind == "Splint":
		if splints >= SUPPLY_LIMIT:
			announce("Limite de talas atingido.")
			return
		splints += 1
		announce("Tala coletada.")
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
	if entry.node == cache_marker:
		cache_marker = null
		event_status = "Carga rara recolhida."
	raid_audio.effect("impactWood_light",player.position,player.position,-17.0)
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
		var bonus := director.reward(contract_crates,bag,kills,true)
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
	var module_name := str(Workshop.MODULES[workshop.deployed].name)
	var used_module := workshop.deployed > 0
	workshop.settle(success)
	raid_weapon.clear()
	if used_module:
		result += "\nModulo %s: %s" % [module_name,"recuperado" if success else "perdido"]
	if armor_condition <= 0:
		armor_enabled = false
	if weapon_index != 0 and weapon_stock[weapon_index] <= 0:
		weapon_index = 0
	result += "\nContrato: %s | %d/%d %s" % [director.goal().name,director.progress(contract_crates,bag,kills),director.goal().target,director.goal().unit]
	result = "%s | Zona %s\n%s\nBaixas entre faccoes: %d | Vida final: %d" % [str(raid_layout.name),str(raid_layout.seed),result,faction_kills,maxi(0,player.health)]
	inventory.clear()
	bag = 0
	save_game()
	show_base()

func load_save() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not data is Dictionary:
		return
	workshop.load_data(data)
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
	var file := FileAccess.open(save_path,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"version":5,"module_stock":workshop.stock,"module_selected":workshop.selected,"bank":bank,"stash":stash,"raids":raids,"wins":wins,"upgrade":upgrade,"weapon_stock":weapon_stock,"weapon_index":weapon_index,"armor_condition":armor_condition,"armor_enabled":armor_enabled,"depot":depot}))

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
	refresh_workshop()

func refresh_workshop() -> void:
	for i in range(Workshop.MODULES.size()):
		module_choice.set_item_text(i,"%s | %s" % [Workshop.MODULES[i].name,"gratuito" if i == 0 else str(workshop.stock[i])+" em estoque"])
	var idx := maxi(0,module_choice.selected)
	var data: Dictionary = Workshop.MODULES[idx]
	var preview := workshop.configure(WEAPONS[weapon_index],idx)
	module_info.text = "%s\n\nEquipado: %s\nArma: %s\nCapacidade: %d | Recarga: %.2fs\nDano de jogo: %d" % [data.description,Workshop.MODULES[workshop.selected].name,preview.name,preview.mag,preview.reload,int(preview.damage)+upgrade*5]
	module_buy.text = "Comprar (%d cr)" % int(data.price)
	module_buy.disabled = idx == 0 or bank < int(data.price)
	module_equip.text = "Equipado" if idx == workshop.selected else "Equipar modulo"
	module_equip.disabled = idx == workshop.selected or not workshop.available(idx)

func purchase_module() -> void:
	if mode != "base":
		return
	var cost := workshop.buy(module_choice.selected,bank)
	if cost > 0:
		bank -= cost
		save_game()
		show_base()

func equip_module() -> void:
	if mode != "base" or not workshop.available(module_choice.selected):
		return
	workshop.selected = module_choice.selected
	save_game()
	refresh_workshop()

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
	recover_button.text = "Incorporar arma ao estoque"
	if valid and depot[idx].kind == "Module":
		var recovered_module := int(depot[idx].get("module_index",0))
		recover_button.text = "Incorporar modulo a oficina"
		recover_button.disabled = recovered_module <= 0 or recovered_module >= Workshop.MODULES.size()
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
	if idx < 0 or idx >= depot.size():
		return
	if depot[idx].kind == "Module":
		if workshop.recover(int(depot[idx].get("module_index",0))):
			depot.remove_at(idx)
			save_game()
			show_base()
		return
	if depot[idx].kind != "Weapon":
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
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	combat_feedback.hide()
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
	medical_label.hide()
	event_label.hide()
	map_display.hide()
	stamina_bar.hide()
	base_info.text = "%s\n\nCreditos: %d   |   Valor extraido historico: %d\nExpedicoes: %d   |   Extracoes: %d\nArma: nivel %d" % [result,bank,stash,raids,wins,upgrade+1]
	refresh_regions()
	base_info.text += "\nMapas disponiveis: %d/%d" % [RaidLayout.available_profiles().size(),RaidLayout.PROFILES.size()]
	buy_button.text = "Melhorar arma — %d creditos" % (100+upgrade*80) if upgrade < 4 else "Arma no nivel maximo"
	buy_button.disabled = bank < 100+upgrade*80 or upgrade >= 4
	for idx in range(WEAPONS.size()):
		weapon_choice.set_item_text(idx,"%s | %s" % [WEAPONS[idx].name,"gratuita" if idx == 0 else str(weapon_stock[idx])+" em estoque"])
	weapon_choice.select(weapon_index)
	module_choice.select(workshop.selected)
	refresh_loadout()
	refresh_depot()

func refresh_regions() -> void:
	var previous_id := region_choice.get_selected_id()
	region_choice.clear()
	region_choice.add_item("Regiao aleatoria",0)
	# IDs are profile index + 1: OptionButton uses nonnegative IDs.
	var available := RaidLayout.available_profiles()
	var selected_index := 0
	for i in range(RaidLayout.PROFILES.size()):
		var ready := available.has(i)
		region_choice.add_item(str(RaidLayout.PROFILES[i].name) + ("" if ready else " (assets ausentes)"),i+1)
		var item_index := region_choice.item_count-1
		region_choice.set_item_disabled(item_index,not ready)
		if ready and previous_id == i+1:
			selected_index = item_index
	region_choice.select(selected_index)
	sound_choice.disabled = not RaidAudio.has_pack()
	sound_choice.text = "Efeitos sonoros" if not sound_choice.disabled else "Audio Kenney nao instalado"
	update_region_info()

func update_region_info() -> void:
	var index := region_choice.get_selected_id()-1
	if index < 0:
		region_info.text = "Sorteia uma das regioes disponiveis. Seed nova a cada raid."
	else:
		var profile: Dictionary = RaidLayout.PROFILES[index]
		region_info.text = "%d NPCs iniciais | 12 caixas | 2 extracoes | 10 minutos" % int(profile.enemies)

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
	var goal: Dictionary = director.goal()
	contract_label.text = "EVACUACAO %02d:%02d | %s %d/%d %s | ABATES %d" % [int(remaining/60.0),remaining%60,goal.name,mini(director.progress(contract_crates,bag,kills),int(goal.target)),goal.target,goal.unit,kills]
	contract_label.modulate = Color("ff8a75") if remaining < 60 else Color.WHITE
	stamina_bar.show()
	stamina_bar.value = stamina
	zone_label.show()
	zone_label.text = "%s | Zona %s | Modulo: %s" % [str(raid_layout.name),str(raid_layout.seed),str(Workshop.MODULES[workshop.deployed].name)]
	medical_label.show()
	var medical_status := "Sangramento: %d/3 | Lesao: %s | H kit %d / B bandagem %d / J tala %d" % [medical.bleeding,"SIM" if medical.injury else "nao",medkits,bandages,splints]
	if not medical.pending.is_empty():
		medical_status += " | Tratando %.1fs" % medical.remaining
	medical_label.text = medical_status
	medical_label.modulate = Color("ff9c85") if medical.bleeding > 0 or medical.injury else Color.WHITE
	map_display.show()
	event_label.show()
	event_label.text = event_status
	var cache: Array = []
	if is_instance_valid(cache_marker) and not cache_marker.is_queued_for_deletion():
		cache.append(cache_marker.position)
	map_display.refresh(player.position,[extraction_point,WEST_EXIT],cache)
	var nearby := nearest_loot()
	var idle_hint := "WASD | Mouse | R recarga | E coletar | H kit | B bandagem | J tala | TAB mochila"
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
	combat_feedback = CombatFeedback.new()
	root.add_child(combat_feedback)
	combat_feedback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	combat_feedback.hide()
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
	medical_label = Label.new()
	medical_label.position = Vector2(25,174)
	medical_label.add_theme_font_size_override("font_size",16)
	medical_label.add_theme_color_override("font_outline_color",Color.BLACK)
	medical_label.add_theme_constant_override("outline_size",5)
	medical_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(medical_label)
	event_label = Label.new()
	event_label.position = Vector2(25,200)
	event_label.add_theme_font_size_override("font_size",16)
	event_label.add_theme_color_override("font_outline_color",Color.BLACK)
	event_label.add_theme_constant_override("outline_size",5)
	event_label.modulate = Color("ffe0a0")
	event_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(event_label)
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
	base_title.text = "EXTRACTION ZONE 0.14.1"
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
	region_choice = OptionButton.new()
	column.add_child(region_choice)
	region_choice.item_selected.connect(func(_index): update_region_info())
	region_info = Label.new()
	region_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	region_info.add_theme_font_size_override("font_size",14)
	column.add_child(region_info)
	sound_choice = CheckButton.new()
	sound_choice.button_pressed = true
	column.add_child(sound_choice)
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
	var tabs := TabContainer.new()
	tabs.custom_minimum_size.x = 405
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(tabs)
	var right := VBoxContainer.new()
	right.name = "Deposito"
	right.custom_minimum_size.x = 405
	right.add_theme_constant_override("separation",10)
	tabs.add_child(right)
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
	var bench := VBoxContainer.new()
	bench.name = "Oficina"
	bench.add_theme_constant_override("separation",12)
	tabs.add_child(bench)
	var bench_title := Label.new()
	bench_title.text = "OFICINA DE EQUIPAMENTOS"
	bench_title.add_theme_font_size_override("font_size",22)
	bench.add_child(bench_title)
	module_choice = OptionButton.new()
	for entry in Workshop.MODULES:
		module_choice.add_item(str(entry.name))
	bench.add_child(module_choice)
	module_choice.item_selected.connect(func(_idx): refresh_workshop())
	module_info = Label.new()
	module_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bench.add_child(module_info)
	module_buy = Button.new()
	bench.add_child(module_buy)
	module_buy.pressed.connect(purchase_module)
	module_equip = Button.new()
	bench.add_child(module_equip)
	module_equip.pressed.connect(equip_module)
	var bench_note := Label.new()
	bench_note.text = "Um modulo por expedicao. O modulo equipado e perdido na derrota, mesmo com a AK gratuita. Recupere modulos no deposito ou compre aqui."
	bench_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bench.add_child(bench_note)
	var exit := Button.new()
	exit.text = "Sair"
	column.add_child(exit)
	exit.pressed.connect(func(): get_tree().quit())
