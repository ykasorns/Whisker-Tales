class_name Kit
## The parts every screen is sewn from.

const INK := Color("#4B342A")
const SOFT := Color("#8A6E5C")
const LINEN := Color("#FBF1DC")
const CORAL := Color("#EC6A54")
const TEAL := Color("#3FA79E")
const SUN := Color("#F4BC45")
const GREY := Color("#CDBFA9")

static var bold: Font
static var icons := {}


static func font() -> Font:
	if bold == null:
		bold = load("res://assets/fonts/Mali-Bold.ttf")
	return bold


static func icon(id: String) -> Texture2D:
	if not icons.has(id):
		icons[id] = load("res://assets/icons/%s.png" % id)
	return icons[id]


static func gear_icon(slot: String, r: int) -> Texture2D:
	return icon(Balance.HATS[r] if slot == "hat" else "%s_%d" % [slot, r])


static func text(s: String, size := 40, col := INK, center := true) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("line_spacing", -int(size * 0.12))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func wrap(s: String, size := 34, col := SOFT, center := true) -> Label:
	var l := text(s, size, col, center)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## White words with a dark edge, for over the 3D world.
static func outlined(s: String, size := 44) -> Label:
	var l := text(s, size, Color("#FFF8E8"))
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", int(size * 0.32))
	return l


static func pic(tex: Texture2D, size := 120.0) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(size, size)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return t


## A soft five-pointed star, drawn on any canvas item.
static func star(on: CanvasItem, at: Vector2, r: float, col: Color, edge := INK) -> void:
	var p := PackedVector2Array()
	for i in 10:
		p.append(at + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * r * (1.0 if i % 2 == 0 else 0.52))
	if edge.a > 0.0:
		var q := p.duplicate()
		q.append(p[0])
		q.append(p[1])
		on.draw_polyline(q, edge, r * 0.42, true)
	on.draw_colored_polygon(p, col)
	var c := p.duplicate()
	c.append(p[0])
	c.append(p[1])
	on.draw_polyline(c, col, r * 0.16, true)


static func gap(h := 20.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(h, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func row(kids: Array, sep := 18) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k: Node in kids:
		h.add_child(k)
	return h


static func col(kids: Array, sep := 14) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k: Node in kids:
		v.add_child(k)
	return v


## Things come in one after another, with a little overshoot.
static func deal(nodes: Array, delay := 0.06, from := Vector2(0, 90)) -> void:
	for i in nodes.size():
		var n: Control = nodes[i]
		n.modulate.a = 0.0
		n.set_meta("deal", true)
		n.pivot_offset = n.size / 2.0
		n.scale = Vector2.ONE * 0.86
		var tw := n.create_tween().set_parallel()
		tw.tween_property(n, "modulate:a", 1.0, 0.16).set_delay(delay * i)
		tw.tween_property(n, "scale", Vector2.ONE, 0.42).set_delay(delay * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if from == Vector2.ZERO:
		return


static func pulse(n: Control, amount := 0.16) -> void:
	n.pivot_offset = n.size / 2.0
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector2.ONE * (1.0 + amount), 0.07)
	tw.tween_property(n, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
