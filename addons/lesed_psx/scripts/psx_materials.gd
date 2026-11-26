## Swaps the materials of imported LESED models for the PSX shaders.
## Surfaces are matched by material name: "atlas", "atlas_glow" and "screen".
class_name PSXMaterials
extends RefCounted

const LIT := preload("res://addons/lesed_psx/shaders/psx_lit.gdshader")
const CRT := preload("res://addons/lesed_psx/shaders/crt_screen.gdshader")

static var _cache := {}
static var _screens: Array[ShaderMaterial] = []


## Shared material for an atlas texture (glow > 0 = emissive version).
static func atlas_material(atlas: Texture2D, glow: float = 0.0) -> ShaderMaterial:
	var key := "%s|%s" % [atlas.resource_path, glow]
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = LIT
	m.set_shader_parameter("albedo_texture", atlas)
	m.set_shader_parameter("emission_strength", glow)
	_cache[key] = m
	return m


## A CRT screen material playing one channel sheet.
static func screen_material(channel: Texture2D, fps: float = 8.0, offset: int = 0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = CRT
	m.set_shader_parameter("frames", channel)
	m.set_shader_parameter("fps", fps)
	m.set_shader_parameter("frame_offset", offset)
	_screens.append(m)
	return m


## Walks `root` and replaces materials by name. Returns the number of surfaces changed.
## Models with several screens (screen, screen_2...) get the same channel, each a few frames apart.
static func apply(root: Node, atlas: Texture2D, channel: Texture2D = null, glow: float = 1.6) -> int:
	var n := 0
	var screens := 0
	for mi in _meshes(root):
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var name := src.resource_name if src else ""
			if name.begins_with("atlas_glow"):
				mi.set_surface_override_material(i, atlas_material(atlas, glow)); n += 1
			elif name.begins_with("atlas"):
				mi.set_surface_override_material(i, atlas_material(atlas)); n += 1
			elif name.begins_with("screen") and channel:
				mi.set_surface_override_material(i, screen_material(channel, 8.0, screens * 3)); n += 1; screens += 1
	return n


## Sets a new channel on every screen surface under `root`.
static func set_channel(root: Node, channel: Texture2D, fps: float = 8.0) -> void:
	for mi in _meshes(root):
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			if src and src.resource_name.begins_with("screen"):
				mi.set_surface_override_material(i, screen_material(channel, fps))


static func _meshes(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if root is MeshInstance3D and root.mesh:
		out.append(root)
	for c in root.get_children():
		out.append_array(_meshes(c))
	return out


## Every shared PSX material made so far (atlas + glow versions).
static func atlas_materials() -> Array:
	return _cache.values()


## Turns the PS1 look on or off on all PSX materials (vertex snapping and texture warp).
static func set_psx(enabled: bool, snap := Vector2(320, 240)) -> void:
	for m in _cache.values():
		m.set_shader_parameter("snap_resolution", snap if enabled else Vector2.ZERO)
		m.set_shader_parameter("affine_strength", 1.0 if enabled else 0.0)
	for m in _screens:
		m.set_shader_parameter("snap_resolution", snap if enabled else Vector2.ZERO)


## Distance fog on all PSX materials.
static func set_fog(color: Color, start: float, end: float) -> void:
	for m in _cache.values():
		m.set_shader_parameter("fog_color", color)
		m.set_shader_parameter("fog_start", start)
		m.set_shader_parameter("fog_end", end)


## Freezes every screen at time t (seconds), or pass -1.0 to run with the engine clock again.
static func set_screen_time(t: float) -> void:
	for m in _screens:
		m.set_shader_parameter("time_override", t)
