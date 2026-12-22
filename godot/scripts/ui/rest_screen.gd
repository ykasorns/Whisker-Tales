class_name RestScreen
extends Screen
## The fourth page: sleep, or look for more.

var taken := false


func build() -> void:
	dim(0.42)
	var title := Kit.outlined(T.t("rest_q"), 72)
	var a := _choice("moon", "rest", Color("#CFDDF2"), func() -> void:
		main.plan.mend(0.5)
		Sound.play("purr")
		main.pick())
	var b := _choice("chest", "basket", Color("#F6DDB0"), func() -> void:
		var p: RunPlan = main.plan
		p.yarn += roundi(10 * Save.yarn_scale(p.world()))
		for id in p.perk_choices(1):
			p.take(id)
		Sound.play("reveal2")
		main.pick())
	column(440.0).add_child(Kit.col([title, Kit.gap(16), Kit.row([a, b], 36)], 34))
	deal([title, a, b], 0.1)


func _choice(icon: String, id: String, color: Color, go: Callable) -> Control:
	var c := Cloth.new(color, Color("#FFF8E8"), 60.0, 36)
	c.custom_minimum_size = Vector2(440, 620)
	var words := Kit.wrap(T.t(id + "_d"), 36)
	words.custom_minimum_size = Vector2(350, 110)
	c.add_child(Kit.col([Kit.pic(Kit.icon(icon), 270), Kit.text(T.t(id), 52), words], 20))
	c.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and c.modulate.a > 0.5 and not taken:
			taken = true
			go.call())
	return c
