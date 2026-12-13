extends RefCounted
## A* over the static raid footprint, with conservative clearance for the actor capsule.
const HALF := 43
const CLEARANCE := 0.55
var grid := AStarGrid2D.new()

func build(plan: Dictionary) -> void:
	# update() is a no-op when the grid is not dirty. Recreate it per raid.
	grid = AStarGrid2D.new()
	grid.region = Rect2i(-HALF,-HALF,HALF*2+1,HALF*2+1)
	grid.cell_size = Vector2.ONE
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for entry in plan.props:
		if entry.size != Vector3.ZERO:
			block_box(entry.position,entry.size,float(entry.angle))
	for entry in plan.trees:
		block_box(entry.position,Vector3(0.8,3,0.8),float(entry.angle))

func block_box(center: Vector3, extent: Vector3, angle: float) -> void:
	var radius := Vector2(extent.x,extent.z).length()*0.5+CLEARANCE+1.0
	var lo_x := maxi(-HALF,floori(center.x-radius))
	var hi_x := mini(HALF,ceili(center.x+radius))
	var lo_z := maxi(-HALF,floori(center.z-radius))
	var hi_z := mini(HALF,ceili(center.z+radius))
	for x in range(lo_x,hi_x+1):
		for z in range(lo_z,hi_z+1):
			var relative := (Vector3(x,0,z)-center).rotated(Vector3.UP,-angle)
			if absf(relative.x)<=extent.x*0.5+CLEARANCE and absf(relative.z)<=extent.z*0.5+CLEARANCE:
				grid.set_point_solid(Vector2i(x,z),true)

func cell(point: Vector3) -> Vector2i:
	return Vector2i(clampi(roundi(point.x),-HALF,HALF),clampi(roundi(point.z),-HALF,HALF))

func closest_open(point: Vector3) -> Vector2i:
	var origin := cell(point)
	if not grid.is_point_solid(origin):
		return origin
	var best := origin
	var score := INF
	for radius in range(1,7):
		for x in range(-radius,radius+1):
			for z in range(-radius,radius+1):
				if absi(x)!=radius and absi(z)!=radius:
					continue
				var candidate := origin+Vector2i(x,z)
				if not grid.is_in_boundsv(candidate) or grid.is_point_solid(candidate):
					continue
				var distance := Vector2(candidate).distance_squared_to(Vector2(point.x,point.z))
				if distance < score:
					score = distance
					best = candidate
		if score < INF:
			return best
	return origin

func route(start: Vector3, target: Vector3) -> PackedVector3Array:
	var from := closest_open(start)
	var to := closest_open(target)
	var points := PackedVector3Array()
	if grid.is_point_solid(from) or grid.is_point_solid(to):
		return points
	for id in grid.get_id_path(from,to,false):
		points.append(Vector3(id.x,0,id.y))
	return points

# Reject a disconnected map before deploying equipment. Check actual planned goals.
func connected(plan: Dictionary) -> bool:
	var start: Vector3 = plan.spawn
	for destination in plan.exits + plan.enemies + plan.health:
		if route(start,destination).is_empty():
			return false
	for crate in plan.crates:
		if route(start,crate.position).is_empty():
			return false
	return true
