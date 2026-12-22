class_name Hud
extends Control
## In the fight: health, page stitches, yarn, pause, auto, and the thumb ring.

signal pause_pressed
signal auto_pressed

var arena: Arena
var plan: RunPlan
var hp := 1.0
var hp_slow := 1.0
var boss_hp := 1.0
var boss_in := 0.0
var boss_name := ""
var yarn_label: Label
var yarn_icon: TextureRect
var auto_btn: Btn
var thumb := Vector2.ZERO
var stick := Vector2.ZERO
var stick_on := 0.0
var holding := false
var hint := ""  # "drag" or "tap"
var hint_in := 0.0
var time := 0.0
var top := 0.0
var paw: TextureRect
var hint_label: Label
var warn := 0.0
var say := Label.new()
var heart: TextureRect
var pause_btn: Btn
var danger: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	heart = Kit.pic(Kit.icon("heart"), 92)
	add_child(heart)
	yarn_icon = Kit.pic(Kit.icon("yarn"), 64)
	add_child(yarn_icon)
	yarn_label = Kit.outlined("0", 48)
	yarn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(yarn_label)
	pause_btn = Btn.make("II", "", Kit.LINEN, Vector2(104, 104), 40)
	pause_btn.pressed.connect(func() -> void: pause_pressed.emit())
	add_child(pause_btn)
	auto_btn = Btn.make(T.t("auto"), "", Kit.LINEN, Vector2(190, 104), 38)
	auto_btn.pressed.connect(func() -> void: auto_pressed.emit())
	add_child(auto_btn)
	paw = Kit.pic(Kit.icon("paw"), 170)
	paw.visible = false
	add_child(paw)
	hint_label = Kit.outlined("", 56)
	add_child(hint_label)
	say = Kit.outlined("", 84)
	say.modulate.a = 0.0
	add_child(say)
	resized.connect(_place)
	_place()


func _place() -> void:
	var w := minf(size.x, 1200.0)
	var x := (size.x - w) / 2.0
	heart.position = Vector2(x + 30, top + 24)
	heart.size = Vector2(92, 92)
	pause_btn.position = Vector2(x + w - 144, top + 28)
	pause_btn.size = Vector2(104, 104)
	yarn_icon.position = Vector2(x + w - 330, top + 46)
	yarn_icon.size = Vector2(64, 64)
	yarn_label.position = Vector2(x + w - 256, top + 40)
	yarn_label.size = Vector2(110, 76)
	auto_btn.position = Vector2(x + w - 230, size.y - 170)
	auto_btn.size = Vector2(190, 104)
	hint_label.position = Vector2(0, size.y * 0.5 + 330)
	hint_label.size = Vector2(size.x, 90)
	say.size = Vector2(size.x, 130)
	say.position = Vector2(0, size.y * 0.24)
	say.pivot_offset = say.size / 2.0


func set_auto(on: bool) -> void:
	auto_btn.paint(Kit.TEAL if on else Kit.LINEN)
	auto_btn.label.add_theme_color_override("font_color", Color("#FFF8E8") if on else Kit.SOFT)


func shout(s: String, color := Color("#FFF8E8")) -> void:
	say.text = s
	say.add_theme_color_override("font_color", color)
	say.scale = Vector2.ONE * 0.4
	say.modulate.a = 1.0
	var tw := say.create_tween()
	tw.tween_property(say, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.5)
	tw.tween_property(say, "modulate:a", 0.0, 0.25)


func set_yarn(n: int) -> void:
	if yarn_label.text != str(n):
		yarn_label.text = str(n)
		Kit.pulse(yarn_icon, 0.3)


func tick(dt: float) -> void:
	time += dt
	var f := arena.fight
	if f:
		var want := clampf(f.hp / f.hp_max(), 0.0, 1.0)
		if want < hp - 0.001:
			Kit.pulse(heart, 0.35)
			warn = 1.0
		hp = want
		hp_slow = move_toward(hp_slow, hp, dt * 0.5) if hp_slow > hp else hp
		var b: Fight.Foe = null
		for q in f.foes:
			if q.boss:
				b = q
		boss_in = move_toward(boss_in, 1.0 if b else 0.0, dt * 2.5)
		if b:
			boss_name = T.t(b.kind)
			boss_hp = clampf(b.hp / b.hp_max, 0.0, 1.0)
		elif boss_in > 0.0:
			boss_hp = 0.0
	warn = maxf(0.0, warn - dt * 2.2)
	stick_on = move_toward(stick_on, 1.0 if holding else 0.0, dt * 9.0)
	hint_in = move_toward(hint_in, 1.0 if hint != "" else 0.0, dt * 4.0)
	paw.visible = hint_in > 0.0
	paw.modulate.a = hint_in
	hint_label.modulate.a = hint_in
	if hint != "":
		hint_label.text = T.t(hint)
	var c := Vector2(size.x / 2.0, size.y * 0.5 + 130)
	if hint == "tap":
		var k := absf(sin(time * 4.0))
		paw.scale = Vector2.ONE * (0.85 + 0.25 * k)
		paw.position = c - Vector2(85, 85)
	else:
		paw.scale = Vector2.ONE
		paw.position = c + Vector2.from_angle(time * 2.2) * Vector2(170, 110) - Vector2(85, 60)
	paw.pivot_offset = Vector2(85, 85)
	queue_redraw()


