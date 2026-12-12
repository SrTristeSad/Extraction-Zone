extends RefCounted
## Fictional raid health rules; values are game balance, not medical simulation.
const MAX_HEALTH := 100
const MAX_BLEED := 3
const DURATION := {"bandage":1.2,"medkit":2.5,"splint":1.8}
var bleeding := 0
var injury := false
var bleed_clock := 0.0
var pending := ""
var remaining := 0.0
var damage_taken := 0

func reset() -> void:
	bleeding = 0
	injury = false
	bleed_clock = 0.0
	pending = ""
	remaining = 0.0
	damage_taken = 0

func hit(damage: int, bleed_roll: float, injury_roll: float) -> void:
	if damage <= 0:
		return
	damage_taken += damage
	cancel()
	if damage >= 6 and bleed_roll < minf(0.65,0.12+float(damage)*0.025):
		bleeding = mini(MAX_BLEED,bleeding+1)
	if damage >= 10 and injury_roll < 0.28:
		injury = true

func tick_bleeding(delta: float) -> int:
	if bleeding == 0:
		bleed_clock = 0.0
		return 0
	bleed_clock += maxf(0.0,delta)
	var ticks := int(bleed_clock / 2.0)
	bleed_clock -= float(ticks)*2.0
	return ticks*bleeding

func speed_factor() -> float:
	return 0.70 if injury else 1.0

func can_start(kind: String, health: int) -> bool:
	if not pending.is_empty():
		return false
	match kind:
		"bandage": return bleeding > 0
		"medkit": return health < MAX_HEALTH
		"splint": return injury
	return false

func begin(kind: String, health: int) -> bool:
	if not can_start(kind,health):
		return false
	pending = kind
	remaining = float(DURATION[kind])
	return true

func cancel() -> bool:
	var active := not pending.is_empty()
	pending = ""
	remaining = 0.0
	return active

func advance(delta: float) -> String:
	if pending.is_empty():
		return ""
	remaining -= maxf(0.0,delta)
	if remaining > 0.0:
		return ""
	var completed := pending
	cancel()
	return completed

func apply(kind: String, health: int) -> int:
	match kind:
		"bandage":
			bleeding = 0
			bleed_clock = 0.0
		"medkit":
			return mini(MAX_HEALTH,health+45)
		"splint":
			injury = false
	return health
