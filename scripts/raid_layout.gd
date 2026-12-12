extends RefCounted
## All positions are local to an untransformed raid world. Seed controls the whole layout.
const SPAWN := Vector3(-34, 0, 34)
const EAST_EXIT := Vector3(34, 0, -34)
const WEST_EXIT := Vector3(-34, 0, -34)
const TEMPLATES := [
  {
    "title": "DEPOSITO",
    "color": "a29b84",
    "reward": [
      25,
      48
    ],
    "props": [
      [
        "Structure_1",
        -7,
        -6,
        0,
        8,
        4.6,
        4.6
      ],
      [
        "Container_Long",
        7,
        -6,
        1,
        4.4,
        2.2,
        2.1
      ],
      [
        "Container_Long",
        -7,
        4,
        1,
        4.4,
        2.2,
        2.1
      ],
      [
        "Container_Small",
        7,
        4,
        0,
        2.2,
        2.2,
        2.1
      ],
      [
        "Pallet",
        7,
        8,
        0,
        0,
        0,
        0
      ],
      [
        "ExplodingBarrel",
        -7,
        8,
        0,
        0,
        0,
        0
      ]
    ]
  },
  {
    "title": "POSTO MILITAR",
    "color": "92967a",
    "reward": [
      30,
      55
    ],
    "props": [
      [
        "Structure_3",
        -7,
        -6,
        0,
        8,
        8.8,
        4.6
      ],
      [
        "SackTrench",
        7,
        -7,
        0,
        3.4,
        1.3,
        1
      ],
      [
        "SackTrench",
        -7,
        4,
        0,
        3.4,
        1.3,
        1
      ],
      [
        "Container_Small",
        7,
        3,
        1,
        2.2,
        2.2,
        2.1
      ],
      [
        "SackTrench",
        7,
        8,
        0,
        3.4,
        1.3,
        1
      ],
      [
        "Tank",
        -7,
        8,
        0,
        2.5,
        2.2,
        2.5
      ]
    ]
  },
  {
    "title": "SUCATA",
    "color": "8c8276",
    "reward": [
      16,
      40
    ],
    "props": [
      [
        "Debris_BrokenCar",
        -7,
        -6,
        1,
        2.7,
        1.8,
        5.5
      ],
      [
        "Debris_BrokenCar",
        7,
        -6,
        0,
        2.7,
        1.8,
        5.5
      ],
      [
        "Container_Small",
        -7,
        4,
        0,
        2.2,
        2.2,
        2.1
      ],
      [
        "Debris_BrokenCar",
        7,
        4,
        1,
        2.7,
        1.8,
        5.5
      ],
      [
        "Pallet",
        -7,
        8,
        0,
        0,
        0,
        0
      ],
      [
        "ExplodingBarrel",
        7,
        8,
        0,
        0,
        0,
        0
      ]
    ]
  },
  {
    "title": "INDUSTRIA",
    "color": "8e9696",
    "reward": [
      24,
      50
    ],
    "props": [
      [
        "Structure_1",
        7,
        -6,
        0,
        8,
        4.6,
        4.6
      ],
      [
        "Container_Long",
        -7,
        -6,
        0,
        4.4,
        2.2,
        2.1
      ],
      [
        "WaterTank_Floor",
        -7,
        3,
        0,
        2,
        4.6,
        1.9
      ],
      [
        "Container_Long",
        7,
        4,
        1,
        4.4,
        2.2,
        2.1
      ],
      [
        "GasTank",
        -7,
        8,
        0,
        0,
        0,
        0
      ],
      [
        "Pallet",
        7,
        8,
        0,
        0,
        0,
        0
      ]
    ]
  },
  {"title":"BOSQUE","color":"65794f","reward":[18,40],"props":[["Tree_1",-7,-7,0,0.8,3,0.8],["Tree_2",7,-6,0,0.8,3,0.8],["Tree_3",-8,0,0,0.8,3,0.8],["Tree_4",8,1,0,0.8,3,0.8],["Tree_2",-7,7,0,0.8,3,0.8],["Tree_1",7,8,0,0.8,3,0.8],["SackTrench",5,5,1,3.4,1.3,1],["Pallet",-5,-3,0,0,0,0]]},
  {"title":"BAIRRO ABANDONADO","color":"96918a","reward":[28,60],"props":[["res://assets/complementary/buildings/Models with Materials/FBX/1Story_GableRoof_Mat.fbx",-7,-6,0,8,5,7],["res://assets/complementary/buildings/Models with Materials/FBX/2Story_Mat.fbx",7,-6,2,8,8,7],["res://assets/complementary/buildings/Models with Materials/FBX/1Story_Mat.fbx",-7,5,0,8,5,6],["Debris_BrokenCar",7,5,1,2.7,1.8,5.5],["TrashContainer",7,9,0,0,0,0]]},
  {"title":"RUINAS","color":"8b8068","reward":[25,52],"props":[["res://assets/complementary/ruins/FBX/Wall_Broken.fbx",-7,-6,0,7,3.5,1.5],["res://assets/complementary/ruins/FBX/Wall_Overgrown.fbx",7,-6,1,7,3.5,1.5],["res://assets/complementary/ruins/FBX/Wall_Half.fbx",-7,4,1,5,2.5,1.5],["res://assets/complementary/ruins/FBX/Wall_Double_Broken.fbx",7,4,0,7,3.5,1.5],["Debris_Pile",-7,8,0,0,0,0],["Pallet",7,8,0,0,0,0]]}
]
const PROFILES := [
  {
    "name": "Terminal de carga",
    "mix": [
      0,
      0,
      2,
      3
    ],
    "enemies": 6,
    "trees": 12
  },
  {
    "name": "Perimetro militar",
    "mix": [
      1,
      1,
      0,
      2
    ],
    "enemies": 10,
    "trees": 8
  },
  {
    "name": "Distrito industrial",
    "mix": [
      3,
      3,
      2,
      1
    ],
    "enemies": 8,
    "trees": 18
  },
  {"name":"Bosque de fronteira","mix":[4,4,4,1],"enemies":6,"trees":26,"ground":"62754d","road":"847960","road_widths":[7,6]},
  {"name":"Bairro abandonado","mix":[5,5,5,2],"enemies":8,"trees":8,"ground":"898b78","road":"555c60","road_widths":[11,9]},
  {"name":"Ruinas esquecidas","mix":[6,6,4,6],"enemies":8,"trees":20,"ground":"81745d","road":"82745f","road_widths":[7,6]}
]
const EXPANSION_ASSETS := ["res://assets/complementary/buildings/Models with Materials/FBX/1Story_GableRoof_Mat.fbx","res://assets/complementary/buildings/Models with Materials/FBX/2Story_Mat.fbx","res://assets/complementary/buildings/Models with Materials/FBX/1Story_Mat.fbx","res://assets/complementary/ruins/FBX/Wall_Broken.fbx","res://assets/complementary/ruins/FBX/Wall_Overgrown.fbx","res://assets/complementary/ruins/FBX/Wall_Half.fbx","res://assets/complementary/ruins/FBX/Wall_Double_Broken.fbx","res://assets/complementary/nature/glTF/BirchTree_1.gltf","res://assets/complementary/nature/glTF/MapleTree_1.gltf"]

