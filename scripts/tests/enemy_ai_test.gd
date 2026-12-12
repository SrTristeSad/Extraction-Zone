extends SceneTree
const AI = preload("res://scripts/enemy_ai.gd")
const Actor = preload("res://scripts/actor.gd")
func _initialize() -> void:
	var brain := AI.new()
	var player := Actor.new()
	var guard := Actor.new()
	var ally := Actor.new()
	var raider := Actor.new()
	guard.faction = 1
	ally.faction = 1
	raider.faction = 2
	var checks := [
		brain.is_opponent(guard,player),
		brain.is_opponent(guard,raider),
		not brain.is_opponent(guard,ally),
		not brain.is_opponent(guard,guard)
	]
	raider.dead = true
	checks.append(not brain.is_opponent(guard,raider))
	brain.remember(guard,Vector3(2,0,3),6.0)
	checks.append(guard.last_seen == Vector3(2,0,3) and guard.alert == 6.0)
	brain.remember(guard,Vector3.ZERO,2.0)
	checks.append(guard.alert == 6.0 and guard.last_seen == Vector3.ZERO)
	var failures := checks.count(false)
	for actor in [player,guard,ally,raider]:
		actor.free()
	print("Faction/memory checks: ",checks.size(),"; failures: ",failures)
	quit(0 if failures == 0 else 1)
