class_name ShopScreen
extends Screen
## Eight things with a plain price, no timers, no luck. Everything Mochi needs is also in the book.

var said := ""


func build() -> void:
	dim(0.55)
	Save.data.seen["shop"] = true
	Save.write()
	Shop.changed.connect(_again)
	Shop.bought.connect(func(_id: String) -> void:
		Sound.play("win")
		Sound.buzz(20))
	_lay(true)


func _again() -> void:
	main.arena.show_home(Save.look(), Balance.CHAPTERS[main.chapter % Balance.ENDLESS].boss, int(Save.data.won[main.chapter % Balance.ENDLESS]) > 0)
	_lay(false)


func _lay(first: bool) -> void:
	for c in get_children():
		if c != shade:
			c.queue_free()
	var kids := [Kit.text(T.t("shop"), 60)]
	kids.append(Kit.row([Kit.pic(Kit.icon("button"), 60), Kit.text(str(int(Save.data.buttons)), 42), Kit.gap(20), Kit.pic(Kit.icon("cookie"), 60), Kit.text(str(int(Save.data.treats)), 42)], 10))
	kids.append(_wide("noads", "bell", Color("#F9DFA8"), Color("#D98A6C"), Kit.CORAL))
	if Save.can_buy("welcome"):
		kids.append(_wide("welcome", "chest", Color("#DDEFE6"), Kit.TEAL, Kit.TEAL))
	kids.append(Kit.text(T.t("skins"), 32, Kit.SOFT))
	kids.append(Kit.row(Balance.SKINS.keys().map(_outfit), 18))
	kids.append(Kit.row([_lunch(), _basket("basket_s"), _basket("basket_l")], 18))
	kids.append(Kit.text(T.t("baskets_left", Save.baskets_left()), 28, Kit.SOFT))
	var again := Btn.make(T.t("restore"), "", Kit.LINEN, Vector2(520, 92), 36)
	again.pressed.connect(func() -> void:
		if not Shop.busy:
			var n: int = Shop.restore()
			said = T.t("restored", n) if n > 0 else T.t("restored_0")
			_lay(false))
	kids.append(Kit.row([again]))
	kids.append(Kit.text(said if said != "" else T.t("shop_note"), 28, Kit.TEAL if said != "" else Kit.SOFT))
	said = ""
	var card := Cloth.new(Kit.LINEN, Color("#D98A6C"), 60.0, 36)
	card.custom_minimum_size = Vector2(980, 0)
	card.add_child(Kit.col(kids, 13))
	var back := Btn.make("<", "", Kit.LINEN, Vector2(150, 140), 60)
	back.pressed.connect(func() -> void:
		if not Shop.busy:
			main.home())
	column(30.0).add_child(Kit.col([card, Kit.row([back])], 24))
	if first:
		deal([card, back], 0.1)


func _price(id: String, color: Color, w := 210.0) -> Btn:
	var b := Btn.make(Shop.price(id), "", color, Vector2(w, 104), 44)
	b.pressed.connect(func() -> void: Shop.buy(id))
	return b


func _goods(id: String, size_ := 60.0, words := 38) -> HBoxContainer:
	var g: Dictionary = Balance.GOODS[id]
	return Kit.row([Kit.pic(Kit.icon("button"), size_), Kit.text(str(g.buttons), words), Kit.pic(Kit.icon("cookie"), size_), Kit.text(str(g.treats), words)], 7)


func _wide(id: String, icon: String, cloth: Color, stitch: Color, btn: Color) -> Control:
	var c := Cloth.new(cloth, stitch, 48.0, 26)
	var mine := Save.owns(id)
	var second: Control
	if id == "noads":
		second = Kit.text(T.t("g_noads_on" if mine else "g_noads_d"), 30, Kit.SOFT, false)
	else:
		second = _goods(id)
		second.alignment = BoxContainer.ALIGNMENT_BEGIN
	var words := Kit.col([Kit.text(T.t("g_" + id), 46, Kit.INK, false), second], 2)
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	var right: Control = Kit.text(T.t("have_it"), 40, Kit.TEAL) if mine else _price(id, btn, 214)
	c.add_child(Kit.row([Kit.pic(Kit.icon(icon), 118), words] + ([] if mine and id == "noads" else [right]), 20))
	return c


func _card(kids: Array) -> Control:
	var c := Cloth.new(Color("#FFF8E8"), Color("#E5C9A2"), 44.0, 16)
	var k := Kit.col(kids, 4)
	k.custom_minimum_size.x = 256
	c.add_child(k)
	return c


func _outfit(id: String) -> Control:
	var doll := Doll.new()
	doll.id = id
	var b: Btn
	if Save.owns(id):
		var on: bool = Save.data.skin == id
		b = Btn.make(T.t("take_off" if on else "wear"), "", Kit.LINEN if on else Kit.SUN, Vector2(210, 104), 40)
		b.pressed.connect(func() -> void:
			Save.put_on("" if on else id)
			Sound.play("patch")
			_again())
	else:
		b = _price(id, Kit.CORAL)
	return _card([doll, Kit.text(T.t("g_" + id), 38), Kit.row([b])])


func _lunch() -> Control:
	var left := int(Save.data.meals)
	var b: Btn
	if left == 0:
		b = _price("lunch", Kit.TEAL)
	else:
		var ready_ := Save.meal_ready(Save.today())
		b = Btn.make(T.t("eat" if ready_ else "tomorrow"), "", Kit.SUN, Vector2(210, 104), 40)
		b.disabled = not ready_
		b.pressed.connect(func() -> void:
			if Save.eat(Save.today()):
				Sound.play("munch")
				_lay(false))
	return _card([Kit.text(T.t("g_lunch"), 34), _goods("lunch", 50, 32), Kit.text(T.t("meals_left", left) if left > 0 else T.t("per_meal"), 28, Kit.SOFT), Kit.row([b])])


func _basket(id: String) -> Control:
	var b := _price(id, Kit.TEAL)
	b.disabled = not Save.can_buy(id)
	return _card([Kit.text(T.t("g_" + id), 34), _goods(id, 50, 32), Kit.text(T.t("at_once") if not b.disabled else T.t("baskets_none"), 28, Kit.SOFT), Kit.row([b])])


## Mochi in the outfit, breathing and blinking.
class Doll:
	extends SubViewportContainer
	var id := ""
	var pup: Puppet

	func _ready() -> void:
		custom_minimum_size = Vector2(256, 250)
		stretch = true
		mouse_filter = MOUSE_FILTER_IGNORE
		var vp := SubViewport.new()
		vp.transparent_bg = true
		vp.own_world_3d = true
		vp.msaa_3d = Viewport.MSAA_4X
		add_child(vp)
		var env := Environment.new()
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0, 0, 0, 0)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color("#d8dcf0")
		env.ambient_light_energy = 0.45
		var we := WorldEnvironment.new()
		we.environment = env
		vp.add_child(we)
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-42, -34, 0)
		sun.light_energy = 0.75
		vp.add_child(sun)
		pup = Puppet.make("mochi")
		vp.add_child(pup)
		Arena.dress(pup, Balance.SKINS[id])
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 2.15
		vp.add_child(cam)
		cam.position = Vector3(0, 2.3, 6)
		cam.look_at(Vector3(0, 0.9, 0))

	func _process(dt: float) -> void:
		pup.tick(dt, Vector2.ZERO, Vector2(0.3, 1.0))
