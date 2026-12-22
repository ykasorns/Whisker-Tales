class_name GrowScreen
extends Screen
## Mochi grows here: level, the skill quilt, and the sewing box.

const TINTS := [Color("#EF8A78"), Color("#6DBDB4"), Color("#F3C667")]
static var tab := 0

var picked := ""
var patches := {}
var stats: Label
var left: Label
var name_: Label
var words: Label
var sew: Btn
var undo: Btn
var pages: Array[Control] = []
var tabs: Array[Btn] = []
var box: SewingBox


func build() -> void:
	dim(0.55)
	var lv := int(Save.data.lv)
	var bar := XpBar.new()
	bar.part = 1.0 if lv >= Balance.LEVEL_MAX else int(Save.data.xp) / float(Balance.level_cost(lv))
	stats = Kit.text("", 36, Kit.SOFT)
	var head := Kit.row([Kit.text(T.t("grow"), 64), Kit.gap(16), Kit.col([Kit.text(T.t("lv", lv), 44, Kit.CORAL), bar], 6)], 14)
	for i in 2:
		var b := Btn.make([T.t("quilt"), T.t("sewing")][i], "", Kit.TEAL, Vector2(420, 108), 42)
		b.pressed.connect(_tab.bind(i))
		tabs.append(b)
	pages = [_quilt(), SewingBox.new()]
	box = pages[1]
	box.spent.connect(_show)
	for p in pages:
		p.custom_minimum_size.y = 1110
	var c := Cloth.new(Kit.LINEN, Color("#D98A6C"), 60.0, 40)
	c.custom_minimum_size = Vector2(980, 0)
	c.add_child(Kit.col([head, stats, Kit.row(tabs, 28), Kit.gap(2), pages[0], pages[1]], 16))
	var back := Btn.make("<", "", Kit.LINEN, Vector2(150, 150), 60)
	back.pressed.connect(func() -> void: main.home())
	column(40.0).add_child(Kit.col([c, Kit.row([back])], 36))
	_tab(tab)
	deal([c, back], 0.1)


func _tab(i: int) -> void:
	tab = i
	for k in 2:
		pages[k].visible = k == i
		tabs[k].paint(Kit.TEAL if k == i else Color("#E9DABB"))
		tabs[k].label.add_theme_color_override("font_color", Color("#FFF8E8") if k == i else Kit.SOFT)
	_show()


func _quilt() -> Control:
	var strips := []
	for s in 3:
		var list := [Kit.text(T.t("strip%d" % s), 40, TINTS[s].darkened(0.3))]
		for id: String in Balance.SKILLS:
			if Balance.SKILLS[id].strip == s:
				var p := Patch.new()
				p.id = id
				p.pressed.connect(_pick.bind(id))
				patches[id] = p
				list.append(p)
		strips.append(Kit.col(list, 10))
	left = Kit.text("", 40, Kit.CORAL)
	name_ = Kit.text("", 44)
	words = Kit.wrap("", 34)
	words.custom_minimum_size = Vector2(600, 92)
	sew = Btn.make(T.t("sew_it"), "", Kit.CORAL, Vector2(250, 120), 44)
	sew.sound = ""
	sew.pressed.connect(_sew)
	undo = Btn.make(T.t("unpick"), "", Kit.LINEN, Vector2(250, 84), 30)
	undo.pressed.connect(func() -> void:
		Save.unpick()
		Sound.play("page")
		_show())
	var info := Kit.col([name_, words], 4)
	info.custom_minimum_size.x = 610
	return Kit.col([left, Kit.row(strips, 34), Kit.gap(4), Kit.row([info, Kit.col([sew, undo], 12)], 20)], 10)


func _pick(id: String) -> void:
	Sound.play("tap")
	picked = id
	_show()
	Kit.pulse(patches[id], 0.1)


func _sew() -> void:
	if picked != "" and Save.learn(picked):
		Sound.play("patch")
		Sound.buzz(18)
		Kit.pulse(patches[picked], 0.28)
		_show()


