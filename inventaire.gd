extends Node
## Autoload "Inventaire" : seule source de vérité de l'état du joueur.
## Ni le joueur, ni la barrière, ni les pickups ne décident : ils lisent cet état.

signal inventaire_changee
signal objets_au_sol_changes

const PICKUP_SCENE := "res://pickup.tscn"

## Objets tenus, par main. {} = main libre. Le vélo occupe les deux mains.
var en_main := {"droite": {}, "gauche": {}}
## Lampe rangée pendant que le vélo est tenu.
var lampe_rangee := {}
## Lampe allumée ou non. Gardé tel quel quand on prend ou pose des objets.
var lampe_allumee := false
## Vrai une fois la forêt atteinte : on peut alors descendre du vélo.
var velo_lachable := false

var objets_ramasses: Array[String] = []
var objets_au_sol := {}
var objets_verrouilles: Array[String] = []
var porte_arriere_ouverte := false

var message_en_cours := false
var _message_id := 0

## Compatibilité avec la porte arrière.
var cle_obtenue: bool:
	get:
		return possede("back door key")


# --- Lecture de l'état ---

func possede(id: String) -> bool:
	for data in en_main.values():
		if data.get("id", "") == id:
			return true
	return false


func possede_type(type: String) -> bool:
	for data in en_main.values():
		if data.get("type", "") == type:
			return true
	return false


## Vrai si la lampe est en main OU rangée sur le vélo.
func possede_lampe() -> bool:
	return possede_type("lampe") or not lampe_rangee.is_empty()


func est_indisponible(id: String) -> bool:
	return objets_ramasses.has(id) or objets_au_sol.has(id)


func verrouiller(id: String) -> void:
	if not objets_verrouilles.has(id):
		objets_verrouilles.append(id)


func est_verrouille(id: String) -> bool:
	return objets_verrouilles.has(id)


## La forêt ne s'ouvre que si les corvées sont faites ET que le vélo est tenu.
func peut_franchir_foret() -> bool:
	return Quetes.toutes_faites() and possede_type("velo")


## Une main peut être lâchée sauf le vélo, tant que la forêt n'est pas atteinte.
func peut_lacher(main: String) -> bool:
	var data: Dictionary = en_main[main]
	if data.is_empty():
		return false
	if data["type"] == "velo":
		return velo_lachable
	return true


# --- Mains ---

## Met l'objet en main. "deux" occupe les deux mains.
## Pour le vélo, une lampe tenue est rangée au lieu de bloquer.
func ramasser(data: Dictionary) -> bool:
	var est_velo: bool = data["type"] == "velo"
	var mains_a_prendre: Array = ["droite", "gauche"] if data["main"] == "deux" else [data["main"]]
	for m in mains_a_prendre:
		var occupant: Dictionary = en_main[m]
		var lampe_a_ranger: bool = est_velo and occupant.get("type", "") == "lampe"
		if not occupant.is_empty() and not lampe_a_ranger:
			return false
	for m in mains_a_prendre:
		var occupant: Dictionary = en_main[m]
		if occupant.get("type", "") == "lampe":
			lampe_rangee = occupant
		en_main[m] = data
	var id: String = data["id"]
	if not objets_ramasses.has(id):
		objets_ramasses.append(id)
	objets_au_sol.erase(id)
	objets_au_sol_changes.emit()
	inventaire_changee.emit()
	return true


## Libère la main donnée (et l'autre si l'objet est à deux mains).
## Retourne les données de l'objet, ou {} si le lâcher est refusé.
func lacher(main: String) -> Dictionary:
	if not peut_lacher(main):
		return {}
	var data: Dictionary = en_main[main]
	for m in en_main.keys():
		if en_main[m].get("id", "") == data["id"]:
			en_main[m] = {}
	objets_ramasses.erase(data["id"])
	if data["type"] == "lampe":
		lampe_allumee = false
	if data["type"] == "velo" and not lampe_rangee.is_empty():
		en_main["droite"] = lampe_rangee
		lampe_rangee = {}
	inventaire_changee.emit()
	return data


## Consomme l'objet : il ne réapparaîtra pas.
func utiliser(id: String) -> void:
	for main in en_main.keys():
		if en_main[main].get("id", "") == id:
			en_main[main] = {}
			inventaire_changee.emit()
			return


func utiliser_cle() -> void:
	utiliser("back door key")


func ouvrir_porte_arriere() -> void:
	porte_arriere_ouverte = true


func basculer_lampe() -> void:
	if possede_lampe():
		lampe_allumee = not lampe_allumee
		inventaire_changee.emit()


# --- Objets posés au sol ---

func poser_au_sol(data: Dictionary) -> void:
	objets_au_sol[data["id"]] = data
	objets_au_sol_changes.emit()


func retirer_du_sol(id: String) -> void:
	objets_au_sol.erase(id)
	objets_au_sol_changes.emit()


## Crée une instance de pickup.tscn configurée avec les données données.
func creer_pickup(data: Dictionary, parent: Node):
	var pickup = load(PICKUP_SCENE).instantiate()
	pickup.identifiant = data["id"]
	pickup.nom_affiche = data.get("nom", "objet")
	pickup.type_objet = data["type"]
	pickup.main = data["main"]
	pickup.echelle = data["echelle"]
	pickup.echelle_main = data["echelle_main"]
	pickup.rotation_main = data["rotation"]
	pickup.decalage_main = data["decalage"]
	if data["visuel"] != "":
		pickup.scene_visuel = load(data["visuel"])
	pickup.est_pose = true
	parent.add_child(pickup)
	return pickup


## Recrée au bon endroit les objets posés dans la scène courante.
func reconstruire_objets(monde: Node) -> void:
	var scene := get_tree().current_scene.scene_file_path
	for id in objets_au_sol.keys():
		var data: Dictionary = objets_au_sol[id]
		if data["scene"] != scene:
			continue
		var pickup = creer_pickup(data, monde)
		pickup.global_position = data["position"]


# --- Affichage des invites et messages ---

func _label_interaction() -> Label:
	return get_tree().get_first_node_in_group("label_interaction") as Label


## Invite permanente. Ignorée pendant un message temporaire.
func afficher_texte(texte: String) -> void:
	if message_en_cours:
		return
	var label := _label_interaction()
	if label:
		label.text = texte
		label.show()


func masquer_texte() -> void:
	if message_en_cours:
		return
	var label := _label_interaction()
	if label:
		label.hide()


## Message temporaire, prioritaire sur les invites pendant sa durée.
func message(texte: String, duree := 2.0) -> void:
	var label := _label_interaction()
	if label == null:
		return
	_message_id += 1
	var mon_id := _message_id
	message_en_cours = true
	label.text = texte
	label.show()
	await get_tree().create_timer(duree).timeout
	if mon_id == _message_id:
		message_en_cours = false
		if is_instance_valid(label):
			label.hide()
