extends SpotLight3D

@export var energie_max := 2.0
@export var clignotements_min := 3
@export var clignotements_max := 6
@export var duree_flash_min := 0.09
@export var duree_flash_max := 0.20
@export var pause_min := 3.0
@export var pause_max := 10.0
@export_range(0.0, 1.0) var chance_clignotement := 0.9

var energie_base: float
var actif := false

func _ready() -> void:
	energie_base = light_energy
	allumer(false)
	_boucle_clignotement.call_deferred()

func allumer(valeur: bool) -> void:
	actif = valeur
	visible = valeur
	light_energy = energie_base

func _boucle_clignotement() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(pause_min, pause_max)).timeout
		if not is_inside_tree():
			break
		if not actif or randf() > chance_clignotement:
			continue
		var nombre := randi_range(clignotements_min, clignotements_max)
		for i in nombre:
			if not actif or not is_inside_tree():
				break
			light_energy = energie_max * randf_range(0.3, 1.0) if i % 2 == 0 else 0.0
			await get_tree().create_timer(randf_range(duree_flash_min, duree_flash_max)).timeout
		if is_inside_tree():
			light_energy = energie_base
