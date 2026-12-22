class_name ResultScreen
extends Screen
## The end of a run: how far, what Mochi carries home, what opened.

var out := {}
var shown := 0.0
var count: Label


func build() -> void:
	dim(0.5)
	var p: RunPlan = main.plan
	var c := Cloth.new(Kit.LINEN, Color("#D98A6C"), 64.0, 56)
	c.custom_minimum_size = Vector2(900, 0)
	var title := Kit.text(T.t("win") if out.won else T.t("lose"), 76, Kit.CORAL if out.won else Kit.INK)
	var sub := Kit.text(T.t(Balance.CHAPTERS[p.chapter].id) if out.won else T.t("to_page", p.page + 1), 46, Kit.SOFT)
	var seam := Seam.new()
	seam.have = p.in_book() + (1 if out.won else 0)
	count = Kit.text("+0", 72, Kit.INK)
	var loot := [Kit.pic(Kit.icon("yarn"), 110), count]
	if out.buttons > 0:
		loot += [Kit.gap(30), Kit.pic(Kit.icon("button"), 100), Kit.text("+%d" % out.buttons, 72)]
	var kids := [title, sub, Kit.gap(6), seam, Kit.gap(6), Kit.row(loot, 16)]
	if out.record:
		kids.append(Kit.text(T.t("record"), 48, Color("#D9912B")))
	if out.opened != "":
		var tag := Cloth.new(Kit.TEAL, Color("#FFF8E8"), 36.0, 26)
		tag.add_child(Kit.text(T.t("opened_endless") if out.opened == "endless" else T.t("opened", T.t(out.opened)), 42, Color("#FFF8E8")))
		kids.append(tag)
	elif not out.won:
		kids.append(Kit.text(T.t("lose_d"), 36, Kit.SOFT))
	c.add_child(Kit.col(kids, 22))
	var go_home := Btn.make(T.t("home"), "", Kit.CORAL if out.won else Kit.LINEN, Vector2(430, 140))
	go_home.pressed.connect(func() -> void:
		if not main.turning:
			main.turn(main.home))
	var buttons := [go_home]
	if not out.won:
		var again := Btn.make(T.t("retry"), "", Kit.CORAL, Vector2(430, 140))
		again.pressed.connect(func() -> void:
			if not main.turning:
				main.turn(func() -> void: main.begin(3 if p.endless else p.chapter)))
		buttons.append(again)
	var line := Kit.row(buttons, 40)
	column(420.0).add_child(Kit.col([c, line], 54))
	deal([c, line], 0.18)


func _process(dt: float) -> void:
	if count and shown < out.yarn:
		var was := int(shown)
		shown = minf(out.yarn, shown + dt * maxf(12.0, out.yarn * 1.1))
		count.text = "+%d" % int(shown)
		if int(shown) != was:
			Sound.play("yarn", 1.0 + 0.3 * shown / maxf(1, out.yarn), 0.7)


class Seam:
	extends Control
	var have := 0
	var t := 0.0

	func _ready() -> void:
		custom_minimum_size = Vector2(740, 60)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _process(dt: float) -> void:
		if t < Balance.PAGES:
			t += dt * 9.0
			queue_redraw()

	func _draw() -> void:
		var x := size.x / 2.0 - 370.0
		for i in Balance.PAGES:
			var a := Vector2(x + 12 + i * 93, 30)
			var on := i < have and i < t
			draw_line(a, a + Vector2(60, 0), Color("#E6D6B8"), 16.0, true)
			if on:
				var k := clampf(t - i, 0.0, 1.0)
				draw_line(a, a + Vector2(60 * k, 0), Kit.CORAL, 16.0, true)
				draw_line(a + Vector2(6, -3), a + Vector2(maxf(6, 54 * k), -3), Color(1, 1, 1, 0.3), 4.0, true)
