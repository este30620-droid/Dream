extends Area3D
## Livre : E affiche une page plein écran. E ou Échap la referme.

@export var image_page: Texture2D

var joueur_proche := false
var ouvert := false
var calque: CanvasLayer
var image: TextureRect


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_construire_affichage()


## Crée l'affichage par code : aucun nœud à assigner ou à nommer.
func _construire_affichage() -> void:
	calque = CanvasLayer.new()
	calque.layer = 10
	calque.visible = false

	var fond := ColorRect.new()
	fond.color = Color(0, 0, 0, 0.7)
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	calque.add_child(fond)

	image = TextureRect.new()
	image.set_anchors_preset(Control.PRESET_FULL_RECT)
	image.offset_left = 60.0
	image.offset_top = 60.0
	image.offset_right = -60.0
	image.offset_bottom = -60.0
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	calque.add_child(image)

	get_tree().current_scene.add_child.call_deferred(calque)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and not ouvert:
		joueur_proche = true
		Inventaire.afficher_texte("Press E to read")


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		joueur_proche = false
		if not ouvert:
			Inventaire.masquer_texte()


func _unhandled_input(event: InputEvent) -> void:
	if ouvert and (event.is_action_pressed("interagir") or event.is_action_pressed("ui_cancel")):
		fermer()
		get_viewport().set_input_as_handled()
	elif joueur_proche and not ouvert and event.is_action_pressed("interagir"):
		ouvrir()
		get_viewport().set_input_as_handled()


func ouvrir() -> void:
	if image_page == null:
		push_warning("livre : Image Page n'est pas assignée")
		return
	ouvert = true
	image.texture = image_page
	calque.visible = true
	Inventaire.masquer_texte()
	get_tree().call_group("player", "SetCanMove", false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func fermer() -> void:
	ouvert = false
	calque.visible = false
	get_tree().call_group("player", "SetCanMove", true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if joueur_proche:
		Inventaire.afficher_texte("Press E to read")
