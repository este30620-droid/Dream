extends CanvasLayer

var fondu: ColorRect
var en_transition := false

func _ready() -> void:
	
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS

	fondu = ColorRect.new()
	fondu.color = Color.BLACK
	fondu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondu.modulate.a = 0.0
	add_child(fondu)
	fondu.anchor_right = 1.0
	fondu.anchor_bottom = 1.0

func changer_scene(chemin: String, position: Vector3, rotation_y: float = 0.0, duree_fondu: float = 0.5, duree_noir: float = 1.5) -> void:
	if en_transition:
		return
	en_transition = true

	var ancien_joueur := get_tree().get_first_node_in_group("player")
	if ancien_joueur and ancien_joueur.has_method("SetCanMove"):
		ancien_joueur.SetCanMove(false)

	await _fondu_vers(1.0, duree_fondu)
	await get_tree().create_timer(duree_noir, true, false, true).timeout

	get_tree().change_scene_to_file(chemin)
	await get_tree().scene_changed
	await get_tree().physics_frame

	var joueur := get_tree().get_first_node_in_group("player")
	print("joueur trouvé : ", joueur, " position : ", position)
	if joueur:
		joueur.global_position = position
		joueur.rotation.y = rotation_y
		if joueur is CharacterBody3D:
			joueur.velocity = Vector3.ZERO
			
	await _fondu_vers(0.0, duree_fondu)
	en_transition = false

func _fondu_vers(cible: float, duree: float) -> void:
	var depart: float = fondu.modulate.a
	var temps := 0.0
	while temps < duree:
		temps += get_process_delta_time()
		fondu.modulate.a = lerpf(depart, cible, clampf(temps / duree, 0.0, 1.0))
		await get_tree().process_frame
	fondu.modulate.a = cible
