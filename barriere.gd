extends StaticBody3D
## Bloque la forêt tant que Inventaire.peut_franchir_foret() est faux.

@onready var collision: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	Quetes.etape_validee.connect(_maj)
	Inventaire.inventaire_changee.connect(_maj)
	_maj()


func _maj(_arg: Variant = null) -> void:
	collision.set_deferred("disabled", Inventaire.peut_franchir_foret())
