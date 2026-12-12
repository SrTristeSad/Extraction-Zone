extends Node
## Optional original CC0 Kenney Impact Sounds. No synthetic or fake replacements.
const ROOT := "res://assets/complementary/impact_sounds/Audio/"
const GROUPS := ["footstep_grass","footstep_concrete","impactMetal_light","impactSoft_medium","impactGeneric_light","impactWood_light"]
const VOICE_LIMIT := 12
var clips: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
var random := RandomNumberGenerator.new()
var enabled := true
var walked := 0.0

static func has_pack() -> bool:
	return ResourceLoader.exists(ROOT+"footstep_grass_000.ogg","AudioStream") and ResourceLoader.exists(ROOT+"impactGeneric_light_000.ogg","AudioStream")

func _ready() -> void:
	random.randomize()
	for group in GROUPS:
		var variants: Array[AudioStream] = []
		for index in range(5):
			var path := ROOT+str(group)+"_%03d.ogg" % index
			if ResourceLoader.exists(path,"AudioStream"):
				var stream := ResourceLoader.load(path,"AudioStream") as AudioStream
				if stream != null:
					variants.append(stream)
		clips[group] = variants
	for i in range(VOICE_LIMIT):
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)

func effect(group: String, position: Vector3, listener: Vector3, volume: float = -12.0) -> void:
	if not enabled:
		return
	var variants: Array = clips.get(group,[])
	if variants.is_empty():
		return
	var distance := position.distance_to(listener)
	if distance >= 30.0:
		return
	for voice in voices:
		if not voice.playing:
			voice.stream = variants[random.randi_range(0,variants.size()-1)]
			voice.pitch_scale = random.randf_range(0.94,1.06)
			voice.volume_db = volume - distance*0.65
			voice.play()
			return

func footstep(previous: Vector3, current: Vector3, running: bool, surface: String) -> void:
	var displacement := Vector2(current.x-previous.x,current.z-previous.z).length()
	if displacement < 0.001:
		return
	walked += displacement
	var stride := 1.25 if running else 1.05
	if walked >= stride:
		walked = fmod(walked,stride)
		effect("footstep_"+surface,current,current,-14.0 if running else -19.0)
