class_name WardrobeScreen
extends Screen
## Knit something new, and choose what Mochi wears.

var grid: VBoxContainer
var knit_btn: Btn
var yarn: Label
var stat: Label
var cells := {}
var busy := false
var picked := ""


func build() -> void:
	dim(0.55)
	yarn = Kit.text("", 48)
	var head := Kit.row([Kit.text(T.t("wardrobe"), 64), Kit.gap(20), Kit.pic(Kit.icon("yarn"), 74), yarn], 12)
	grid = Kit.col([], 18)
	stat = Kit.text(" ", 38, Kit.SOFT)
	knit_btn = Btn.make(" ", "yarn", Kit.CORAL, Vector2(560, 150), 52)
	knit_btn.pressed.connect(_knit)
	var back := Btn.make("<", "", Kit.LINEN, Vector2(150, 150), 60)
	back.pressed.connect(func() -> void: main.home())
	var c := Cloth.new(Kit.LINEN, Color("#D98A6C"), 60.0, 44)
	c.custom_minimum_size = Vector2(980, 0)
	c.add_child(Kit.col([head, Kit.gap(4), grid, stat, odds()], 20))
	var line := Kit.row([back, knit_btn], 40)
	column().add_child(Kit.col([c, line], 50))
	for slot: String in Balance.SLOTS:
		var r := Kit.row([], 14)
		for i in 5:
			var cell := Cell.new()
			cell.id = slot + str(i)
			cell.slot = slot
			cell.rarity = i
			cell.pressed.connect(_wear.bind(cell))
			cells[cell.id] = cell
			r.add_child(cell)
		grid.add_child(r)
	_show()
	deal([c, line], 0.1)


## What the next piece may be, always in sight before knitting.
static func odds() -> Control:
	var parts := []
	for r: Dictionary in Balance.RARITY:
		var l := Kit.text("%s %d%%" % [T.t(r.id), r.w], 28, Color(r.color).darkened(0.28))
		parts.append(l)
	return Kit.col([Kit.text(T.t("odds"), 28, Kit.SOFT), Kit.row(parts, 26), Kit.text(T.t("odds_ten"), 28, Kit.SOFT)], 0)


func _show() -> void:
	yarn.text = str(int(Save.data.yarn))
	var cost := Balance.knit_cost(Save.data.knits)
	knit_btn.words("%s  %d" % [T.t("knit"), cost])
	knit_btn.disabled = int(Save.data.yarn) < cost
	knit_btn.paint(Kit.CORAL)
	for c: Cell in cells.values():
		c.refresh(picked)
	if picked == "" and knit_btn.disabled:
		stat.text = T.t("need_yarn")
	elif picked == "" and Save.data.skin != "":
		stat.text = T.t("under_skin")


static func line_for(slot: String, r: int, lv: int) -> String:
	var v := Balance.gear_value(slot, r, lv)
	var s := "%.0f" % (v * 100.0) if slot == "charm" else ("%.1f" % v).trim_suffix(".0")
	return T.t("s_" + Balance.SLOTS[slot].stat, s)


func _wear(c: Cell) -> void:
	var lv := Save.level(c.id)
	if lv == 0 or busy:
		return
	Sound.play("tap")
	picked = c.id
	Save.data.worn[c.slot] = c.rarity
	Save.write()
	stat.text = "%s · %s" % [T.t(c.id), line_for(c.slot, c.rarity, lv)]
	_show()
	Kit.pulse(c, 0.12)


func _knit() -> void:
	if busy:
		return
	var got: Dictionary = Save.knit(main.rng)
	if got.is_empty():
		return
	busy = true
	picked = got.id
	var k := KnitShow.new()
	k.got = got
	k.main = main
	add_child(k)
	await k.closed
	busy = false
	stat.text = "%s · %s" % [T.t(got.id), line_for(got.slot, got.rarity, Save.level(got.id))]
	_show()
	Kit.pulse(cells[got.id], 0.25)


