extends Node
## Étapes de la soirée, conservées entre les scènes.

signal etape_validee(id: String)

var etapes := {
	"linge_pose": false,
	"poubelles_sorties": false,
}


func valider(id: String) -> void:
	if not etapes.has(id):
		push_error("Quetes.valider : étape inconnue '" + id + "'")
		return
	if etapes[id]:
		return
	etapes[id] = true
	etape_validee.emit(id)


func toutes_faites() -> bool:
	for fait in etapes.values():
		if not fait:
			return false
	return true
