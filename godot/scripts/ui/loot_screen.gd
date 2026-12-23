class_name LootScreen
extends Screen
## What a daily dungeon paid: stars one by one, then the goods.

var out := {}
var shown := 0.0
var t := 0.0
var count: Label
var row: StarRow


func build() -> void:
	dim(0.5)
	var day := Save.today()
	var left := Save.trial_left(out.id, day)
	var c := Cloth.new(Kit.LINEN, Color("#D98A6C"), 64.0, 56)
	c.custom_minimum_size = Vector2(900, 0)
	row = StarRow.new()
	row.have = out.stars
	count = Kit.text("+0", 84)
	var kids := [Kit.text(T.t("loot%d" % out.stars), 76, Kit.CORAL if out.stars > 0 else Kit.INK), Kit.text("%s · %s" % [T.t(out.id), T.t("tier", out.tier)], 42, Kit.SOFT), row,
		Kit.row([Kit.pic(Kit.icon(DungeonScreen.ICONS[out.gives]), 130), count], 18)]
	if out.gives == "xp":
		var bar := ResultScreen.XpGrow.new()
		bar.from_lv = out.lv
		bar.from_xp = out.had
		bar.gain = out.pay
		kids.append(bar)
	if out.opened:
		var tag := Cloth.new(Kit.TEAL, Color("#FFF8E8"), 36.0, 24)
		tag.add_child(Kit.text(T.t("tier_open", out.tier + 1), 44, Color("#FFF8E8")))
		kids.append(tag)
	kids.append(Kit.text(T.t("runs_left", left) if left > 0 else T.t("no_runs"), 36, Kit.SOFT))
	c.add_child(Kit.col(kids, 22))
	var ok := Btn.make(T.t("done_ok"), "", Kit.LINEN if left > 0 else Kit.CORAL, Vector2(430, 140))
	ok.pressed.connect(func() -> void:
		if out.get("swept", false):  # never left home
			main.plan = null
			var d := DungeonScreen.new()
			d.main = main
			d.picked = out.id
			main.open(d)
		elif not main.turning:
			main.turn(main.dungeons))
	var btns := [ok]
	if left > 0 and not out.get("swept", false):
		var again := Btn.make(T.t("once_more"), "", Kit.CORAL, Vector2(430, 140))
		again.pressed.connect(func() -> void:
			if not main.turning:
				main.turn(func() -> void: main.begin_trial(out.id, out.tier)))
		btns.append(again)
	var line := Kit.row(btns, 40)
	column(380.0).add_child(Kit.col([c, line], 54))
	deal([c, line], 0.18)


func _process(dt: float) -> void:
	t += dt
	if count and shown < out.pay and t > 0.5:
		shown = minf(out.pay, shown + dt * maxf(10.0, out.pay * 1.1))
		count.text = "+%d" % int(shown)
		if int(shown * 0.5) != int((shown - dt * maxf(10.0, out.pay * 1.1)) * 0.5):
			Sound.play("yarn", 1.0 + 0.3 * shown / maxf(1, out.pay), 0.6)


class StarRow:
	extends Control
	var have := 0
	var t := -0.35
	var rung := 0

	func _ready() -> void:
		custom_minimum_size = Vector2(640, 190)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _process(dt: float) -> void:
		t += dt
		while rung < have and t > rung * 0.32:
			Sound.play("reveal%d" % (rung + 1))
			rung += 1
		queue_redraw()

	func _draw() -> void:
		for i in 3:
			var at := Vector2(size.x / 2.0 + (i - 1) * 190, 104 - (18 if i == 1 else 0))
			Kit.star(self, at, 66, Color("#EADCC2"), Color("#D3C2A2"))
			var k := t - i * 0.32
			if i < have and k > 0.0:
				var s := 1.0 + 0.9 * exp(-k * 9.0) * cos(k * 16.0)
				Kit.star(self, at, 66 * s, Color("#FFC93C"), Color("#A8641F"))
