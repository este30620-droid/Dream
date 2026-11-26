extends Area3D

var joueur_proche := false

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
	if not joueur_proche or not event.is_action_pressed("interagir"):
		return
	# On ne rentre pas à vélo
	if Inventaire.possede_type("velo"):
		Inventaire.message("You can't bring the bike inside.", 2.0)
		return
	Transition.changer_scene(
		"maison_interieur.tscn",
		Vector3(4.043, 1.5, 2.067),  # position d'arrivée (x, y, z)
		PI,                            # rotation Y en radians
		0.5,                           # durée du fondu
		1.0                            # attente sur fond noir (secondes)
	)
