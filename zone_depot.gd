extends Area3D
## Valide une étape quand le bon objet est posé dans cette zone.

@export var identifiant_attendu := "laundry"
@export_enum("linge_pose", "poubelles_sorties") var etape := "linge_pose"
@export var message_ok := "The laundry is done."

var fait := false


func _ready() -> void:
	fait = Quetes.etapes.get(etape, false)
	Inventaire.objets_au_sol_changes.connect(_verifier)
	_verifier()


func _verifier() -> void:
	if fait:
		return
	var scene_actuelle := get_tree().current_scene.scene_file_path
	for data in Inventaire.objets_au_sol.values():
		if data["id"] != identifiant_attendu or data["scene"] != scene_actuelle:
			continue
		if _contient(data["position"]):
			fait = true
			Quetes.valider(etape)
			Inventaire.verrouiller(identifiant_attendu)
			Inventaire.message(message_ok, 2.0)
			return


## Vrai si le point est dans la boîte de la CollisionShape3D directe de la zone.
func _contient(point: Vector3) -> bool:
	var forme := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if forme == null or not (forme.shape is BoxShape3D):
		push_warning("zone_depot " + name + " : CollisionShape3D sans BoxShape3D")
		return false
	var local := to_local(point) - forme.position
	var demi := (forme.shape as BoxShape3D).size / 2.0
	return absf(local.x) <= demi.x and absf(local.y) <= demi.y and absf(local.z) <= demi.z
