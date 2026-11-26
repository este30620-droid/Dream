extends CharacterBody3D
## Joueur : il lit l'état de l'Inventaire et l'affiche. Il ne décide jamais seul.

@onready var head: Node3D = $head
@onready var bras: SpringArm3D = $head/SpringArm3D
@onready var camera: Camera3D = $head/SpringArm3D/Camera3D
@onready var raycast: RayCast3D = $head/RayCast3D
@onready var faisceau = $head/SpringArm3D/Camera3D/MainDroite/Faisceau
@onready var mains := {
	"droite": $head/SpringArm3D/Camera3D/MainDroite,
	"gauche": $head/SpringArm3D/Camera3D/MainGauche,
}

@export var mouse_sensitivity := 0.8
@export var walking_speed := 3.0
@export var sprint_speed := 5.0
@export var crouching_speed := 2.0
@export var Jump_Velocity := 4.0
@export var hauteur_velo := 0.35
@export var limite_haut_pied := 89.0
@export var limite_bas_pied := 89.0
@export var limite_haut_velo := 20.0
@export var limite_bas_velo := 35.0
@export var limite_lacet_velo := 70.0
@export var vitesse_velo := 8.0
@export var acceleration_velo := 1.5
@export var freinage_velo := 7.0
@export var vitesse_rotation_velo := 0.8
@export var adherence_velo := 68.0
@export_range(0.0, 1.0) var virage_min_arret := 0.50

var vitesse_avant := 0.0
var lacet_regard := 0.0
var canMove := true
var IsCrouching := false
var temps_marche := 0.0
var position_camera_repos: Vector3
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var guidon: Node3D

## Lu depuis l'inventaire : le vélo occupe les deux mains.
var sur_velo: bool:
	get:
		return Inventaire.possede_type("velo")

func _enter_tree() -> void:
	add_to_group("player")
	
func _ready() -> void:
	guidon = Node3D.new()
	guidon.name = "Guidon"
	add_child(guidon)

	add_to_group("player")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	position_camera_repos = camera.position
	Inventaire.inventaire_changee.connect(_maj_affichage)
	_maj_affichage()
	_reconstruire_objets.call_deferred()
	bras.rotation_order = EULER_ORDER_YXZ


func _reconstruire_objets() -> void:
	Inventaire.reconstruire_objets(get_parent())


func SetCanMove(input: bool) -> void:
	canMove = input


## Tout l'affichage passe par ici : lampe, mains, guidon.
func _maj_affichage() -> void:
	faisceau.allumer(Inventaire.possede_lampe() and Inventaire.lampe_allumee)
	_maj_mains()
	var velo: Dictionary = Inventaire.en_main["droite"] if sur_velo else {}
	_maj_guidon(velo)


## Affiche dans chaque main le modèle de l'objet tenu. Le vélo passe par _maj_guidon.
func _maj_mains() -> void:
	for nom in mains:
		var conteneur: Node3D = mains[nom]
		for enfant in conteneur.get_children():
			if enfant.name == "Objet":
				conteneur.remove_child(enfant)
				enfant.queue_free()
		var data: Dictionary = Inventaire.en_main[nom]
		if data.is_empty() or data.get("type", "") == "velo" or data.get("visuel", "") == "":
			continue
		var affiche: bool = data.get("main", "") == nom or (data.get("main", "") == "deux" and nom == "droite")
		if not affiche:
			continue
		var support := Node3D.new()
		support.name = "Objet"
		support.scale = Vector3.ONE * data["echelle_main"]
		support.rotation = data["rotation"]
		support.position = data["decalage"]
		conteneur.add_child(support)
		support.add_child(load(data["visuel"]).instantiate())


## Le guidon est rattaché au corps : il ne bouge pas avec le regard.
func _maj_guidon(data: Dictionary) -> void:
	for enfant in guidon.get_children():
		enfant.queue_free()
	if data.is_empty() or data.get("visuel", "") == "":
		guidon.visible = false
		return
	guidon.visible = true
	var support := Node3D.new()
	support.scale = Vector3.ONE * data["echelle_main"]
	support.rotation = data["rotation"]
	support.position = data["decalage"]
	guidon.add_child(support)
	support.add_child(load(data["visuel"]).instantiate())


func _tenter_lacher() -> void:
	var main := "droite" if not Inventaire.en_main["droite"].is_empty() else "gauche"
	if Inventaire.en_main[main].is_empty():
		return
	if not Inventaire.peut_lacher(main):
		Inventaire.message("You can't let your bike here", 2.0)
		return
	var data: Dictionary = Inventaire.lacher(main)
	var pickup = Inventaire.creer_pickup(data, get_parent())
	pickup.poser_sur(_point_au_sol())


## Surface sous le point devant le joueur (sol, lit, table...).
func _point_au_sol() -> Vector3:
	var origine: Vector3 = head.global_position + -global_transform.basis.z * 0.8
	var requete := PhysicsRayQueryParameters3D.create(origine, origine + Vector3.DOWN * 4.0)
	requete.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(requete)
	if hit:
		return hit["position"]
	return origine + Vector3.DOWN * 1.5


