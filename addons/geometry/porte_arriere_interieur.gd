extends Area3D

var joueur_proche = false

# Glisse ton Label ici depuis l'inspecteur (voir plus bas)
@export var label_interaction: Label

func _ready() -> void:
	if label_interaction:
		label_interaction.hide()
	body_entered.connect(_on_porte_entree_maison_body_entered)
	body_exited.connect(_on_porte_entree_maison_body_exited)

func _on_porte_entree_maison_body_entered(body: Node3D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		joueur_proche = true
		if label_interaction:
			label_interaction.text = "Press E to go outside"
			label_interaction.show()

func _on_porte_entree_maison_body_exited(body: Node3D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		joueur_proche = false
		if label_interaction:
			label_interaction.hide()
			
func _unhandled_input(event: InputEvent) -> void:
	if joueur_proche and event.is_action_pressed("interagir"):
		if not Inventaire.porte_arriere_ouverte:
			if not Inventaire.cle_obtenue:
				if label_interaction:
					label_interaction.text = "The door is locked"
					label_interaction.show()
				return
			Inventaire.utiliser_cle()
			Inventaire.ouvrir_porte_arriere()
		Transition.changer_scene(
			"res://exterieur1.tscn",
			Vector3(4.062, 0.891, 0.8),  # coordonnées d'arrivée à régler
			0.0,
			0.5,
			1.0
		)
