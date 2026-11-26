## Low-resolution PS1 view: a SubViewportContainer that renders its SubViewport at 1/pixel_scale size and
## shows it with the PSX post shader (15-bit colour + ordered dither, optional scanlines).
## Put your 3D scene (camera included) inside the SubViewport child.
@tool
extends SubViewportContainer
const POST := preload("res://addons/lesed_psx/shaders/psx_post.gdshader")

## 3 at 960x540 gives 320x180, 2 at 640x480 gives 320x240.
@export_range(1, 8) var pixel_scale := 3:
	set(v):
		pixel_scale = v
		stretch_shrink = v
		_sync()
## 32 = PS1 15-bit colour. Lower = more banding.
@export_range(2.0, 256.0) var color_levels := 32.0:
	set(v):
		color_levels = v
		_sync()
@export_range(0.0, 2.0) var dither := 1.0:
	set(v):
		dither = v
		_sync()
@export_range(0.0, 1.0) var scanlines := 0.0:
	set(v):
		scanlines = v
		_sync()


func _ready() -> void:
	stretch = true
	stretch_shrink = pixel_scale
	if not material:
		material = ShaderMaterial.new()
		material.shader = POST
	resized.connect(_sync)
	_sync()


func _sync() -> void:
	if not material is ShaderMaterial:
		return
	material.set_shader_parameter("color_levels", color_levels)
	material.set_shader_parameter("dither_strength", dither)
	material.set_shader_parameter("scanlines", scanlines)
	material.set_shader_parameter("resolution", (size / float(max(pixel_scale, 1))).floor())


func _on_porte_entree_maison_body_entered(body: Node3D) -> void:
	pass # Replace with function body.
