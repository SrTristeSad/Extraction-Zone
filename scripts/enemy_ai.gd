extends RefCounted
## Game-only enemy state machine. Uses the raid's actual collision geometry.
const Actor = preload("res://scripts/actor.gd")
const SIGHT := 18.0
const HEARING := 23.0
const MEMORY := 6.0
const SCAN_INTERVAL := 0.25
const FIRE_RANGE := [11.0,9.0,15.0]
const DAMAGE := [9,6,16]
const COOLDOWN := [1.0,0.75,1.6]

func is_opponent(actor: Actor, other: Actor) -> bool:
	return is_instance_valid(other) and not other.dead and other.health > 0 and actor != other and actor.faction != other.faction

func remember(actor: Actor, point: Vector3, seconds: float) -> void:
	actor.last_seen = point
	actor.alert = maxf(actor.alert,seconds)
	actor.ai_search_time = 0.0

func on_shot(game, shooter: Actor) -> void:
	for node in game.enemies:
		var actor := node as Actor
		if not is_instance_valid(actor) or actor.dead or not is_opponent(actor,shooter):
			continue
		if actor.position.distance_squared_to(shooter.position) <= HEARING*HEARING and not is_instance_valid(actor.ai_target):
			remember(actor,shooter.position,4.5)

func can_see(game, actor: Actor, other: Actor) -> bool:
	if not is_opponent(actor,other):
		return false
	var distance := actor.position.distance_to(other.position)
	if distance > SIGHT:
		return false
	# Nearby noise/movement is noticeable; distant vision requires the front arc.
	var direction := (other.position-actor.position).normalized()
	if distance > 6.0 and actor.global_transform.basis.z.dot(direction) < -0.25:
		return false
	var hit: Dictionary = game.ray(actor.position+Vector3.UP*1.1,other.position+Vector3.UP*1.1,actor)
	return not hit.is_empty() and hit.collider == other

func scan(game, actor: Actor) -> Actor:
	var best: Actor = null
	var score := INF
	var candidates: Array = [game.player] + game.enemies
	for node in candidates:
		var other := node as Actor
		if not can_see(game,actor,other):
			continue
		var distance := actor.position.distance_squared_to(other.position)
		# A currently visible opponent is slightly preferred to avoid flickering targets.
		if other == actor.ai_target:
			distance *= 0.75
		if distance < score:
			score = distance
			best = other
	return best

func share_contact(game, actor: Actor, position: Vector3) -> void:
	for node in game.enemies:
		var ally := node as Actor
		if not is_instance_valid(ally) or ally.dead or ally == actor or ally.faction != actor.faction:
			continue
		if ally.position.distance_squared_to(actor.position) < 100.0 and not is_instance_valid(ally.ai_target):
			remember(ally,position,3.5)

func find_cover(game, actor: Actor, opponent: Actor) -> Vector3:
	# Inspect game colliders, not models or real-world geometry.
	var best := actor.position
	var best_score := INF
	for i in range(8):
		var offset := Vector3.FORWARD.rotated(Vector3.UP,float(i)*TAU/8.0)
		var point := actor.position+offset*3.0
		if absf(point.x)>42.0 or absf(point.z)>42.0:
			continue
		var origin := actor.position+Vector3.UP*0.75
		var path: Dictionary = game.ray(origin,point+Vector3.UP*0.75,actor)
		if not path.is_empty():
			continue
		var shield: Dictionary = game.ray(point+Vector3.UP*1.1,opponent.position+Vector3.UP*1.1,actor)
		if shield.is_empty() or not shield.collider is StaticBody3D:
			continue
		var distance := point.distance_squared_to(opponent.position)
		if distance < best_score:
			best_score = distance
			best = point
	return best

# Three probes approximate the actor capsule instead of testing only its center.
func corridor_clear(game, actor: Actor, direction: Vector3, length: float) -> bool:
	var ahead := actor.position+Vector3.UP*0.65
	var side := direction.cross(Vector3.UP)*0.39
	for offset in [Vector3.ZERO,side,-side]:
		var start: Vector3 = ahead+offset
		var hit: Dictionary = game.ray(start,start+direction*length,actor)
		if not hit.is_empty():
			return false
	return true

func steer(game, actor: Actor, target: Vector3, delta: float) -> Vector3:
	var direction := target-actor.position
	direction.y = 0.0
	if direction.length_squared() < 0.36:
		return Vector3.ZERO
	direction = direction.normalized()
	actor.ai_block_time = maxf(0.0,actor.ai_block_time-delta)
	if actor.ai_block_time > 0.0:
		if corridor_clear(game,actor,actor.ai_detour,1.4):
			return actor.ai_detour
		actor.ai_block_time = 0.0
	if corridor_clear(game,actor,direction,1.6):
		return direction
	var best := Vector3.ZERO
	var best_score := INF
	for degrees in [35.0,-35.0,65.0,-65.0,90.0,-90.0,135.0,-135.0,180.0]:
		var option := direction.rotated(Vector3.UP,deg_to_rad(degrees))
		if corridor_clear(game,actor,option,2.0):
			var score := (actor.position+option*2.0).distance_squared_to(target)
			if score < best_score:
				best_score = score
				best = option
	actor.ai_detour = best
	actor.ai_block_time = 0.55 if best != Vector3.ZERO else 0.0
	return best

