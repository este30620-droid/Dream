extends Area3D
## Objet ramassable universel. Une instance par objet, configurée dans l'inspecteur.

@export var identifiant := "objet"
@export var nom_affiche := "objet"
@export_enum("lampe", "cle", "objet", "velo") var type_objet := "objet"
@export_enum("droite", "gauche", "deux") var main := "droite"
@export var scene_visuel: PackedScene
@export var echelle := 1.0
@export var echelle_main := 1.0
@export var rotation_main := Vector3.ZERO
@export var decalage_main := Vector3.ZERO

## Vrai quand l'objet est recréé par le code (lâché ou reposé).
var est_pose := false
var joueur_proche := false

@onready var visuel: Node3D = $Visuel
@onready var solide: CollisionShape3D = get_node_or_null("Solide/CollisionShape3D")


func _ready() -> void:
	if not est_pose and Inventaire.est_indisponible(identifiant):
		queue_free()
		return
	visuel.scale = Vector3.ONE * echelle
	if scene_visuel:
		visuel.add_child(scene_visuel.instantiate())
	_ajuster_collision()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if Inventaire.est_verrouille(identifiant):
		monitorable = false
		monitoring = false


## Boîte englobante du modèle, en coordonnées locales au pickup.
func boite_locale() -> AABB:
	var inverse := global_transform.affine_inverse()
	var boite := AABB()
	var premier := true
	for node in visuel.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var locale := mi.get_aabb()
		for i in 8:
			var point := inverse * (mi.global_transform * locale.get_endpoint(i))
			if premier:
				boite = AABB(point, Vector3.ZERO)
				premier = false
			else:
				boite = boite.expand(point)
	return boite


func _ajuster_collision() -> void:
	if solide == null:
		return
	var boite := boite_locale()
	var forme := BoxShape3D.new()
	forme.size = boite.size
	solide.shape = forme
	solide.position = boite.get_center()


## Pose l'objet sur la surface trouvée : le bas du modèle touche le point.
func poser_sur(point: Vector3) -> void:
	est_pose = true
	var boite := boite_locale()
	global_position = Vector3(point.x, point.y - boite.position.y, point.z)
	Inventaire.poser_au_sol(donnees())


func donnees() -> Dictionary:
	return {
		"id": identifiant,
		"nom": nom_affiche,
		"type": type_objet,
		"main": main,
		"visuel": scene_visuel.resource_path if scene_visuel else "",
		"echelle": echelle,
		"echelle_main": echelle_main,
		"rotation": rotation_main,
		"decalage": decalage_main,
		"scene": get_tree().current_scene.scene_file_path,
		"position": global_position,
	}


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		joueur_proche = true
		Inventaire.afficher_texte("Press E to take " + nom_affiche)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		joueur_proche = false
		Inventaire.masquer_texte()


func _unhandled_input(event: InputEvent) -> void:
	if not joueur_proche or not event.is_action_pressed("interagir"):
		return
	if Inventaire.est_verrouille(identifiant):
		Inventaire.message("It’s no longer your responsibility to deal with it.", 2.0)
		return
	if Inventaire.ramasser(donnees()):
		Inventaire.masquer_texte()
		queue_free()
	else:
		var texte_main: String = "Your hands are occupied." if (main == "deux" or type_objet == "velo") else "Ta main " + main + " est déjà pleine."
		Inventaire.message(texte_main, 2.0)
