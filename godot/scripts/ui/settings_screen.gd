class_name SettingsScreen
extends Screen

func build() -> void:
	dim(0.55)
	var c := Cloth.new(Kit.LINEN, Color("#D98A6C"), 60.0, 50)
	c.custom_minimum_size = Vector2(940, 0)
	var words := Kit.wrap(T.t("credits") + (" · AdMob plugin: Poing Studios (MIT)" if Shop.ads is Shop.Google else ""), 28)
	words.custom_minimum_size.x = 780
	var kids := [Kit.text(T.t("settings"), 64), Kit.gap(4), _slide("music"), _slide("sfx"), _flip("buzz"), _flip("calm"), _lang(), Kit.gap(8), words]
	if Shop.ads is Shop.Google and Shop.ads.may_change_mind():
		var ask := Btn.make(T.t("privacy"), "", Kit.LINEN, Vector2(560, 104), 38)
		ask.pressed.connect(Shop.ads.change_mind)
		kids.insert(7, Kit.row([ask]))
	c.add_child(Kit.col(kids, 26))
	var back := Btn.make("<", "", Kit.LINEN, Vector2(150, 150), 60)
	back.pressed.connect(func() -> void:
		Save.write()
		main.home())
	column().add_child(Kit.col([c, Kit.row([back])], 50))
	deal([c, back], 0.1)


func _line(id: String, right: Control) -> Control:
	var l := Kit.text(T.t(id), 44, Kit.INK, false)
	l.custom_minimum_size.x = 400
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	return Kit.row([l, right], 20)


func _slide(id: String) -> Control:
	var s := Slide.new()
	s.v = Save.data[id]
	s.changed.connect(func(v: float) -> void:
		Save.data[id] = v
		if id == "sfx":
			Sound.play("yarn"))
	return _line(id, s)


func _flip(id: String) -> Control:
	var b := Btn.make("", "", Kit.TEAL, Vector2(210, 104), 40)
	var show_ := func() -> void:
		b.paint(Kit.TEAL if Save.data[id] else Kit.GREY)
	b.box.add_child(Kit.text("", 40))
	b.label = b.box.get_child(0)
	var both := func() -> void:
		show_.call()
		b.label.text = T.t("on") if Save.data[id] else T.t("off")
		b.label.add_theme_color_override("font_color", Color("#FFF8E8") if Save.data[id] else Kit.INK)
	b.pressed.connect(func() -> void:
		Save.data[id] = not Save.data[id]
		main.arena.still = Save.data.calm
		both.call())
	both.call()
	return _line(id, b)


func _lang() -> Control:
	var pair := []
	for l in ["th", "en"]:
		var b := Btn.make("ไทย" if l == "th" else "EN", "", Kit.TEAL if T.lang == l else Kit.LINEN, Vector2(170, 104), 40)
		b.pressed.connect(func() -> void:
			T.lang = l
			Save.data.lang = l
			Save.write()
			var s := SettingsScreen.new()
			s.main = main
			main.open(s))
		pair.append(b)
	return _line("language", Kit.row(pair, 16))


class Slide:
	extends Control
	signal changed(v: float)
	var v := 0.5

	func _ready() -> void:
		custom_minimum_size = Vector2(380, 90)

	func _gui_input(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT):
			var n := snappedf(clampf((e.position.x - 26.0) / (size.x - 52.0), 0.0, 1.0), 0.05)
			if n != v:
				v = n
				changed.emit(v)
				queue_redraw()

	func _draw() -> void:
		var y := size.y / 2.0
		draw_line(Vector2(26, y), Vector2(size.x - 26, y), Color("#E3D3B6"), 20.0, true)
		var x := 26.0 + (size.x - 52.0) * v
		draw_line(Vector2(26, y), Vector2(x, y), Kit.CORAL, 20.0, true)
		draw_circle(Vector2(x, y + 4), 34.0, Color(0.2, 0.12, 0.08, 0.25))
		draw_circle(Vector2(x, y), 34.0, Kit.SUN)
		draw_circle(Vector2(x, y), 24.0, Kit.SUN.darkened(0.1))
		for i in 4:
			draw_circle(Vector2(x, y) + Vector2.from_angle(i * PI / 2 + PI / 4) * 9.0, 4.0, Kit.INK)
