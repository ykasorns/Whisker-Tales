class_name SewingBox
extends VBoxContainer
## Buttons from bosses become small upgrades that stay. A page of the Mochi screen.

signal spent
var have: Label
var rows := {}


func _ready() -> void:
	add_theme_constant_override("separation", 26)
	have = Kit.text("", 44)
	add_child(Kit.row([Kit.pic(Kit.icon("button"), 64), have], 12))
	for id: String in Balance.SEWING:
		add_child(_row(id))
	_show()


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
			_show()
			spent.emit())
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
		var step := minf(40.0, 420.0 / all)
		for i in all:
			var a := Vector2(6 + i * step, 11)
			draw_line(a, a + Vector2(step * 0.6, 0), Kit.TEAL if i < have else Color("#E3D3B6"), 10.0, true)
