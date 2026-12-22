class_name SewingScreen
extends Screen
## Buttons from bosses become small upgrades that stay.

var have: Label
var rows := {}


func build() -> void:
	dim(0.55)
	have = Kit.text("", 48)
	var list := []
	for id: String in Balance.SEWING:
		list.append(_row(id))
	var c := Cloth.new(Kit.LINEN, Color("#D98A6C"), 60.0, 44)
	c.custom_minimum_size = Vector2(980, 0)
	c.add_child(Kit.col([Kit.row([Kit.text(T.t("sewing"), 64), Kit.gap(20), Kit.pic(Kit.icon("button"), 70), have], 12), Kit.gap(4)] + list, 20))
	var back := Btn.make("<", "", Kit.LINEN, Vector2(150, 150), 60)
	back.pressed.connect(func() -> void: main.home())
	column().add_child(Kit.col([c, Kit.row([back])], 50))
	_show()
	deal([c, back], 0.1)


func _row(id: String) -> Control:
	var words := Kit.col([Kit.text(T.t("w_" + id), 46, Kit.INK, false), Kit.text(T.t("w_" + id + "_d"), 34, Kit.SOFT, false)], 0)
	words.custom_minimum_size.x = 440
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	var pips := Pips.new()
	words.add_child(pips)
	var b := Btn.make("0", "button", Kit.TEAL, Vector2(210, 116), 46)
	b.sound = ""
	b.pressed.connect(func() -> void:
		if Save.sew(id):
			Sound.play("patch")
			Sound.buzz(18)
			Kit.pulse(rows[id][2], 0.3)
			_show())
	var pic := Kit.pic(Kit.icon(Balance.SEWING[id].icon), 116)
	rows[id] = [b, pips, pic]
	return Kit.row([pic, words, b], 26)


func _show() -> void:
	have.text = str(int(Save.data.buttons))
	for id: String in rows:
		var r := int(Save.data.sewing.get(id, 0))
		var full: bool = r >= Balance.SEWING[id].max
		var b: Btn = rows[id][0]
		b.words(T.t("max") if full else str(Balance.sewing_cost(r)))
		b.image.visible = not full
		b.disabled = full or int(Save.data.buttons) < Balance.sewing_cost(r)
		b.paint(Kit.TEAL)
		rows[id][1].have = r
		rows[id][1].all = Balance.SEWING[id].max
		rows[id][1].queue_redraw()


class Pips:
	extends Control
	var have := 0
	var all := 10

	func _ready() -> void:
		custom_minimum_size = Vector2(400, 22)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in all:
			var a := Vector2(6 + i * 40, 11)
			draw_line(a, a + Vector2(24, 0), Kit.TEAL if i < have else Color("#E3D3B6"), 10.0, true)
