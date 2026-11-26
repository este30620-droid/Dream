extends Area3D
## Message près de la barrière, selon ce qui manque pour passer.

var _joueur_pres := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	Inventaire.inventaire_changee.connect(_rafraichir)
	Quetes.etape_validee.connect(_rafraichir)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_joueur_pres = true
		_rafraichir()


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_joueur_pres = false
		Inventaire.masquer_texte()


func _rafraichir(_arg: Variant = null) -> void:
	if not _joueur_pres:
		return
	if Inventaire.peut_franchir_foret():
		Inventaire.masquer_texte()
	else:
		Inventaire.afficher_texte(_texte_blocage())


func _texte_blocage() -> String:
	if not Quetes.toutes_faites():
		return "You still have chores to finish."
	return "You will get there faster by bike."
