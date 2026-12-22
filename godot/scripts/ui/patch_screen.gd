class_name PatchScreen
extends Screen
## Between pages: three patches, take one.

var taken := false


func build() -> void:
	dim(0.42)
	var title := Kit.outlined(T.t("pick"), 72)
	var cards := []
	for id in main.plan.perk_choices():
		cards.append(_card(id))
	column(440.0).add_child(Kit.col([title, Kit.gap(16)] + cards, 34))
	deal([title] + cards, 0.09)


func _card(id: String) -> Control:
	var have: int = main.plan.perks.get(id, 0)
	var c := Cloth.new(Kit.LINEN, Color("#D98A6C"), 56.0, 34)
	c.custom_minimum_size = Vector2(900, 250)
	var disc := Cloth.new([Color("#F7D9A8"), Color("#CFE3C0"), Color("#F5C3B4")][have % 3], Color("#FFF8E8"), 90.0, 14)
	disc.custom_minimum_size = Vector2(182, 182)
	disc.mouse_filter = MOUSE_FILTER_IGNORE
	disc.add_child(Kit.pic(Kit.icon(Balance.PERKS[id].icon), 150))
	var name_ := Kit.text(T.t("p_" + id), 54, Kit.INK, false)
	var words := Kit.wrap(T.t("p_" + id + "_d"), 36, Kit.SOFT, false)
	words.custom_minimum_size.x = 600
	var ranks := Ranks.new()
	ranks.have = have
	ranks.all = Balance.PERKS[id].max
	var side := Kit.col([name_, words, ranks], 8)
	side.size_flags_horizontal = SIZE_EXPAND_FILL
	c.add_child(Kit.row([disc, side], 34))
	c.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_take(id, c))
	return c


func _take(id: String, c: Control) -> void:
	if taken or c.modulate.a < 0.5:
		return
	taken = true
	Sound.play("patch")
	Sound.buzz(20)
	main.plan.take(id)
	Kit.pulse(c, 0.07)
	await get_tree().create_timer(0.28).timeout
	main.next_page()


class Ranks:
	extends Control
	var have := 0
	var all := 3

	func _ready() -> void:
		custom_minimum_size = Vector2(200, 26)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in all:
			var a := Vector2(6 + i * 52, 13)
			draw_line(a, a + Vector2(36, 0), Kit.CORAL if i < have else (Kit.SUN if i == have else Color("#E3D3B6")), 12.0, true)
