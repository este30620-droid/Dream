extends Light3D

@export var energie_max := 2.0
@export var clignotements_min := 2
@export var clignotements_max := 6
@export var duree_flash_min := 0.09
@export var duree_flash_max := 0.20
@export var pause_min := 8.0
@export var pause_max := 25.0

var energie_base: float

func _ready() -> void:
	energie_base = light_energy
	_boucle_clignotement.call_deferred()

func _boucle_clignotement() -> void:
	while true:
		var nombre := randi_range(clignotements_min, clignotements_max)
		for i in nombre:
			visible = not visible
			light_energy = energie_max * randf_range(0.5, 6.0) if visible else 0.0
			await get_tree().create_timer(randf_range(duree_flash_min, duree_flash_max)).timeout
		visible = true
		light_energy = energie_base
		await get_tree().create_timer(randf_range(pause_min, pause_max)).timeout
