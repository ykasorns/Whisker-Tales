class_name ContentsScreen
extends Screen
## The table of contents: every chapter with whoever waits at its end.


func build() -> void:
	dim(0.55)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	for i in Balance.CHAPTERS.size() + 1:
		var c := Card.new()
		c.n = i
		c.pressed.connect(func() -> void:
			if main.turning:
				return
			Sound.play("tap")
			main.chapter = i
			main.turn(main.home))
		grid.add_child(c)
	var card := Cloth.new(Kit.LINEN, Color("#D98A6C"), 60.0, 40)
	card.custom_minimum_size = Vector2(980, 0)
	card.add_child(Kit.col([Kit.text(T.t("contents"), 64), grid], 22))
	var back := Btn.make("<", "", Kit.LINEN, Vector2(150, 150), 60)
	back.pressed.connect(func() -> void: main.home())
	column().add_child(Kit.col([card, Kit.row([back])], 44))
	deal([card, back], 0.1)


class Card:
	extends Button
	var n := 0

	func _ready() -> void:
		custom_minimum_size = Vector2(286, 318)
		focus_mode = FOCUS_NONE
		for s in ["normal", "hover", "pressed", "disabled", "focus"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		var endless := n == Balance.ENDLESS
		var is_open := Save.is_open(n)
		var pic := Kit.pic(Kit.icon("yarn" if endless else Balance.CHAPTERS[n].boss), 170)
		pic.position = Vector2(58, 30)
		pic.size = Vector2(170, 170)
		pic.modulate = Color.WHITE if is_open and (endless or int(Save.data.won[n]) > 0) else (Color(0.3, 0.22, 0.34, 0.55) if is_open else Color(0.35, 0.26, 0.22, 0.16))
		add_child(pic)
		var l := Kit.wrap(T.t("endless" if endless else Balance.CHAPTERS[n].id), 32, Kit.INK if is_open else Color("#A89478"))
		l.position = Vector2(12, 202)
		l.size = Vector2(262, 104)
		add_child(l)

	func _draw() -> void:
		var endless := n == Balance.ENDLESS
		var is_open := Save.is_open(n)
		var c: Color = Kit.CORAL if endless else Color(Arena.CLOTH[Balance.CHAPTERS[n].id].b)
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(38)
		s.bg_color = c.lerp(Color("#FFF8E8"), 0.55) if is_open else Color("#EADCC2")
		draw_style_box(s, Rect2(Vector2.ZERO, size))
		draw_circle(Vector2(40, 40), 26, Color("#FFF8E8"), true, -1.0, true)
		var t := "∞" if endless else str(n + 1)
		draw_string(Kit.font(), Vector2(14, 53), t, HORIZONTAL_ALIGNMENT_CENTER, 52, 34, Kit.INK if is_open else Color("#A89478"))
		if not endless and int(Save.data.won[n]) > 0:
			draw_circle(Vector2(size.x - 40, 40), 24, Kit.TEAL, true, -1.0, true)
			draw_polyline([Vector2(size.x - 52, 40), Vector2(size.x - 43, 50), Vector2(size.x - 28, 30)], Color("#FFF8E8"), 7.0, true)
