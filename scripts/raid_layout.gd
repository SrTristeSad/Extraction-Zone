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
  }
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
  }
]

static func local_point(center: Vector3, x: float, z: float, angle: float) -> Vector3:
	return center + Vector3(x, 0, z).rotated(Vector3.UP, angle)

static func build(seed_value: int) -> Dictionary:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var profile: Dictionary = PROFILES[random.randi_range(0, PROFILES.size()-1)]
	var kinds: Array = profile.mix.duplicate()
	# Fisher-Yates with the local RNG, not the global random state.
	for i in range(kinds.size()-1, 0, -1):
		var j := random.randi_range(0, i)
		var old: int = kinds[i]
		kinds[i] = kinds[j]
		kinds[j] = old
	var plan := {"seed": seed_value, "name": profile.name, "road_x": random.randf_range(-2.0,2.0), "road_z": random.randf_range(-2.0,2.0), "sectors": [], "props": [], "crates": [], "health": [], "enemies": [], "trees": [], "spawn": SPAWN, "exits": [EAST_EXIT, WEST_EXIT]}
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
			if point.distance_to(other.position) < 4.0:
				clear = false
				break
		if clear:
			plan.trees.append({"asset":"Tree_"+str(random.randi_range(1,4)),"position":point,"angle":random.randf_range(0,TAU)})
	return plan
