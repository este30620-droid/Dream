extends Node3D
## Sème de l'herbe au hasard sur le sol, dans une zone rectangulaire.

@export var scene_herbe: PackedScene
@export var taille_zone := Vector2(30.0, 30.0)   # largeur et profondeur, en mètres
@export var nombre := 400
@export var echelle_min := 0.8
@export var echelle_max := 1.2
@export var graine := 42                          # même graine = même répartition


func _ready() -> void:
	if scene_herbe == null:
		push_warning("semeur_herbe : scene_herbe non assignée")
		return
	seed(graine)
	call_deferred("_semer")


func _semer() -> void:
	var espace := get_world_3d().direct_space_state
	for i in nombre:
		var x := randf_range(-taille_zone.x / 2.0, taille_zone.x / 2.0)
		var z := randf_range(-taille_zone.y / 2.0, taille_zone.y / 2.0)
		var depart := global_position + Vector3(x,1.0, z)
		var fin := global_position + Vector3(x, -1.0, z)
		var requete := PhysicsRayQueryParameters3D.create(depart, fin)
		var hit := espace.intersect_ray(requete)
		if hit.is_empty():
			continue
		# Seules les surfaces quasi horizontales (sol) sont gardées
		if hit["normal"].y < 0.9:
			continue
		var brin := scene_herbe.instantiate() as Node3D
		add_child(brin)
		brin.global_position = hit["position"]
		brin.rotation.y = randf() * TAU
		brin.scale = Vector3.ONE * randf_range(echelle_min, echelle_max)