static func asset_path(asset: String) -> String:
	return asset if asset.begins_with("res://") else "res://assets/Environment/glTF/"+asset+".gltf"

static func available_profiles() -> Array:
	var available := [0,1,2,3]
	for index in range(4,PROFILES.size()):
		var ready := true
		for kind in PROFILES[index].mix:
			for entry in TEMPLATES[int(kind)].props:
				var path := str(entry[0])
				if path.begins_with("res://") and not ResourceLoader.exists(path,"PackedScene"):
					ready = false
		if ready:
			available.append(index)
	return available

static func nature_ready() -> bool:
	for index in range(EXPANSION_ASSETS.size()-2,EXPANSION_ASSETS.size()):
		if not ResourceLoader.exists(EXPANSION_ASSETS[index],"PackedScene"):
			return false
	return true

static func expansion_ready() -> bool:
	return available_profiles().size() == PROFILES.size() and nature_ready()

static func surface_at(plan: Dictionary, point: Vector3) -> String:
	var widths: Array = plan.road_widths
	if absf(point.x-float(plan.road_x)) <= float(widths[0])*0.5 or absf(point.z-float(plan.road_z)) <= float(widths[1])*0.5:
		return "concrete" if str(plan.road) == "555c60" else "grass"
	for sector in plan.sectors:
		var center: Vector3 = sector.center
		if absf(point.x-center.x)<=12.0 and absf(point.z-center.z)<=12.0:
			return "grass" if str(sector.name) == "BOSQUE" else "concrete"
	return "grass"

