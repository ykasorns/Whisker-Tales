class_name Btn
extends Button
## A padded felt button that really goes down when pressed.

const PAD := 24.0
var bg := ColorRect.new()
var mat := ShaderMaterial.new()
var face := MarginContainer.new()
var box: BoxContainer
var label: Label
var image: TextureRect
var color := Kit.CORAL
var down := 0.0
var down_v := 0.0
var sound := "tap"


static func make(words: String, icon_ := "", color_ := Kit.CORAL, min_ := Vector2(0, 132), font_size := 48, upright := false) -> Btn:
	var b := Btn.new()
	b.color = color_
	b.custom_minimum_size = min_
	b.box = VBoxContainer.new() if upright else HBoxContainer.new()
	b.box.alignment = BoxContainer.ALIGNMENT_CENTER
	b.box.add_theme_constant_override("separation", 0 if upright else 18)
	b.box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.face.add_child(b.box)
	if upright:
		b.face.add_theme_constant_override("margin_bottom", 14)
	if icon_ != "":
		b.image = Kit.pic(Kit.icon(icon_), min_.y * (0.54 if upright else 0.6))
		b.box.add_child(b.image)
	if words != "":
		b.label = Kit.text(words, font_size, Kit.INK if color_.get_luminance() > 0.55 else Color("#FFF8E8"))
		b.box.add_child(b.label)
	return b


func _init() -> void:
	for s in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(s, StyleBoxEmpty.new())
	mat.shader = preload("res://shaders/linen.gdshader")
	mat.set_shader_parameter("pad", PAD)
	mat.set_shader_parameter("inset", 13.0)
	mat.set_shader_parameter("shade", 0.2)
	bg.material = mat
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_theme_constant_override("margin_left", 30)
	face.add_theme_constant_override("margin_right", 30)
	focus_mode = Control.FOCUS_NONE
	add_child(bg)
	add_child(face)


func _ready() -> void:
	paint(color)
	button_down.connect(func() -> void:
		Sound.play(sound)
		Sound.buzz(8))
	face.minimum_size_changed.connect(_fit)
	resized.connect(_lay)
	_fit()


func _fit() -> void:
	var m := face.get_combined_minimum_size()
	if m.x > custom_minimum_size.x:
		custom_minimum_size.x = m.x
	_lay()


func paint(c: Color) -> void:
	color = c
	var on := not disabled
	mat.set_shader_parameter("cloth", c if on else Kit.GREY)
	mat.set_shader_parameter("stitch", Color(1, 0.97, 0.88, 0.75) if c.get_luminance() < 0.55 or not on else Color("#D98A6C"))


func words(s: String) -> void:
	if label:
		label.text = s


func _lay() -> void:
	var lip := lerpf(14.0, 4.0, clampf(down, 0.0, 1.0))
	var dy := 10.0 * clampf(down, -0.3, 1.0)
	bg.position = Vector2(-PAD, -PAD + dy)
	bg.size = size + Vector2(PAD * 2.0, PAD * 2.0 - dy)
	mat.set_shader_parameter("box", Vector2(size.x, size.y - dy))
	mat.set_shader_parameter("lip", lip)
	mat.set_shader_parameter("radius", minf(46.0, size.y * 0.42))
	face.position = Vector2(0, dy - 3.0)
	face.size = Vector2(size.x, size.y - 8.0)


func _process(dt: float) -> void:
	var want := 1.0 if button_pressed or is_pressed() else 0.0
	if absf(want - down) < 0.002 and absf(down_v) < 0.02:
		return
	down_v += ((want - down) * 900.0 - down_v * 34.0) * minf(dt, 0.02)
	down += down_v * minf(dt, 0.02)
	_lay()
