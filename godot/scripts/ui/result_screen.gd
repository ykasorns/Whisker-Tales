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
	if out.treats > 0:
		loot += [Kit.gap(30), Kit.pic(Kit.icon("cookie"), 100), Kit.text("+%d" % out.treats, 72)]
	var kids := [title, sub, Kit.gap(6), seam, Kit.gap(6), Kit.row(loot, 16)]
	kids.append(Kit.text(T.t("xp", out.xp), 38, Kit.SOFT))
	var bar := XpGrow.new()
	bar.from_lv = out.lv
	bar.from_xp = out.had
	bar.gain = out.xp
	kids.append(bar)
	if out.friend != "":
		var tag := Cloth.new(Color("#F9DFA8"), Color("#D98A6C"), 40.0, 22)
		tag.add_child(Kit.row([Kit.pic(Kit.icon(out.friend), 150), Kit.text(T.t("came_home", T.t(out.friend)), 42)], 18))
		kids.append(tag)
	if out.record:
		kids.append(Kit.text(T.t("record"), 48, Color("#D9912B")))
	if out.opened != "":
		var tag := Cloth.new(Kit.TEAL, Color("#FFF8E8"), 36.0, 26)
		tag.add_child(Kit.text(T.t("opened", T.t(out.opened)) + ("\n" + T.t("opened_endless") if out.endless else ""), 42, Color("#FFF8E8")))
		kids.append(tag)
	elif not out.won:
		kids.append(Kit.text(T.t("lose_d"), 36, Kit.SOFT))
	var how: String = Shop.offer("yarn") if out.yarn > 0 else ""
	if how != "":
		var twice := Btn.clip(how, T.t("yarn_x2"), "yarn", Vector2(560, 132), 50)
		twice.pressed.connect(_double.bind(twice))
		kids.append(Kit.row([twice]))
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
				main.turn(func() -> void: main.begin(Balance.ENDLESS if p.endless else p.chapter)))
		buttons.append(again)
	var line := Kit.row(buttons, 40)
	column(420.0 if out.friend == "" else 150.0).add_child(Kit.col([c, line], 54))
	deal([c, line], 0.18)


## The same yarn once more. What the run brought home is already safe.
func _double(b: Btn) -> void:
	b.disabled = true
	var won: bool = await Shop.claim("yarn")
	if won:
		Save.data.yarn = int(Save.data.yarn) + int(out.yarn)
		Save.write()
	if not is_inside_tree():
		return
	if won:
		out.yarn *= 2
		b.get_parent().visible = false
		Sound.play("reveal2")
		Kit.pulse(count, 0.3)
	else:
		b.disabled = false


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


## The level bar fills, and starts over with every level.
class XpGrow:
	extends VBoxContainer
	var from_lv := 1
	var from_xp := 0
	var gain := 0
	var t := -0.5
	var bar := GrowScreen.XpBar.new()
	var word: Label
	var lv := 1

	func _ready() -> void:
		add_theme_constant_override("separation", 4)
		lv = from_lv
		word = Kit.text(T.t("lv", lv), 40, Kit.CORAL)
		add_child(word)
		bar.size_flags_horizontal = SIZE_SHRINK_CENTER
		add_child(bar)
		_show(0)

	func _show(got: int) -> void:
		var n := from_lv
		var xp := from_xp + got
		while n < Balance.LEVEL_MAX and xp >= Balance.level_cost(n):
			xp -= Balance.level_cost(n)
			n += 1
		bar.part = 1.0 if n >= Balance.LEVEL_MAX else xp / float(Balance.level_cost(n))
		bar.queue_redraw()
		if n > lv:
			lv = n
			var room := Save.stitches() > 0
			word.text = T.t("level_got", [lv, lv - from_lv]) if room else T.t("level_only", lv)
			Sound.play("level")
			Kit.pulse(word, 0.25)

	func _process(dt: float) -> void:
		if t < 1.0:
			t += dt * 0.8
			_show(int(gain * clampf(t, 0.0, 1.0)))
