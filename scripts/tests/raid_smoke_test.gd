extends SceneTree
## Test a real raid with isolated persistence, never the player's normal save.
const Main = preload("res://scripts/main.gd")
const Scene = preload("res://main.tscn")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game := Scene.instantiate() as Main
	game.save_path = "user://extraction_zone_ci_smoke.json"
	if FileAccess.file_exists(game.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	root.add_child(game)
	await process_frame
	var failures := 0
	game.region_choice.select(1)
	game.start_raid()
	if game.mode != "raid":
		push_error("Raid did not start")
		failures += 1
	else:
		for i in range(90):
			await physics_frame
		if game.mode != "raid" or not is_instance_valid(game.player):
			push_error("Raid ended unexpectedly")
			failures += 1
		else:
			if game.enemies.size() < 6 or game.loot.size() < 12:
				push_error("Actors or loot missing")
				failures += 1
			game.finish(false,"CI smoke")
			await process_frame
			if game.mode != "base":
				failures += 1
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://extraction_zone_ci_smoke.json"))
	print("Raid smoke checks; failures: ",failures)
	quit(0 if failures == 0 else 1)
