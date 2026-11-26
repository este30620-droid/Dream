extends Node3D
## Le lampadaire entier tourne vers le joueur tant qu'il est dans la zone, puis revient.

@export var vitesse_suivi := 3.0      # vitesse de rotation vers le joueur
@export var vitesse_retour := 2.0     # vitesse de retour à la position initiale
@export var decalage_angle := PI/2    # en radians, si le modèle est tourné de travers

var _joueur: Node3D = null
var _angle_repos := 0.0


func _ready() -> void:
	_angle_repos = rotation.y
	$Zone.body_entered.connect(_on_body_entered)
	$Zone.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_joueur = body


func _on_body_exited(body: Node3D) -> void:
	if body == _joueur:
		_joueur = null


func _process(delta: float) -> void:
	if _joueur:
		var local := to_local(_joueur.global_position)
		var cible := atan2(local.x, local.z) + decalage_angle
		rotation.y = lerp_angle(rotation.y, cible, delta * vitesse_suivi)
	else:
		rotation.y = lerp_angle(rotation.y, _angle_repos, delta * vitesse_retour)
