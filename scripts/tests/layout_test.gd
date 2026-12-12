extends SceneTree
const Layout = preload("res://scripts/raid_layout.gd")

func _initialize() -> void:
	var failures := 0
	var profiles := {}
	var expansion := Layout.expansion_ready()
	for seed_value in range(200):
		var plan: Dictionary = Layout.build(seed_value,expansion)
		var again: Dictionary = Layout.build(seed_value,expansion)
		profiles[plan.name] = true
		if plan != again or plan.crates.size() != 12 or plan.health.size() != 3 or plan.sectors.size() != 4 or plan.exits.size() != 2 or not plan.enemies.size() in [6,8,10]:
			push_error("Invalid layout seed " + str(seed_value))
			failures += 1
		var points: Array = [plan.spawn] + plan.exits + plan.enemies + plan.health
		for crate in plan.crates:
			points.append(crate.position)
		for entry in plan.props:
			if not ResourceLoader.exists(Layout.asset_path(str(entry.asset)),"PackedScene"):
				push_error("Missing asset: "+str(entry.asset))
				failures += 1
			var bounds: Vector3 = entry.size
			if bounds == Vector3.ZERO:
				continue
			for point in points:
				var local: Vector3 = (point-entry.position).rotated(Vector3.UP,-float(entry.angle))
				if absf(local.x) < bounds.x/2.0+0.4 and absf(local.z) < bounds.z/2.0+0.4:
					push_error("Blocked spawn/loot at seed "+str(seed_value))
					failures += 1
		for tree in plan.trees:
			for point in points:
				if point.distance_to(tree.position) < 0.9:
					push_error("Tree blocks spawn/loot at seed "+str(seed_value))
					failures += 1
	if profiles.size() != (6 if expansion else 4):
		push_error("Not all profiles generated")
		failures += 1
	print("Layout checks: 200 seeds; failures: ",failures)
	quit(0 if failures == 0 else 1)
