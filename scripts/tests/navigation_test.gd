extends SceneTree
const Navigation = preload("res://scripts/raid_navigation.gd")
const Layout = preload("res://scripts/raid_layout.gd")

func _initialize() -> void:
	var nav := Navigation.new()
	var failures := 0
	nav.build({"props":[{"position":Vector3.ZERO,"size":Vector3(2,3,14),"angle":0.0}],"trees":[]})
	var path := nav.route(Vector3(-6,0,0),Vector3(6,0,0))
	if path.is_empty():
		failures += 1
	else:
		if path[0] != Vector3(-6,0,0) or path[-1] != Vector3(6,0,0):
			failures += 1
		for point in path:
			if nav.grid.is_point_solid(nav.cell(point)):
				failures += 1
	var detour := false
	for point in path:
		if absf(point.z) >= 8.0:
			detour = true
	if not detour:
		failures += 1
	nav.build({"props":[],"trees":[]})
	if nav.grid.is_point_solid(Vector2i.ZERO):
		push_error("Old obstacle survived grid rebuild")
		failures += 1
	var clear_path := nav.route(Vector3(-6,0,0),Vector3(6,0,0))
	if clear_path.size() != 13:
		push_error("Empty map should allow direct route")
		failures += 1
	for seed_value in range(48):
		var plan := Layout.build_for(seed_value,[0,1,2,3,4,5],seed_value%6,false)
		nav.build(plan)
		if not nav.connected(plan):
			push_error("Disconnected layout: "+str(seed_value))
			failures += 1
		for exit in plan.exits:
			if nav.route(plan.spawn,exit).is_empty():
				push_error("Disconnected extraction: "+str(seed_value))
				failures += 1
		for crate in plan.crates:
			if nav.route(plan.spawn,crate.position).is_empty():
				push_error("Disconnected crate: "+str(seed_value))
				failures += 1
	print("Navigation checks: 48 layouts and wall detour; failures: ",failures)
	quit(0 if failures == 0 else 1)
