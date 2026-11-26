extends Area3D

var joueur_proche = false

# Glisse ton Label ici depuis l'inspecteur (voir plus bas)
@export var label_interaction: Label

func _ready() -> void:
	if label_interaction:
		label_interaction.hide()
	body_entered.connect(_on_porte_entree_body_entered)
	body_exited.connect(_on_porte_entree_body_exited)

func _on_porte_entree_body_entered(body: Node3D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		joueur_proche = true
		if label_interaction:
			label_interaction.text = "Press E to enter"
			label_interaction.show()

func _on_porte_entree_body_exited(body: Node3D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		joueur_proche = false
		if label_interaction:
			label_interaction.hide()

func _unhandled_input(event: InputEvent) -> void:
	if joueur_proche and event.is_action_pressed("interagir"):
		Transition.changer_scene(
		"maison_interieur.tscn",
		Vector3(6.388, 1.5, 8.0432),  # position d'arrivée (x, y, z)
		0.0,                     # rotation Y en radians
		0.5,                     # durée du fondu
		1.0                     # attente sur fond noir (secondes)
)
