class_name FellScreen
extends Screen
## Out of health: stand up again, once a run, or call it a day.

var how := "clip"


func build() -> void:
	dim(0.5)
	var c := Cloth.new(Kit.LINEN, Color("#D98A6C"), 64.0, 56)
	c.custom_minimum_size = Vector2(900, 0)
	var words := Kit.text(T.t("fell_" + how), 40, Kit.SOFT)
	var yes := Btn.clip(how, T.t("stand_up"), "", Vector2(640, 160), 56)
	var no := Btn.make(T.t("enough"), "", Kit.LINEN, Vector2(430, 140))
	yes.pressed.connect(func() -> void:
		if await Shop.claim("revive") and is_inside_tree():
			main.stand_up())
	no.pressed.connect(func() -> void:
		if not Shop.busy:
			main._finish(false))
	c.add_child(Kit.col([Kit.text(T.t("fell"), 76), words, Kit.pic(Kit.icon("heart"), 190), Kit.row([yes]), Kit.text(T.t("clips_run", Save.clips_left("revive", Save.today())), 34, Kit.SOFT)], 26))
	var line := Kit.row([no])
	column(120.0).add_child(Kit.col([c, line], 50))
	deal([c, line], 0.12)
