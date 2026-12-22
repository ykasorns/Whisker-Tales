class_name Screen
extends Control
## Base of everything that opens over the world: a dim cloth and a centred column.

var main: Node
var shade := ColorRect.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.color = Color(0.2, 0.12, 0.08, 0.0)
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)
	build()


func build() -> void:
	pass


func dim(a := 0.45) -> void:
	create_tween().tween_property(shade, "color:a", a, 0.25)


## A column in the middle, never wider than a phone.
func column(down := 0.0) -> CenterContainer:
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.offset_top = down
	add_child(c)
	return c


func deal(nodes: Array, step := 0.07) -> void:
	for n: Control in nodes:
		n.modulate.a = 0.0
	await get_tree().process_frame
	await get_tree().process_frame
	if is_inside_tree():
		Kit.deal(nodes, step)