func _bar(at: Vector2, w: float, h: float, v: float, slow: float, col: Color) -> void:
	var s := StyleBoxFlat.new()
	s.set_corner_radius_all(int(h / 2.0))
	s.bg_color = Kit.INK
	draw_style_box(s, Rect2(at - Vector2(6, 6), Vector2(w + 12, h + 12)))
	s.bg_color = Color("#F3E4C8")
	draw_style_box(s, Rect2(at, Vector2(w, h)))
	s.bg_color = Color("#FFD9A0")
	if slow > 0.02:
		draw_style_box(s, Rect2(at, Vector2(maxf(h, w * slow), h)))
	s.bg_color = col
	if v > 0.0:
		draw_style_box(s, Rect2(at, Vector2(maxf(h, w * v), h)))
		s.bg_color = Color(1, 1, 1, 0.22)
		s.set_corner_radius_all(int(h / 6.0))
		if w * v > h * 1.4:
			draw_style_box(s, Rect2(at + Vector2(h * 0.4, h * 0.18), Vector2(w * v - h * 0.8, h * 0.2)))


func _draw() -> void:
	var w := minf(size.x, 1200.0)
	var x := (size.x - w) / 2.0
	_bar(Vector2(x + 112, top + 54), 380, 36, hp, hp_slow, Kit.CORAL if hp > 0.3 or int(time * 5.0) % 2 == 0 else Color("#FF9A86"))
	# one stitch for every page of the book
	if plan:
		for i in Balance.PAGES:
			var a := Vector2(x + 124 + i * 47, top + 122)
			var now := i == plan.in_book()
			var c := Kit.SUN if i < plan.in_book() else (Color("#FFF8E8") if now else Color(1, 0.97, 0.9, 0.45))
			var k := 5.0 if not now else 5.0 + 2.0 * sin(time * 5.0)
			draw_line(a, a + Vector2(28, 0), Kit.INK, 17.0 + (k - 5.0) * 2.0, true)
			draw_line(a, a + Vector2(28, 0), c, 9.0 + (k - 5.0) * 2.0, true)
	if boss_in > 0.0:
		var bw := minf(760.0, w - 160.0)
		var y := lerpf(top + 60, top + 236, ease(boss_in, 0.3))
		draw_set_transform(Vector2.ZERO)
		_bar(Vector2(size.x / 2.0 - bw / 2.0, y), bw, 30, boss_hp, boss_hp, Color("#A25BB5"))
		var fnt := Kit.font()
		var n := fnt.get_string_size(boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x
		var at := Vector2(size.x / 2.0 - n / 2.0, y - 18)
		draw_string_outline(fnt, at, boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, 14, Color(Kit.INK, boss_in))
		draw_string(fnt, at, boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color(Color("#FFF8E8"), boss_in))
	# red breath at the edges after a hit
	if warn > 0.0:
		for i in 6:
			draw_rect(Rect2(Vector2(i, i) * 14.0, size - Vector2(i, i) * 28.0), Color(0.93, 0.35, 0.28, warn * 0.2 * (1.0 - i / 6.0)), false, 16.0)
	if stick_on > 0.0:
		_ring(thumb, 120.0, stick_on * 0.75)
		draw_circle(thumb + stick * 92.0 + Vector2(0, 6), 52.0, Color(0.2, 0.12, 0.08, 0.3 * stick_on))
		draw_circle(thumb + stick * 92.0, 52.0, Color(Kit.CORAL, 0.95 * stick_on))
		draw_circle(thumb + stick * 92.0, 37.0, Color(Kit.CORAL.darkened(0.12), stick_on))
		for i in 4:
			draw_circle(thumb + stick * 92.0 + Vector2.from_angle(i * PI / 2 + PI / 4) * 14.0, 6.0, Color(Kit.INK, stick_on))
	# pounce coming back: a small arc under Mochi
	var f := arena.fight
	if f and f.pounce_cd > 0.0 and arena.hero and not arena.outro:
		var p := arena.cam.unproject_position(arena.p3(f.hero_pos))
		var k := 1.0 - f.pounce_cd / Balance.HERO.pounce_cd
		draw_arc(p, 62.0, PI * 0.15, PI * 0.85, 20, Color(Kit.INK, 0.5), 15.0, true)
		draw_arc(p, 62.0, PI * 0.85, PI * (0.85 - 0.7 * k), 20, Color("#FFF1CE"), 8.0, true)


func _ring(c: Vector2, r: float, a: float) -> void:
	draw_circle(c, r, Color(1, 0.97, 0.88, 0.13 * a))
	for i in 22:
		var u := TAU * i / 22.0
		draw_arc(c, r, u, u + 0.17, 4, Color(1, 0.97, 0.88, a), 8.0, true)
