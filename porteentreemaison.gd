extends Area3D

var joueur_proche := false

@export var label_interaction: Label

func _ready() -> void:
	if label_interaction:
		label_interaction.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		joueur_proche = true
		if label_interaction:
			label_interaction.text = "Press E to go outside"
			label_interaction.show()

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		joueur_proche = false
		if label_interaction:
			label_interaction.hide()

func _unhandled_input(event: InputEvent) -> void:
	if joueur_proche and event.is_action_pressed("interagir"):
		Transition.changer_scene(
			"res://exterieur1.tscn",
			Vector3(6.345, 0.886, 9.46),
			PI,
			0.5,
			1.0
		)
