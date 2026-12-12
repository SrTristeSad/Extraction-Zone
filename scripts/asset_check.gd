extends RefCounted
## Validate imported scenes before any expedition equipment is debited.
const REQUIRED := [
  "res://assets/Environment/glTF/CardboardBoxes_1.gltf",
  "res://assets/Environment/glTF/CardboardBoxes_2.gltf",
  "res://assets/Environment/glTF/Container_Long.gltf",
  "res://assets/Environment/glTF/Container_Small.gltf",
  "res://assets/Environment/glTF/Crate.gltf",
  "res://assets/Environment/glTF/Debris_BrokenCar.gltf",
  "res://assets/Environment/glTF/ExplodingBarrel.gltf",
  "res://assets/Environment/glTF/GasTank.gltf",
  "res://assets/Environment/glTF/Health.gltf",
  "res://assets/Environment/glTF/Pallet.gltf",
  "res://assets/Environment/glTF/SackTrench.gltf",
  "res://assets/Environment/glTF/Structure_1.gltf",
  "res://assets/Environment/glTF/Structure_3.gltf",
  "res://assets/Environment/glTF/Tank.gltf",
  "res://assets/Environment/glTF/Tree_1.gltf",
  "res://assets/Environment/glTF/Tree_2.gltf",
  "res://assets/Environment/glTF/Tree_3.gltf",
  "res://assets/Environment/glTF/Tree_4.gltf",
  "res://assets/Environment/glTF/WaterTank_Floor.gltf",
  "res://assets/Characters/glTF/Character_Enemy.gltf",
  "res://assets/Characters/glTF/Character_Soldier.gltf",
  "res://assets/Guns/glTF/AK.gltf",
  "res://assets/Guns/glTF/SMG.gltf",
  "res://assets/Guns/glTF/Sniper.gltf"
]

static func problems() -> PackedStringArray:
	var errors := PackedStringArray()
	for path in REQUIRED:
		if not FileAccess.file_exists(path):
			errors.append("Arquivo ausente: "+path)
		elif not ResourceLoader.exists(path,"PackedScene"):
			errors.append("Modelo nao importado: "+path)
		else:
			var scene := ResourceLoader.load(path,"PackedScene") as PackedScene
			if scene == null or not scene.can_instantiate():
				errors.append("Modelo invalido: "+path)
	return errors
