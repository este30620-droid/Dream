extends MeshInstance3D

func _ready() -> void:
	var mat := get_active_material(0) as StandardMaterial3D
	if mat:
		mat.emission_enabled = true
		mat.emission = Color("374f37ff")
