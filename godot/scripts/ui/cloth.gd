class_name Cloth
extends MarginContainer
## A linen card. Children sit inside its margins.

const PAD := 30.0
var bg := ColorRect.new()
var mat := ShaderMaterial.new()


func _init(color := Kit.LINEN, stitch := Color("#D98A6C"), radius := 48.0, margin := 40) -> void:
	mat.shader = preload("res://shaders/linen.gdshader")
	mat.set_shader_parameter("cloth", color)
	mat.set_shader_parameter("stitch", stitch)
	mat.set_shader_parameter("radius", radius)
	mat.set_shader_parameter("pad", PAD)
	bg.material = mat
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.top_level = false
	bg.show_behind_parent = true
	for s in ["left", "right", "top", "bottom"]:
		add_theme_constant_override("margin_" + s, margin)
	add_child(bg, false, Node.INTERNAL_MODE_FRONT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		bg.position = Vector2(-PAD, -PAD)
		bg.size = size + Vector2(PAD, PAD) * 2.0
		mat.set_shader_parameter("box", size)
