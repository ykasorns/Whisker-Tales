class_name PauseScreen
extends Screen

func build() -> void:
	dim(0.55)
	var c := Cloth.new(Kit.LINEN, Color("#D98A6C"), 60.0, 56)
	c.custom_minimum_size = Vector2(820, 0)
	var go := Btn.make(T.t("resume"), "", Kit.CORAL, Vector2(640, 140), 52)
	go.pressed.connect(func() -> void: main.resume())
	var stop := Btn.make(T.t("quit"), "", Kit.LINEN, Vector2(640, 120), 42)
	stop.pressed.connect(func() -> void: main.give_up())
	var kids := [Kit.text(T.t("paused"), 72), Kit.gap(4)]
	var got := []
	for id: String in main.plan.perks:
		var n: int = main.plan.perks[id]
		got.append(Kit.col([Kit.pic(Kit.icon(Balance.PERKS[id].icon), 88), Kit.text("%d" % n, 30, Kit.SOFT)], 0))
	if not got.is_empty():
		var grid := HFlowContainer.new()
		grid.alignment = FlowContainer.ALIGNMENT_CENTER
		grid.custom_minimum_size.x = 640
		for g: Node in got:
			grid.add_child(g)
		kids.append(grid)
	kids += [go, stop]
	c.add_child(Kit.col(kids, 26))
	column().add_child(c)
	deal([c])