func Set_Curent_speed() -> float:
	if IsCrouching:
		return crouching_speed
	if Input.is_action_pressed("sprint"):
		return sprint_speed
	return walking_speed


func canjump() -> bool:
	if sur_velo or IsCrouching:
		return false
	if not Input.is_action_just_pressed("Jump"):
		return false
	return is_on_floor()


## Souris : à pied, elle tourne le corps. Sur le vélo, elle ne fait que regarder
## autour (la tête), sans tourner le vélo.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if sur_velo:
			var limite := deg_to_rad(limite_lacet_velo)
			lacet_regard = clampf(lacet_regard + deg_to_rad(-event.relative.x * mouse_sensitivity * 0.5), -limite, limite)
		else:
			rotate_y(deg_to_rad(-event.relative.x * mouse_sensitivity))
		var haut := limite_haut_velo if sur_velo else limite_haut_pied
		var bas := limite_bas_velo if sur_velo else limite_bas_pied
		var pitch := bras.rotation.x + deg_to_rad(-event.relative.y * mouse_sensitivity)
		bras.rotation.x = clampf(pitch, deg_to_rad(-bas), deg_to_rad(haut))
		
func _physics_process(delta: float) -> void:
	# Sur le vélo, le regard gauche-droite tourne la tête (lacet seul, sans roulis).
	# À pied, il revient à zéro : c'est le corps qui tourne avec la souris.
	if sur_velo:
		head.rotation.y = lacet_regard
	else:
		lacet_regard = lerpf(lacet_regard, 0.0, delta * 6.0)
		head.rotation.y = 0.0
		
	if not is_on_floor():
		velocity.y -= gravity * delta

	if canMove == false:
		return

	if Input.is_action_just_pressed("Action"):
		if raycast.is_colliding() and raycast.get_collider().is_in_group("box"):
			raycast.get_collider().Action()

	if Input.is_action_just_pressed("Crouching") and not sur_velo:
		IsCrouching = !IsCrouching

	if canjump():
		velocity.y = Jump_Velocity

	var input_dir := Input.get_vector("Left", "Right", "Up", "Down")
	if sur_velo:
		_deplacement_velo(input_dir, delta)
		if vitesse_avant < 0.05:
			velocity.x = 0.0
			velocity.z = 0.0
	else:
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		_deplacement_pied(direction)

	# Choc à vélo : on s'arrête net, sauf si la collision est vers le bas (sol, pente)
	if sur_velo and get_slide_collision_count() > 0:
		for i in get_slide_collision_count():
			var normale := get_slide_collision(i).get_normal()
			if normale.y < 0.5 and vitesse_avant > 1.0:
				vitesse_avant = vitesse_avant * 0.2
				global_position += normale * 0.05
				break

	move_and_slide()
	_balancement(delta)
	
## Le vélo avance dans la direction où il pointe. Gauche-droite tourne le vélo,
## Haut pousse, Bas freine. Il tourne un peu même à l'arrêt.
func _deplacement_velo(input_dir: Vector2, delta: float) -> void:
	var ratio := clampf(vitesse_avant / vitesse_velo, 0.0, 1.0)
	var facteur := virage_min_arret + (1.0 - virage_min_arret) * ratio
	rotation.y += -input_dir.x * vitesse_rotation_velo * facteur * delta

	if input_dir.y < -0.1:
		vitesse_avant = move_toward(vitesse_avant, vitesse_velo, acceleration_velo * delta)
	elif input_dir.y > 0.1:
		vitesse_avant = move_toward(vitesse_avant, 0.0, freinage_velo * 2.0 * delta)
	else:
		vitesse_avant = move_toward(vitesse_avant, 0.0, freinage_velo * 0.5 * delta)

	var avant := -transform.basis.z
	var cible := avant * vitesse_avant
	velocity.x = lerpf(velocity.x, cible.x, delta * adherence_velo)
	velocity.z = lerpf(velocity.z, cible.z, delta * adherence_velo)


## À pied : comportement d'origine.
func _deplacement_pied(direction: Vector3) -> void:
	vitesse_avant = 0.0
	var vitesse := Set_Curent_speed()
	if direction:
		velocity.x = direction.x * vitesse
		velocity.z = direction.z * vitesse
	else:
		velocity.x = move_toward(velocity.x, 0, vitesse)
		velocity.z = move_toward(velocity.z, 0, vitesse)


func _balancement(delta: float) -> void:
	var vitesse_horizontale := Vector2(velocity.x, velocity.z).length()
	var cible := Vector3.ZERO
	if is_on_floor() and vitesse_horizontale > 0.5 and not sur_velo:
		temps_marche += delta * vitesse_horizontale * 1.5
		cible = Vector3(cos(temps_marche) * 0.02, sin(temps_marche * 2.5) * 0.04, 0.0)
	head.position = head.position.lerp(cible, delta * 6.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if event.is_action_pressed("flashlight"):
		Inventaire.basculer_lampe()

	if event.is_action_pressed("Lacher"):
		_tenter_lacher()
