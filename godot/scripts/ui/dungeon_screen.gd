class_name DungeonScreen
extends Screen
## Four daily dungeons, one for every resource. Pick one, pick a level, go in.

const ICONS := {"yarn": "yarn", "buttons": "button", "xp": "star", "treats": "cookie"}
const FACES := {"cave": "goldpom", "vault": "mimic", "meteor": "star", "picnic": "ant"}

var picked := "cave"
var tier := 1
var cards := {}
var clock: Label
var name_: Label
var words: Label
var level: Label
var stars: Stars
var lent: HBoxContainer
var pay: Label
var pay_icon: TextureRect
var less: Btn
var more: Btn
var go: Btn
var sweep: Btn
var more_runs: Control
var one_more := {}


func build() -> void:
	dim(0.55)
	clock = Kit.text("", 34, Kit.SOFT)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 20)
	for id: String in Balance.TRIALS:
		var c := Card.new()
		c.id = id
		c.pressed.connect(func() -> void:
			Sound.play("tap")
			_pick(id)
			Kit.pulse(c, 0.06))
		cards[id] = c
		grid.add_child(c)
	name_ = Kit.text("", 50)
	words = Kit.wrap("", 34)
	words.custom_minimum_size = Vector2(860, 104)
	level = Kit.text("", 46, Kit.CORAL)
	level.custom_minimum_size.x = 250
	stars = Stars.new()
	less = Btn.make("<", "", Kit.LINEN, Vector2(110, 110), 48)
	more = Btn.make(">", "", Kit.LINEN, Vector2(110, 110), 48)
	less.pressed.connect(_step.bind(-1))
	more.pressed.connect(_step.bind(1))
	lent = Kit.row([], 14)
	pay_icon = Kit.pic(null, 84)
	pay = Kit.text("", 50)
	var a := Kit.col([Kit.text(T.t("lent"), 32, Kit.SOFT), lent], 2)
	var b := Kit.col([Kit.text(T.t("up_to"), 32, Kit.SOFT), Kit.row([pay_icon, pay], 10)], 2)
	for x: Control in [a, b]:
		x.custom_minimum_size.x = 400
	go = Btn.make(T.t("enter"), "", Kit.CORAL, Vector2(420, 140), 52)
	go.sound = "patch"
	go.pressed.connect(func() -> void:
		if not main.turning and Save.trial_left(picked, Save.today()) > 0:
			var id := picked
			var t := tier
			main.turn(func() -> void: main.begin_trial(id, t)))
	sweep = Btn.make(T.t("sweep"), "", Kit.TEAL, Vector2(420, 140), 52)
	sweep.pressed.connect(func() -> void:
		var got: Dictionary = Save.trial_sweep(picked, tier, Save.today())
		if not got.is_empty():
			got.swept = true
			main.show_loot(got))
	for how in ["clip", "free"]:
		one_more[how] = Btn.clip(how, T.t("one_more"), "", Vector2(520, 140), 50)
		one_more[how].pressed.connect(_one_more)
	more_runs = Kit.row(one_more.values(), 0)
	var card := Cloth.new(Kit.LINEN, Color("#D98A6C"), 60.0, 40)
	card.custom_minimum_size = Vector2(980, 0)
	card.add_child(Kit.col([Kit.text(T.t("daily_t"), 60), clock, grid, Kit.gap(2), name_, words, Kit.row([less, Kit.col([level, stars], 0), more], 30), Kit.row([a, b], 20), Kit.row([go, sweep, more_runs], 28)], 12))
	var back := Btn.make("<", "", Kit.LINEN, Vector2(150, 150), 60)
	back.pressed.connect(func() -> void: main.home())
	column(20.0).add_child(Kit.col([card, Kit.row([back])], 30))
	_pick(picked)
	deal([card, back], 0.1)


func _pick(id: String) -> void:
	picked = id
	tier = Save.trial_top(id)
	_show()


func _step(d: int) -> void:
	tier = clampi(tier + d, 1, Balance.TRIAL_TIERS)
	_show()


func _process(_dt: float) -> void:
	var s := Save.until_tomorrow()
	clock.text = T.t("daily_in", [s / 3600, s / 60 % 60])