class Cell:
	extends Button
	var id := ""
	var slot := ""
	var rarity := 0
	var image: TextureRect
	var lv := 0
	var on := false

	func _ready() -> void:
		custom_minimum_size = Vector2(164, 172)
		focus_mode = FOCUS_NONE
		for s in ["normal", "hover", "pressed", "disabled", "focus"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		image = Kit.pic(Kit.gear_icon(slot, rarity), 118)
		image.position = Vector2(23, 14)
		image.size = Vector2(118, 118)
		add_child(image)

	func refresh(_picked: String) -> void:
		lv = Save.level(id)
		on = Save.worn(slot) == rarity
		image.modulate = Color.WHITE if lv > 0 else Color(0.45, 0.36, 0.28, 0.16)
		queue_redraw()

	func _draw() -> void:
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(34)
		var c := Color(Balance.RARITY[rarity].color)
		s.bg_color = c.lerp(Color("#FFF8E8"), 0.62) if lv > 0 else Color("#EFE1C6")
		if on:
			s.set_border_width_all(9)
			s.border_color = Kit.CORAL
		draw_style_box(s, Rect2(Vector2.ZERO, size))
		if lv > 0:
			var need := Balance.duplicates_needed(lv)
			var x := 22.0
			var w := size.x - 44.0
			draw_line(Vector2(x, 146), Vector2(x + w, 146), Color(0.3, 0.2, 0.15, 0.18), 12.0, true)
			var k := Save.spare(id) / float(need)
			if k > 0.0:
				draw_line(Vector2(x, 146), Vector2(x + w * k, 146), c.darkened(0.1), 12.0, true)
			var f := Kit.font()
			draw_string_outline(f, Vector2(14, 44), str(lv), 0, -1, 38, 12, Color("#FFF8E8"))
			draw_string(f, Vector2(14, 44), str(lv), 0, -1, 38, Kit.INK)


## The item grows stitch by stitch while the ball of yarn runs out.
class KnitShow:
	extends Control
	signal closed
	var got := {}
	var main: Node
	var t := 0.0
	var ball: TextureRect
	var item: TextureRect
	var words: VBoxContainer
	var done := false
	var row := -1
	var rays := 0.0
	const LONG := 1.5

	func _ready() -> void:
		set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		mouse_filter = MOUSE_FILTER_STOP
		item = Kit.pic(Kit.gear_icon(got.slot, got.rarity), 460)
		item.material = ShaderMaterial.new()
		item.material.shader = preload("res://shaders/reveal.gdshader")
		item.material.set_shader_parameter("glow", Color(Balance.RARITY[got.rarity].color))
		add_child(item)
		ball = Kit.pic(Kit.icon("yarn"), 230)
		add_child(ball)
		var r: Dictionary = Balance.RARITY[got.rarity]
		words = Kit.col([Kit.outlined(T.t(r.id), 50), Kit.outlined(T.t(got.id), 78)], 4)
		words.get_child(0).add_theme_color_override("font_color", Color(r.color).lightened(0.35))
		words.add_child(Kit.outlined(T.t("new") if got.is_new else (T.t("level_up", Save.level(got.id)) if got.leveled else T.t("dup")), 46))
		words.add_child(Kit.outlined(WardrobeScreen.line_for(got.slot, got.rarity, Save.level(got.id)), 42))
		words.modulate.a = 0.0
		add_child(words)

	func _process(dt: float) -> void:
		t += dt
		var k := clampf(t / LONG, 0.0, 1.0)
		k = k * k * (3.0 - 2.0 * k)
		var c := size / 2.0 + Vector2(0, -150)
		item.size = Vector2(460, 460)
		item.pivot_offset = item.size / 2.0
		item.position = c - item.size / 2.0
		words.size = Vector2(size.x, 330)
		words.position = Vector2(0, c.y + 270)
		ball.size = Vector2(230, 230)
		ball.pivot_offset = ball.size / 2.0
		ball.position = Vector2(size.x / 2.0 - 115, c.y + 420)
		ball.rotation = -t * 7.0
		ball.scale = Vector2.ONE * (1.0 - k) * (1.0 + 0.04 * sin(t * 30.0))
		item.material.set_shader_parameter("t", k if not done else 1.0 + (t - LONG) * 0.6)
		var r := int(k * 17.0)
		if r != row and not done:
			row = r
			Sound.play("knit", randf_range(0.95, 1.1))
			Sound.buzz(5)
		if k >= 1.0 and not done:
			done = true
			Sound.play("reveal%d" % got.rarity)
			Sound.buzz(30 + 12 * got.rarity)
			Kit.pulse(item, 0.2 + 0.05 * got.rarity)
			create_tween().tween_property(words, "modulate:a", 1.0, 0.25)
		if done:
			rays = move_toward(rays, 1.0, dt * 2.5)
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.16, 0.09, 0.07, minf(0.86, t * 4.0)))
		var c := size / 2.0 + Vector2(0, -150)
		if rays > 0.0:
			var col := Color(Balance.RARITY[got.rarity].color)
			var n: int = 10 + got.rarity * 2
			for i in n:
				var a := TAU * i / n + t * 0.25
				var l: float = (420.0 + 60.0 * got.rarity) * ease(rays, 0.3)
				var w := 0.5 * TAU / n * 0.5
				draw_polygon([c, c + Vector2.from_angle(a - w) * l, c + Vector2.from_angle(a + w) * l], [Color(col, 0.5), Color(col, 0.0), Color(col, 0.0)])
			draw_circle(c, 270.0 * ease(rays, 0.25), Color(col, 0.25))
		else:  # the thread runs from the ball up to the row being knitted
			var k := clampf(t / LONG, 0.0, 1.0)
			k = k * k * (3.0 - 2.0 * k)
			var f := k * 17.0
			var x := fmod(f, 1.0) if int(f) % 2 == 0 else 1.0 - fmod(f, 1.0)
			var to := c + Vector2((x - 0.5) * 380.0, 215.0 - 440.0 * k)
			var from := c + Vector2(90, 480)
			var pts := PackedVector2Array()
			for i in 21:
				var u := i / 20.0
				pts.append(from.lerp(to, u) + Vector2(sin(u * PI) * 170.0 + sin(u * 9.0 + t * 20.0) * 9.0, 0))
			draw_polyline(pts, Color("#8E2F26"), 15.0, true)
			draw_polyline(pts, Kit.CORAL, 9.0, true)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			if done and t > LONG + 0.35:
				closed.emit()
				queue_free()
			elif not done:
				t = maxf(t, LONG * 0.85)
