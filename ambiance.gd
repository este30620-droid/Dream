extends DirectionalLight3D
## Ambiance de la scène : coucher de soleil tant que les corvées ne sont pas finies,
## nuit une fois qu'elles le sont. Règle la lumière, le ciel, le brouillard et le décor.

@export var env_node: WorldEnvironment
@export var duree_transition := 8.0
@export var forcer_nuit := false   # mode test : nuit forcée

@export_group("Coucher de soleil")
@export var couleur_jour := Color(1.0, 0.55, 0.3)
@export var energie_jour := 1.1
@export var angle_jour := -14.0
@export var ambiance_jour := Color(0.9, 0.55, 0.4)
@export var energie_ambiance_jour := 0.6
@export var ciel_haut_jour := Color(0.23, 0.2, 0.31)
@export var ciel_horizon_jour := Color(0.88, 0.5, 0.29)
@export var sol_jour := Color(0.16, 0.12, 0.09)
@export var brouillard_jour := Color(0.88, 0.5, 0.29)
@export var densite_brouillard_jour := 0.04


@export_group("Nuit")
@export var couleur_nuit := Color(0.35, 0.4, 0.65)
@export var energie_nuit := 0.08
@export var angle_nuit := -75.0
@export var ambiance_nuit := Color(0.12, 0.14, 0.22)
@export var energie_ambiance_nuit := 0.15
@export var ciel_haut_nuit := Color(0.02, 0.03, 0.06)
@export var ciel_horizon_nuit := Color(0.07, 0.08, 0.14)
@export var sol_nuit := Color(0.02, 0.02, 0.03)
@export var brouillard_nuit := Color(0.22, 0.24, 0.34)
@export var densite_brouillard_nuit := 0.24

var _tween: Tween
var _env: Environment
var _ciel: ProceduralSkyMaterial


func _ready() -> void:
	if env_node:
		# Copies locales : on ne modifie pas des ressources partagées
		env_node.environment = env_node.environment.duplicate()
		_env = env_node.environment
		_env.fog_enabled = true
		if _env.sky:
			_env.sky = _env.sky.duplicate()
			if _env.sky.sky_material is ProceduralSkyMaterial:
				_env.sky.sky_material = _env.sky.sky_material.duplicate()
				_ciel = _env.sky.sky_material
	appliquer(forcer_nuit or Quetes.toutes_faites(), false)
	Quetes.etape_validee.connect(_sur_etape_validee)


func _sur_etape_validee(_id: String) -> void:
	appliquer(Quetes.toutes_faites(), true)


## nuit = true : ambiance sombre. animer = false : changement immédiat (au chargement).
func appliquer(nuit: bool, animer: bool) -> void:
	var v := _valeurs(nuit)

	if _tween:
		_tween.kill()

	if not animer:
		light_color = v.couleur
		light_energy = v.energie
		rotation_degrees.x = v.angle
		if _env:
			_env.ambient_light_color = v.ambiance
			_env.ambient_light_energy = v.energie_amb
			_env.fog_light_color = v.brouillard
			_env.fog_density = v.densite
		if _ciel:
			_ciel.sky_top_color = v.ciel_haut
			_ciel.sky_horizon_color = v.ciel_horizon
			_ciel.ground_horizon_color = v.ciel_horizon
			_ciel.ground_bottom_color = v.sol
		return

	_tween = create_tween().set_parallel(true)
	_tween.tween_property(self, "light_color", v.couleur, duree_transition)
	_tween.tween_property(self, "light_energy", v.energie, duree_transition)
	_tween.tween_property(self, "rotation_degrees:x", v.angle, duree_transition)
	if _env:
		_tween.tween_property(_env, "ambient_light_color", v.ambiance, duree_transition)
		_tween.tween_property(_env, "ambient_light_energy", v.energie_amb, duree_transition)
		_tween.tween_property(_env, "fog_light_color", v.brouillard, duree_transition)
		_tween.tween_property(_env, "fog_density", v.densite, duree_transition)
	if _ciel:
		_tween.tween_property(_ciel, "sky_top_color", v.ciel_haut, duree_transition)
		_tween.tween_property(_ciel, "sky_horizon_color", v.ciel_horizon, duree_transition)
		_tween.tween_property(_ciel, "ground_horizon_color", v.ciel_horizon, duree_transition)
		_tween.tween_property(_ciel, "ground_bottom_color", v.sol, duree_transition)


## Regroupe les valeurs d'une ambiance (jour ou nuit).
func _valeurs(nuit: bool) -> Dictionary:
	return {
		"couleur": couleur_nuit if nuit else couleur_jour,
		"energie": energie_nuit if nuit else energie_jour,
		"angle": angle_nuit if nuit else angle_jour,
		"ambiance": ambiance_nuit if nuit else ambiance_jour,
		"energie_amb": energie_ambiance_nuit if nuit else energie_ambiance_jour,
		"ciel_haut": ciel_haut_nuit if nuit else ciel_haut_jour,
		"ciel_horizon": ciel_horizon_nuit if nuit else ciel_horizon_jour,
		"sol": sol_nuit if nuit else sol_jour,
		"brouillard": brouillard_nuit if nuit else brouillard_jour,
		"densite": densite_brouillard_nuit if nuit else densite_brouillard_jour,
	}