func _show() -> void:
	var day := Save.today()
	for c: Card in cards.values():
		c.on = c.id == picked
		c.left = Save.trial_left(c.id, day)
		c.queue_redraw()
	var gives: String = Balance.TRIALS[picked].gives
	var is_open := tier <= Save.trial_top(picked)
	var runs := Save.trial_left(picked, day)
	var best := Save.trial_best(picked, tier)
	name_.text = T.t(picked)
	words.text = T.t(picked + "_d") if is_open else T.t("tier_lock")
	level.text = T.t("tier", tier)
	stars.have = best
	stars.queue_redraw()
	less.modulate.a = 1.0 if tier > 1 else 0.0
	more.modulate.a = 1.0 if tier < Balance.TRIAL_TIERS else 0.0
	for n in lent.get_children():
		n.queue_free()
	var perks := Balance.trial_perks(picked, day)
	for id: String in perks:
		lent.add_child(Kit.pic(Kit.icon(Balance.PERKS[id].icon), 84))
	pay_icon.texture = Kit.icon(ICONS[gives])
	pay.text = str(Balance.trial_full(picked, tier))
	go.words(T.t("enter") if runs > 0 else T.t("no_runs"))
	go.disabled = runs < 1 or not is_open
	go.paint(Kit.CORAL)
	sweep.visible = best >= 3 and runs > 0
	var how: String = Shop.offer(picked) if runs < 1 and is_open else ""
	for k: String in one_more:
		one_more[k].visible = k == how
	more_runs.visible = how != ""
	go.visible = how == ""


func _one_more() -> void:
	var id := picked
	if await Shop.claim(id) and is_inside_tree():
		Sound.play("reveal1")
		_pick(id)
		Kit.pulse(cards[id], 0.12)


class Stars:
	extends Control
	var have := 0

	func _ready() -> void:
		custom_minimum_size = Vector2(230, 60)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in 3:
			Kit.star(self, Vector2(size.x / 2.0 + (i - 1) * 66, 30), 23, Color("#FFC93C") if i < have else Color("#EADCC2"), Color("#B9822B") if i < have else Color("#D3C2A2"))


class Card:
	extends Button
	var id := ""
	var on := false
	var left := 0

	func _ready() -> void:
		custom_minimum_size = Vector2(440, 250)
		focus_mode = FOCUS_NONE
		for s in ["normal", "hover", "pressed", "disabled", "focus"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		var face := Kit.pic(Kit.icon(FACES[id]), 156)
		face.position = Vector2(16, 18)
		face.size = Vector2(156, 156)
		add_child(face)
		var gives: String = Balance.TRIALS[id].gives
		var goods := Kit.pic(Kit.icon(ICONS[gives]), 72)
		goods.position = Vector2(190, 38)
		goods.size = Vector2(72, 72)
		add_child(goods)
		var g := Kit.text(T.t("goods_" + gives), 34 if T.t("goods_" + gives).length() < 9 else 23, Color("#FFF8E8"), false)
		g.position = Vector2(268, 48)
		g.size = Vector2(166, 52)
		add_child(g)
		var n := Kit.text(T.t(id), 38, Color("#FFF8E8"))
		n.position = Vector2(12, 178)
		n.size = Vector2(416, 60)
		add_child(n)

	func _draw() -> void:
		var c := Color({"cave": "#C25A50", "vault": "#8A6338", "meteor": "#3A6280", "picnic": "#6F9A4E"}[id])
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(44)
		s.bg_color = c if left > 0 else c.lerp(Color("#B9A990"), 0.6)
		if on:
			s.set_border_width_all(10)
			s.border_color = Color("#FFD75A")
		draw_style_box(s, Rect2(Vector2.ZERO, size))
		var r := Rect2(17, 17, size.x - 34, size.y - 34)
		var st := Color(1, 0.97, 0.88, 0.5)
		for e: Array in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.position.x, r.end.y), r.end]]:
			draw_dashed_line(e[0] + Vector2(26, 0), e[1] - Vector2(26, 0), st, 4.0, 14.0, true, true)
		for e: Array in [[r.position, Vector2(r.position.x, r.end.y)], [Vector2(r.end.x, r.position.y), r.end]]:
			draw_dashed_line(e[0] + Vector2(0, 26), e[1] - Vector2(0, 26), st, 4.0, 14.0, true, true)
		for i in Balance.TRIAL_RUNS:  # runs left today
			var p := Vector2(214 + i * 46, 142)
			draw_circle(p, 17, Color(0.2, 0.12, 0.08, 0.35), true, -1.0, true)
			if i < left:
				draw_circle(p, 12, Color("#FFF8E8"), true, -1.0, true)
