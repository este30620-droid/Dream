extends Area3D
## Passage vers la forêt : téléporte le joueur seulement s'il tient le vélo.

@export var scene_foret := "res://maison_2.tscn"
@export var position_arrivee := Vector3.ZERO
@export var rotation_arrivee := 0.0

var _en_cours := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if _en_cours or not body.is_in_group("player"):
		return
	_en_cours = true
	Transition.changer_scene(
		"maison_2.tscn",
		Vector3(-12.34, 1.0, 13.446),  # position d'arrivée (x, y, z)
		0.0,                           # rotation Y en radians
		0.5,                          # durée du fondu
		1.0                           # attente sur fond noir (secondes)
	)