func _show() -> void:
	var s := Save.stats()
	stats.text = "%s %d   %s %.1f   %s %.1f   %s %d%%" % [T.t("stat_hp"), roundi(s.hp), T.t("stat_damage"), s.damage, T.t("stat_snap"), s.snap, T.t("stat_crit"), roundi(s.crit * 100)]
	var n := Save.stitches()
	left.text = T.t("stitches", n)
	for id: String in patches:
		patches[id].on = id == picked
		patches[id].queue_redraw()
	undo.disabled = Save.data.quilt.is_empty()
	undo.paint(Kit.LINEN)
	if picked == "":
		name_.text = ""
		words.text = T.t("quilt_hint") if n > 0 or not Save.data.quilt.is_empty() else T.t("no_stitch")
		sew.disabled = true
	else:
		name_.text = "%s  %d/%d" % [T.t(picked), Save.skill(picked), Balance.SKILLS[picked].max]
		var full: bool = Save.skill(picked) >= Balance.SKILLS[picked].max
		var why := "" if Save.can_learn(picked) and n > 0 else (T.t("sewn_full") if full else (T.t("above_first") if not Save.can_learn(picked) else T.t("no_stitch")))
		words.text = T.t(picked + "_d") + ("\n" + why if why != "" else "")
		sew.disabled = why != ""
	sew.paint(Kit.CORAL)


class XpBar:
	extends Control
	var part := 0.0

	func _ready() -> void:
		custom_minimum_size = Vector2(460, 26)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var y := size.y / 2.0
		draw_line(Vector2(13, y), Vector2(size.x - 13, y), Color("#E3D3B6"), 24.0, true)
		draw_circle(Vector2(13, y), 12, Color("#E3D3B6"))
		draw_circle(Vector2(size.x - 13, y), 12, Color("#E3D3B6"))
		if part > 0.01:
			var x := 13 + (size.x - 26) * clampf(part, 0.0, 1.0)
			draw_circle(Vector2(13, y), 12, Kit.CORAL)
			draw_line(Vector2(13, y), Vector2(x, y), Kit.CORAL, 24.0, true)
			draw_circle(Vector2(x, y), 12, Kit.CORAL)
			draw_line(Vector2(16, y - 5), Vector2(x - 2, y - 5), Color(1, 1, 1, 0.3), 5.0, true)


## One square of the quilt.
class Patch:
	extends Button
	var id := ""
	var on := false
	var image: TextureRect

	func _ready() -> void:
		custom_minimum_size = Vector2(262, 142)
		focus_mode = FOCUS_NONE
		for s in ["normal", "hover", "pressed", "disabled", "focus"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		image = Kit.pic(Kit.icon(Balance.SKILLS[id].icon), 88)
		image.position = Vector2(22, 27)
		image.size = Vector2(88, 88)
		add_child(image)

	func _draw() -> void:
		var d: Dictionary = Balance.SKILLS[id]
		var have := Save.skill(id)
		var can := Save.can_learn(id)
		var tint: Color = GrowScreen.TINTS[d.strip]
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(26)
		s.bg_color = tint if have > 0 else (tint.lerp(Color("#FFF8E8"), 0.62) if can else Color("#EADCC2"))
		if on:
			s.set_border_width_all(8)
			s.border_color = Kit.INK
		draw_style_box(s, Rect2(Vector2.ZERO, size))
		var st := Color(1, 0.98, 0.9, 0.9) if have > 0 else Color(0.5, 0.38, 0.28, 0.25)
		var r := Rect2(12, 12, size.x - 24, size.y - 24)
		for e: Array in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.position.x, r.end.y), r.end], [r.position, Vector2(r.position.x, r.end.y)], [Vector2(r.end.x, r.position.y), r.end]]:
			draw_dashed_line(e[0], e[1], st, 4.0, 13.0, true, true)
		image.modulate = Color.WHITE if have > 0 or can else Color(1, 1, 1, 0.35)
		for i: int in d.max:
			var p := Vector2(192 + (i - (d.max - 1) / 2.0) * 36, size.y / 2.0)
			draw_circle(p, 15, Color(0.29, 0.2, 0.16, 0.22), true, -1.0, true)
			if i < have:
				draw_circle(p, 12, Color("#FFF8E8"), true, -1.0, true)