# A* handles static scenery; existing corridor checks handle moving actors.
func navigate(game, actor: Actor, target: Vector3, delta: float) -> Vector3:
	actor.ai_route_timer -= delta
	var difference := target-actor.position
	difference.y = 0.0
	if difference.length_squared() < 0.36:
		actor.ai_route.clear()
		return Vector3.ZERO
	if actor.ai_route_timer <= 0.0 or actor.ai_route_goal.distance_squared_to(target) > 4.0:
		actor.ai_route = game.navigation.route(actor.position,target)
		actor.ai_route_goal = target
		actor.ai_route_timer = 0.8 + float(actor.get_instance_id()%7)*0.035
	while not actor.ai_route.is_empty():
		var offset := actor.ai_route[0]-actor.position
		offset.y = 0.0
		if offset.length_squared() > 0.35:
			break
		actor.ai_route.remove_at(0)
	if not actor.ai_route.is_empty():
		var waypoint := actor.ai_route[0]
		return steer(game,actor,waypoint,delta)
	if game.navigation.cell(actor.position) == game.navigation.cell(target):
		return steer(game,actor,target,delta)
	return Vector3.ZERO

func tick(game, actor: Actor, delta: float) -> void:
	actor.cooldown -= delta
	actor.alert = maxf(0.0,actor.alert-delta)
	actor.ai_scan -= delta
	actor.ai_cover_time = maxf(0.0,actor.ai_cover_time-delta)
	if actor.ai_scan <= 0.0:
		actor.ai_scan = SCAN_INTERVAL
		var seen := scan(game,actor)
		actor.ai_target = seen
		if is_instance_valid(seen):
			remember(actor,seen.position,MEMORY)
			share_contact(game,actor,seen.position)
	var opponent := actor.ai_target as Actor
	var visible := can_see(game,actor,opponent)
	if visible:
		remember(actor,opponent.position,MEMORY)
	elif is_instance_valid(opponent):
		actor.ai_target = null
	var target := actor.patrol
	var speed := 1.8
	var firing := false
	var idx := clampi(int(actor.get_meta("weapon_index",0)),0,2)
	if actor.ai_cover_valid and actor.ai_cover_time > 0.0:
		actor.ai_state = "COVER"
		target = actor.ai_cover
		speed = 3.4
		if actor.position.distance_squared_to(target) < 0.65:
			target = actor.position
	elif visible:
		actor.ai_cover_valid = false
		var distance := actor.position.distance_to(opponent.position)
		actor.ai_state = "ENGAGE"
		target = opponent.position
		speed = 3.0
		if actor.health <= 28 and actor.ai_cover_time <= 0.0:
			var cover := find_cover(game,actor,opponent)
			# Cooldown also prevents repeated expensive unsuccessful cover searches.
			actor.ai_cover_time = 2.0
			if cover.distance_squared_to(actor.position) > 1.0:
				actor.ai_cover_valid = true
				actor.ai_cover = cover
				actor.ai_cover_time = 3.0
				target = cover
				actor.ai_state = "COVER"
		if actor.ai_state == "ENGAGE" and distance <= float(FIRE_RANGE[idx]):
			target = actor.position
			if actor.cooldown <= 0.0:
				actor.cooldown = game.rng.randf_range(0.85,1.5)*float(COOLDOWN[idx])
				actor.face(opponent.position)
				game.shoot(actor,opponent.position+Vector3(game.rng.randf_range(-0.65,0.65),0,game.rng.randf_range(-0.65,0.65)),int(DAMAGE[idx]),20.0)
				firing = true
	elif actor.alert > 0.0:
		actor.ai_cover_valid = false
		actor.ai_state = "INVESTIGATE"
		target = actor.last_seen
		speed = 3.1
		if actor.position.distance_squared_to(target) < 1.0:
			actor.ai_search_time = 3.0
			actor.ai_search_point = actor.last_seen+Vector3(game.rng.randf_range(-2.0,2.0),0,game.rng.randf_range(-2.0,2.0))
			actor.alert = 0.0
	elif actor.ai_search_time > 0.0:
		actor.ai_state = "SEARCH"
		actor.ai_search_time -= delta
		target = actor.ai_search_point
		speed = 2.0
		if actor.position.distance_squared_to(target) < 0.6:
			actor.ai_search_point = actor.last_seen+Vector3(game.rng.randf_range(-3.0,3.0),0,game.rng.randf_range(-3.0,3.0))
	else:
		actor.ai_cover_valid = false
		actor.ai_state = "PATROL"
		if actor.position.distance_squared_to(actor.patrol) < 1.1:
			actor.ai_patrol_wait += delta
			target = actor.position
			if actor.ai_patrol_wait >= 1.2:
				var next := actor.origin+Vector3(game.rng.randf_range(-6.0,6.0),0,game.rng.randf_range(-6.0,6.0))
				var candidate: Vector2i = game.navigation.closest_open(next)
				actor.patrol = Vector3(candidate.x,0,candidate.y)
				actor.ai_patrol_wait = 0.0
				actor.ai_route_timer = 0.0
				target = actor.patrol
		else:
			actor.ai_patrol_wait = 0.0
			target = actor.patrol
			if actor.ai_route.is_empty() and actor.ai_route_timer > 0.0:
				# Choose a fresh patrol point after a failed route rather than freezing.
				actor.patrol = actor.position
				actor.ai_route_timer = 0.0
				target = actor.position
	target.x = clampf(target.x,-42.0,42.0)
	target.z = clampf(target.z,-42.0,42.0)
	var direction := navigate(game,actor,target,delta)
	if visible:
		actor.face(opponent.position)
	elif direction.length_squared() > 0.01:
		actor.face(actor.position+direction)
	actor.move_actor(direction,speed,firing or (visible and actor.ai_state == "ENGAGE" and actor.cooldown > 0.65))
