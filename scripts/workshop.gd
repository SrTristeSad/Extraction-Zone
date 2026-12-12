extends RefCounted
## Abstract arcade modifiers, one optional slot per expedition.
const MODULES := [
	{"name":"Padrao","price":0,"description":"Sem modulo; nenhum custo adicional."},
	{"name":"Capacidade","price":90,"description":"+30% de capacidade do carregador."},
	{"name":"Agilidade","price":110,"description":"-25% no tempo de recarga."},
	{"name":"Impacto","price":140,"description":"+6 de dano por acerto."}
]
var stock: Array[int] = [0,0,0,0]
var selected := 0
var deployed := 0

func available(index: int) -> bool:
	return index >= 0 and index < MODULES.size() and (index == 0 or stock[index] > 0)

func buy(index: int, credits: int) -> int:
	if index <= 0 or index >= MODULES.size():
		return 0
	var cost := int(MODULES[index].price)
	if credits < cost:
		return 0
	stock[index] += 1
	selected = index
	return cost

func recover(index: int) -> bool:
	if index <= 0 or index >= MODULES.size():
		return false
	stock[index] += 1
	return true

func deploy() -> int:
	deployed = selected if available(selected) else 0
	if deployed > 0:
		stock[deployed] -= 1
	return deployed

func settle(extracted: bool) -> void:
	if extracted and deployed > 0:
		stock[deployed] += 1
	deployed = 0
	if not available(selected):
		selected = 0

func configure(base: Dictionary, index: int) -> Dictionary:
	var stats := base.duplicate()
	match index:
		1: stats.mag = int(ceil(float(base.mag)*1.30))
		2: stats.reload = float(base.reload)*0.75
		3: stats.damage = int(base.damage)+6
	return stats

func load_data(data: Dictionary) -> void:
	var saved: Variant = data.get("module_stock",[])
	stock = [0,0,0,0]
	if saved is Array:
		for i in range(1,mini(saved.size(),MODULES.size())):
			stock[i] = clampi(int(saved[i]),0,99999)
	selected = clampi(int(data.get("module_selected",0)),0,MODULES.size()-1)
	if not available(selected):
		selected = 0
	deployed = 0

func module_loot(index: int) -> Dictionary:
	if index <= 0 or index >= MODULES.size():
		return {}
	return {"kind":"Module","value":int(float(MODULES[index].price)*0.65),"name":"Modulo: "+str(MODULES[index].name),"model":"CardboardBoxes_2","module_index":index}
