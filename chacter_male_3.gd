extends Node3D

@export_range(-90.0, 90.0) var decalage_lacet_degres: float = 0.0
@export_range(0.0, 90.0) var tangage_max_degres: float = 50.0
@export var label_invite: Label
@export var label_dialogue: Label
@export var squelette: Skeleton3D
@export var nom_os_tete: String = "mixamorig_Head"
@export var repliques: Array[String] = [
	"Your cousin is not here.",
	"Put your bike here, you can't take this trail with it.",
	"...",
	"...",
	"...",
	"Wake up"
]

var en_dialogue := false
var joueur: Node3D = null
var joueur_proche := false
var index_replique := 0
var id_tete := -1
var pose_repos: Quaternion

func _ready() -> void:
	if label_invite:
		label_invite.hide()
	if label_dialogue:
		label_dialogue.hide()
		
	if squelette:
		id_tete = squelette.find_bone(nom_os_tete)
		if id_tete == -1:
			push_warning("Os introuvable : " + nom_os_tete)
		else:
			pose_repos = squelette.get_bone_rest(id_tete).basis.get_rotation_quaternion()
	$Area3D.body_entered.connect(_on_body_entered)
	$Area3D.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		joueur = body
		joueur_proche = true
		if label_invite:
			label_invite.text = "Press E to talk to £%?4°ù*"
			label_invite.show()
			

func _on_body_exited(body: Node3D) -> void:
	if body == joueur:
		joueur = null
		joueur_proche = false
		if label_invite:
			label_invite.hide()
		if label_dialogue:
			label_dialogue.hide()
			
func _process(delta: float) -> void:
	if squelette == null or id_tete == -1:
		return

	var rot_actuelle := squelette.get_bone_pose_rotation(id_tete)
	var rot_cible := pose_repos  # sans joueur : pose initiale

	if joueur != null:
		var tete_monde := squelette.global_transform * squelette.get_bone_global_pose(id_tete).origin
		var dir_monde := joueur.global_position - tete_monde
		var dir_squelette := squelette.global_transform.basis.inverse() * dir_monde

		# Lacet : gauche-droite
		var horizontal := Vector3(dir_squelette.x, 0.0, dir_squelette.z)
		var lacet := atan2(horizontal.x, horizontal.z) + deg_to_rad(decalage_lacet_degres)

		# Tangage : haut-bas
		var tangage := atan2(dir_squelette.y, horizontal.length()) * deg_to_rad(tangage_max_degres) / (PI / 2.0)

		var repos_global := squelette.get_bone_global_rest(id_tete).basis.get_rotation_quaternion()
		var globale_voulue := Quaternion(Vector3.UP, lacet) * Quaternion(Vector3.RIGHT, tangage) * repos_global

		var parent_id := squelette.get_bone_parent(id_tete)
		var rot_parent := Quaternion()
		if parent_id != -1:
			rot_parent = squelette.get_bone_global_pose(parent_id).basis.get_rotation_quaternion()
		rot_cible = rot_parent.inverse() * globale_voulue

	squelette.set_bone_pose_rotation(id_tete, rot_actuelle.slerp(rot_cible, delta * 4.0))

func _unhandled_input(event: InputEvent) -> void:
	if joueur_proche and not en_dialogue and event.is_action_pressed("interagir"):
		parler()

func parler() -> void:
	if repliques.is_empty() or not label_dialogue:
		return
	en_dialogue = true  # un dialogue commence
	if label_invite:
		label_invite.hide()
	label_dialogue.text = repliques[index_replique]
	label_dialogue.show()
	index_replique = (index_replique + 1) % repliques.size()
	await get_tree().create_timer(2.0).timeout
	fin_dialogue()

func fin_dialogue() -> void:
	en_dialogue = false  # le dialogue est terminé
	if label_dialogue:
		label_dialogue.hide()
	if joueur_proche and label_invite:
		label_invite.show()