static func local_point(center: Vector3, x: float, z: float, angle: float) -> Vector3:
	return center + Vector3(x, 0, z).rotated(Vector3.UP, angle)

static func build(seed_value: int, expansion: bool = false) -> Dictionary:
	return build_for(seed_value,[0,1,2,3,4,5] if expansion else [0,1,2,3],-1,expansion)

static func build_for(seed_value: int, available: Array, chosen: int = -1, nature: bool = false) -> Dictionary:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var candidates: Array = available if not available.is_empty() else [0,1,2,3]
	var index := int(candidates[random.randi_range(0,candidates.size()-1)])
	if candidates.has(chosen):
		index = chosen
	var profile: Dictionary = PROFILES[index]
	var kinds: Array = profile.mix.duplicate()
	# Fisher-Yates with the local RNG, not the global random state.
	for i in range(kinds.size()-1, 0, -1):
		var j := random.randi_range(0, i)
		var old: int = kinds[i]
		kinds[i] = kinds[j]
		kinds[j] = old
	var plan := {"seed": seed_value, "name": profile.name, "road_x": random.randf_range(-2.0,2.0), "road_z": random.randf_range(-2.0,2.0), "sectors": [], "props": [], "crates": [], "health": [], "enemies": [], "trees": [], "spawn": SPAWN, "exits": [EAST_EXIT, WEST_EXIT]}
	plan["ground"] = profile.get("ground","777c62")
	plan["road"] = profile.get("road","555c60")
	plan["road_widths"] = profile.get("road_widths",[11,9])
	plan["profile_index"] = index
	plan["expansion"] = index >= 4 or nature
	var idx := 0
	for sx in [-1,1]:
		for sz in [-1,1]:
			var center := Vector3(float(sx)*20.0+random.randf_range(-1.0,1.0),0,float(sz)*19.0+random.randf_range(-1.0,1.0))
			var template: Dictionary = TEMPLATES[int(kinds[idx])]
			var angle := float(random.randi_range(0,3))*PI/2.0
			plan.sectors.append({"center":center,"name":template.title,"color":template.color})
			for entry in template.props:
				plan.props.append({"asset":entry[0],"position":local_point(center,float(entry[1]),float(entry[2]),angle),"angle":angle+float(entry[3])*PI/2.0,"size":Vector3(float(entry[4]),float(entry[5]),float(entry[6]))})
			# Reserve the center lane for pickups and actors; no colliding scenery there.
			for z in [-5.5,0.0,5.5]:
				plan.crates.append({"position":local_point(center,random.randf_range(-0.6,0.6),float(z)+random.randf_range(-0.7,0.7),angle),"value":random.randi_range(int(template.reward[0]),int(template.reward[1]))})
			plan.enemies.append(local_point(center,0,-10.0,angle))
			if idx < int(profile.enemies)-4:
				plan.enemies.append(local_point(center,0,10.0,angle))
			if idx != 0:
				plan.health.append(local_point(center,2.0,8.0,angle))
			idx += 1
	# Additional road patrols in the military profile, away from spawn and exits.
	if int(profile.enemies) > 8:
		plan.enemies.append(Vector3(float(plan.road_x),0,-24))
		plan.enemies.append(Vector3(float(plan.road_x),0,24))
	# Outer forest belt; no trees in compounds, roads, or protected corners.
	for attempt in range(180):
		if plan.trees.size() >= int(profile.trees):
			break
		var side := -1.0 if random.randi_range(0,1) == 0 else 1.0
		var point := Vector3(side*random.randf_range(36,41),0,random.randf_range(-40,40))
		if absf(point.z-float(plan.road_z)) < 7.0:
			continue
		if point.distance_to(SPAWN) < 9.0 or point.distance_to(EAST_EXIT) < 9.0 or point.distance_to(WEST_EXIT) < 9.0:
			continue
		var clear := true
		for other in plan.trees:
			if point.distance_to(other.position) < (3.0 if int(profile.trees) > 20 else 4.0):
				clear = false
				break
		if clear:
			var tree_asset := "Tree_"+str(random.randi_range(1,4))
			if nature and random.randf() < 0.65:
				tree_asset = EXPANSION_ASSETS[EXPANSION_ASSETS.size()-1-random.randi_range(0,1)]
			plan.trees.append({"asset":tree_asset,"position":point,"angle":random.randf_range(0,TAU)})
	return plan
