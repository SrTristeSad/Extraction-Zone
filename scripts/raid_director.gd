extends RefCounted
## Optional goals pay only on successful extraction.
const CONTRACTS := [
	{"name":"Suprimentos","metric":"crates","target":3,"reward":75,"unit":"caixas"},
	{"name":"Recuperacao de carga","metric":"value","target":150,"reward":100,"unit":"cr de saque"},
	{"name":"Limpeza da zona","metric":"kills","target":3,"reward":120,"unit":"abates"}
]
var contract_index := 0
var schedule: Array[Dictionary] = []
var cursor := 0

func reset(random: RandomNumberGenerator) -> void:
	contract_index = random.randi_range(0,CONTRACTS.size()-1)
	schedule.clear()
	cursor = 0
	var first := "cache" if random.randi_range(0,1) == 0 else "reinforcement"
	var second := "reinforcement" if first == "cache" else "cache"
	var time := random.randf_range(40.0,75.0)
	schedule.append({"kind":first,"time":time})
	schedule.append({"kind":second,"time":time+random.randf_range(65.0,100.0)})

func goal() -> Dictionary:
	return CONTRACTS[contract_index]

func progress(crates: int, value: int, kills: int) -> int:
	match goal().metric:
		"crates": return crates
		"value": return value
		"kills": return kills
	return 0

func reward(crates: int, value: int, kills: int, extracted: bool) -> int:
	if extracted and progress(crates,value,kills) >= int(goal().target):
		return int(goal().reward)
	return 0

func due(elapsed: float) -> String:
	if cursor >= schedule.size():
		return ""
	if elapsed < float(schedule[cursor].time):
		return ""
	return str(schedule[cursor].kind)

func resolve(elapsed: float, placed: bool) -> void:
	if cursor >= schedule.size():
		return
	if placed:
		cursor += 1
	else:
		schedule[cursor].time = elapsed+10.0
