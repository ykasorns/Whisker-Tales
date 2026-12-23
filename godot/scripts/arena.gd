class_name Arena
extends Node3D
## Shows a Fight: the page, the puppets, the yarn and everything that flies.

const CLOTH := {
	# the daily dungeons
	"cave": {"a": "#6A4A6E", "b": "#7B587C", "c": "#4B6E78", "thread": "#FBD9A8", "paper": "#8C5A6A", "table": "#3A2230", "sky": "#5B2F3C", "sun": "#FFD9A8", "amb": "#C79AC0", "sun_e": 0.6, "amb_e": 0.42,
		"props": ["skein", "reel", "skein", "lantern", "skein", "reel"], "bits": [], "cover": "#E3A24A"},
	"vault": {"a": "#7A5A3C", "b": "#8C6A48", "c": "#C2963F", "thread": "#FFE6A0", "paper": "#A98A63", "table": "#2C2320", "sky": "#4A372B", "sun": "#FFDCA0", "amb": "#A9A0CC", "sun_e": 0.6, "amb_e": 0.44,
		"props": ["stack", "pot", "stack", "lantern", "stack", "pot"], "bits": [], "cover": "#3E6F6A"},
	"meteor": {"a": "#2F5D73", "b": "#3B6F82", "c": "#5A4F93", "thread": "#FFE9A6", "paper": "#4F7487", "table": "#1D2438", "sky": "#274459", "sun": "#E8ECFF", "amb": "#8FB2E6", "sun_e": 0.56, "amb_e": 0.5,
		"props": ["crystal", "starlet", "pine", "crystal", "starlet", "rock"], "bits": [], "cover": "#E9B84E"},
	"picnic": {"a": "#86AFC4", "b": "#EFE6D3", "c": "#A9C7D2", "thread": "#FFF9EC", "paper": "#9DBB6C", "table": "#5E7F42", "sky": "#CFE6B8", "sun": "#FFF1D2", "amb": "#CBDDF2", "sun_e": 0.52, "amb_e": 0.32,
		"props": ["tree", "bush", "flower", "mushroom", "bush", "flower"], "bits": [], "cover": "#7A5236"},
	"meadow": {"a": "#86AE58", "b": "#9ABB68", "c": "#729F58", "thread": "#F7F2D6", "paper": "#EFDDBB", "table": "#6B4636", "sky": "#F2D9A8", "sun": "#FFF0D2", "amb": "#C6D3EE", "sun_e": 0.66, "amb_e": 0.34,
		"props": ["tree", "bush", "mushroom", "flower", "tree", "bush", "reel"], "bits": ["flower"]},
	"attic": {"a": "#4C5490", "b": "#5D62A6", "c": "#414A80", "thread": "#F2D891", "paper": "#C9BFD6", "table": "#2B2440", "sky": "#3A3159", "sun": "#FFD9A0", "amb": "#8E8FD6", "sun_e": 0.62, "amb_e": 0.46,
		"props": ["books", "lantern", "reel", "books", "lantern", "reel"], "bits": []},
	"winter": {"a": "#BFD6E6", "b": "#D3E3EE", "c": "#A9C7DC", "thread": "#E0685A", "paper": "#F2F4F6", "table": "#4D6885", "sky": "#C5DCEB", "sun": "#FFF3E2", "amb": "#B9CDF2", "sun_e": 0.44, "amb_e": 0.3,
		"props": ["pine", "snowman", "pine", "rock", "pine", "bush"], "bits": [], "cover": "#3E6F9A"},
	"beach": {"a": "#E2BD7C", "b": "#EACB92", "c": "#69B8C2", "thread": "#FFF8E6", "paper": "#E6CFA2", "table": "#2F7F93", "sky": "#BDE7EC", "sun": "#FFF2D4", "amb": "#B7DDF0", "sun_e": 0.5, "amb_e": 0.32,
		"props": ["palm", "castle", "parasol", "starfish", "palm", "rock", "castle"], "bits": ["starfish"], "cover": "#E9745C"},
	"bakery": {"a": "#E9A3B5", "b": "#F1C2C6", "c": "#BD8B64", "thread": "#FFF9F0", "paper": "#F0D6BC", "table": "#8A4F3C", "sky": "#FBDCD8", "sun": "#FFF0DE", "amb": "#E6CFEF", "sun_e": 0.46, "amb_e": 0.3,
		"props": ["cake", "gumdrop", "candycane", "cone", "candycane", "gumdrop"], "bits": [], "cover": "#6CBDB5"},
	"hollow": {"a": "#6B5B86", "b": "#7C6A94", "c": "#A8693E", "thread": "#F5B45E", "paper": "#8D7A9A", "table": "#2A2036", "sky": "#4A3558", "sun": "#FFC98A", "amb": "#9C86D2", "sun_e": 0.64, "amb_e": 0.44,
		"props": ["deadtree", "lamp", "grave", "deadtree", "lamp", "grave"], "bits": [], "cover": "#D9702E"},
	"toybox": {"a": "#D9695B", "b": "#EDBE55", "c": "#5B9FC4", "thread": "#FFF6E0", "paper": "#F3E6CC", "table": "#9A6A42", "sky": "#F4DDB0", "sun": "#FFF0D2", "amb": "#C3CFEE", "sun_e": 0.54, "amb_e": 0.34,
		"props": ["crayon", "blocks", "drum", "crayon", "blocks", "reel"], "bits": [], "cover": "#4C6FAF"},
	"desert": {"a": "#D9BE8E", "b": "#E4CDA0", "c": "#5FA79C", "thread": "#FFF0C8", "paper": "#F6E3C0", "table": "#7A3E2E", "sky": "#F9CB95", "sun": "#FFE6BA", "amb": "#D9B6D6", "sun_e": 0.6, "amb_e": 0.34,
		"props": ["saguaro", "pins", "pot", "saguaro", "rock", "pins"], "bits": [], "cover": "#2F8F87"},
	"sky": {"a": "#8FC4EC", "b": "#ABD6F4", "c": "#C6B8EC", "thread": "#FFFFFF", "paper": "#F7F7FF", "table": "#5C8FC4", "sky": "#CFE8FA", "sun": "#FFF6E6", "amb": "#C2CCF6", "sun_e": 0.48, "amb_e": 0.34,
		"props": ["tower", "cloud", "rainbow", "cloud", "tower", "cloud"], "bits": [], "cover": "#F0B94A"},
	"stars": {"a": "#2F2B63", "b": "#403A7E", "c": "#5A3F86", "thread": "#FFE28A", "paper": "#6E66A8", "table": "#15122E", "sky": "#231D4A", "sun": "#E8DCFF", "amb": "#8F86E6", "sun_e": 0.62, "amb_e": 0.52,
		"props": ["planet", "crystal", "starlet", "crystal", "planet", "starlet"], "bits": [], "cover": "#7C4FB0"},
}
const FLUFF := {"pompom": "#9A68B0", "beetle": "#EF6A57", "spool": "#5AA8D6", "sock": "#7CC7A8", "moth": "#EBC48A", "cushion": "#DB5346",
	"goldpom": "#F7C437", "ant": "#A9604A", "mimic": "#F0B93C",
	"tangle": "#E77A4A", "mothqueen": "#8E7BD6", "wolf": "#9AA6C0",
	"bee": "#F7C948", "snail": "#C9785A", "spider": "#7A5E92", "penguin": "#3E5375", "snowlet": "#F4F8FC", "crab": "#EF6F55", "jelly": "#F5A6CF", "puffer": "#F2C14B",
	"gummy": "#6CC24A", "donut": "#F58CB4", "cupcake": "#A8E2DC", "bat": "#6A4C93", "ghost": "#F3F0FA", "pumpkin": "#EF8A34", "robot": "#7FB3C9", "top": "#EF6A57", "jackbox": "#8A5FC0",
	"snake": "#E2A33A", "cactus": "#62A86A", "scorpion": "#8C4A6B", "crane": "#FBF8F0", "storm": "#6E7FA6", "balloon": "#EF6A57", "alien": "#7ED0A8", "ufo": "#B9C3D8", "comet": "#FFD75A",
	"octopus": "#8E5FB8", "gingerking": "#B9713A", "scarecrow": "#F0C24E", "nutcracker": "#C93B3B", "cobra": "#F2CE4E", "kite": "#E0483E", "unraveler": "#4B3F86"}
## What a shot looks like: model, tint, size, glow
const SHOTS := {"pin": ["pin", "#F7C948", 1.25, 0.25], "blade": ["needle", "#F4F8FF", 1.0, 0.25], "loop": ["yarn", "#F2A23C", 0.85, 0.25], "dust": ["yarn", "#FF8FB4", 0.8, 0.25],
	"web": ["yarn", "#FFFFFF", 0.95, 0.3], "snow": ["snowball", "#FFFFFF", 1.0, 0.25], "bubble": ["ball", "#9FE4F7", 1.3, 0.35], "candy": ["candy", "#FFFFFF", 1.05, 0.25], "bolt": ["bolt", "#FFDC55", 0.75, 0.5],
	"venom": ["ball", "#A6E04E", 1.05, 0.4], "orb": ["ball", "#F58CFF", 1.05, 0.6], "seed": ["ball", "#FFF3B0", 0.6, 0.5], "button": ["button", "#F3B23C", 0.95, 0.35]}

var fight: Fight
var theme := "meadow"
var hero: Puppet
var cam: Camera3D
var puppets := {}  # Foe -> Puppet
var dying: Array = []
var ball_nodes := {}
var shot_nodes := {}
var marks := {}
var zone_nodes := {}  # Zone -> {n, mark, fall}
var pals := {}  # Friend -> Puppet
var pick_nodes := {}  # Pick -> Node3D
var basket: Node3D  # the picnic, with its cookies in "cookies"
var shell: MeshInstance3D  # the shield
var needles: Array[Node3D] = []
var bars := {}
var thread_mesh := ImmediateMesh.new()
var snaps: Array = []  # {points, t}
var trail: Array[Vector3] = []
var fluff: MultiMeshInstance3D
var bits: Array = []
var labels: Array[Label3D] = []
var shake := 0.0
var freeze := 0.0
var zoom := 1.0
var time := 0.0
var world: Node3D
var font: Font
var outro := ""
var yarn := Color("#F0634F")  # the ball Mochi throws
var thread_node: MeshInstance3D
var still := false
var home := false
var guest: Puppet  # the chapter's boss, dozing behind Mochi at home
var home_state := ""
var portrait := 1.0


func _ready() -> void:
	cam = Camera3D.new()
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.fov = 28.0
	cam.current = true
	add_child(cam)
	var tm := MeshInstance3D.new()
	thread_node = tm
	tm.mesh = thread_mesh
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/thread.gdshader")
	tm.material_override = m
	tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(tm)
	fluff = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 7
	ball.rings = 4
	mm.mesh = ball
	mm.instance_count = 260
	mm.visible_instance_count = 0
	fluff.multimesh = mm
	var fm := StandardMaterial3D.new()
	fm.vertex_color_use_as_albedo = true
	fm.vertex_color_is_srgb = true
	fm.roughness = 1.0
	fm.emission_enabled = true
	fm.emission = Color(0.12, 0.12, 0.12)
	fluff.material_override = fm
	fluff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fluff)
	font = load("res://assets/fonts/Mali-Bold.ttf")
	for i in 18:
		var l := Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.font = font
		l.font_size = 72
		l.outline_size = 22
		l.pixel_size = 0.006
		l.render_priority = 5
		l.outline_render_priority = 4
		l.visible = false
		l.set_meta("t", 9.0)
		add_child(l)
		labels.append(l)


# --- the page ------------------------------------------------------------------

func set_theme(id: String, seed_ := 1) -> void:
	theme = id
	if world:
		world.queue_free()
	world = Node3D.new()
	add_child(world)
	var c: Dictionary = CLOTH[id]
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(c.sky)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(c.amb)
	env.ambient_light_energy = c.amb_e
	env.fog_enabled = true
	env.fog_light_color = Color(c.sky)
	env.fog_density = 0.0
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 24.0
	env.fog_depth_end = 44.0
	env.fog_density = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-54, -36, 0)
	sun.light_color = Color(c.sun)
	sun.light_energy = c.sun_e
	sun.shadow_enabled = true
	sun.shadow_blur = 1.6
	sun.shadow_opacity = 0.62
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 34.0
	world.add_child(sun)

	var page := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(12.4, 17.0)
	page.mesh = pm
	var gm := ShaderMaterial.new()
	gm.shader = preload("res://shaders/page.gdshader")
	gm.set_shader_parameter("quilt", load("res://assets/ground/%s.webp" % id))
	gm.set_shader_parameter("paper", Color(c.paper))
	page.material_override = gm
	world.add_child(page)
	# the book under it: pages, then a cloth cover, on a table
	_slab(Vector3(12.4, 0.5, 17.0), -0.255, Color(c.paper).darkened(0.12))
	_slab(Vector3(13.1, 0.18, 17.7), -0.6, Color(c.get("cover", "#B5483C")))
	var table := _slab(Vector3(90, 0.1, 90), -0.75, Color(c.table))
	var tm := ShaderMaterial.new()
	tm.shader = preload("res://shaders/table.gdshader")
	tm.set_shader_parameter("wood", Color(c.table).lightened(0.12))
	table.material_override = tm

	var r := RandomNumberGenerator.new()
	r.seed = seed_
	var a := Balance.ARENA + Vector2(1.0, 1.0)
	var props: Array = c.props
	var spots: Array[Vector3] = []
	for i in 7:  # both sides
		for s in [-1.0, 1.0]:
			spots.append(Vector3(s * (a.x + r.randf_range(0.0, 0.7)), 0, -a.y + 0.6 + i * 1.85 + r.randf_range(-0.4, 0.4)))
	for i in 6:  # behind
		spots.append(Vector3(-4.6 + i * 1.85 + r.randf_range(-0.3, 0.3), 0, -a.y - r.randf_range(0.2, 1.1)))
	for q in spots:
		var name_: String = props[r.randi() % props.size()]
		var size := r.randf_range(0.85, 1.25)
		if q.z > 3.0 and name_ in ["tree", "pine", "palm", "deadtree", "tower", "saguaro", "crayon", "cone", "candycane", "cake", "parasol"]:
			name_ = {"beach": "starfish", "sky": "cloud", "toybox": "blocks", "desert": "rock", "hollow": "grave"}.get(theme, props[1])  # nothing tall between the camera and Mochi
		_prop(name_, q, size, r)
	for i in 5 * c.bits.size():
		var side := 1.0 if r.randf() < 0.5 else -1.0
		_prop(c.bits[0], Vector3(side * r.randf_range(1.5, a.x - 0.9), 0, r.randf_range(-a.y + 1.4, a.y - 1.4)), 0.5, r)


func _slab(size: Vector3, y: float, col: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.position.y = y
	var sm := StandardMaterial3D.new()
	sm.albedo_color = col
	sm.roughness = 1.0
	sm.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.material_override = sm
	world.add_child(m)
	return m


func _prop(name_: String, at: Vector3, size: float, r: RandomNumberGenerator) -> void:
	var tint := Color.WHITE
	if name_ == "rock" and theme == "desert":
		tint = Color("#D9905C")
	elif name_ in ["flower", "reel", "rock"]:
		tint = [Color("#F7C948"), Color("#EF7F6B"), Color("#F6EFE0"), Color("#6CB8D9"), Color("#C48BD0")][r.randi() % 5]
	var n: Node3D = (load("res://models/%s.glb" % name_) as PackedScene).instantiate()
	var mat := ShaderMaterial.new()
	mat.shader = Puppet.PLUSH
	mat.set_shader_parameter("tint", tint)
	if name_ in ["lantern", "lamp", "crystal", "starlet"]:
		mat.set_shader_parameter("glow", 0.3)
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		m.material_override = mat
	n.position = at
	n.rotation.y = r.randf_range(-0.6, 0.6)
	n.scale = Vector3.ONE * size
	world.add_child(n)


# --- a fight begins ---------------------------------------------------------------

func show_fight(f: Fight, look := {}) -> void:
	clear()
	fight = f
	outro = ""
	yarn = Color(look.get("yarn", "#F0634F"))
	(thread_node.material_override as ShaderMaterial).set_shader_parameter("color", yarn if look.has("yarn") else Color(0.94, 0.39, 0.32))
	hero = Puppet.make("mochi")
	dress(hero, look)
	hero.yaw = PI
	add_child(hero)
	hero.position = p3(f.hero_pos)
	hero.jump_in()
	f.foe_spawned.connect(_on_spawn)
	f.foe_hit.connect(_on_hit)
	f.foe_died.connect(_on_died)
	f.ball_thrown.connect(_on_throw)
	f.ball_bounced.connect(_on_bounce)
	f.ball_done.connect(_on_ball_done)
	f.snapped.connect(_on_snap)
	f.shot_fired.connect(_on_shot)
	f.shot_gone.connect(func(s: Fight.Shot) -> void:
		if shot_nodes.has(s):
			shot_nodes[s].queue_free()
			shot_nodes.erase(s))
	f.hero_hurt.connect(func(_a: float) -> void:
		hero.hit(Color("#FF6A5A"))
		puff(p3(f.hero_pos, 0.7), Color("#F2A24C"), 10, 3.0)
		kick(0.5))
	f.hero_pounced.connect(func() -> void:
		hero.squash_v += 7.0
		puff(p3(f.hero_pos, 0.1), Color(CLOTH[theme].a).lightened(0.35), 8, 2.2))
	f.hero_revived.connect(func() -> void:
		puff(p3(f.hero_pos, 0.7), Color("#FFE9A8"), 40, 6.0)
		hero.jump_in()
		kick(0.6))
	f.boom.connect(_on_boom)
	f.zone_added.connect(_on_zone)
	f.zone_landed.connect(_on_zone_landed)
	f.zone_gone.connect(func(z: Fight.Zone) -> void:
		if zone_nodes.has(z):
			zone_nodes[z].n.queue_free()
			zone_nodes.erase(z))
	f.friend_acted.connect(_on_friend)
	f.foe_left.connect(_on_left)
	f.pick_added.connect(func(p: Fight.Pick) -> void:
		var n := _model("star", Color.WHITE if p.worth == 1 else Color("#FFB0C8"), 0.55)
		n.scale = Vector3.ONE * (0.8 if p.worth == 1 else 1.35)
		pick_nodes[p] = n)
	f.pick_gone.connect(func(p: Fight.Pick, taken: bool) -> void:
		puff(p3(p.pos, 0.5), Color("#FFE27A"), 14 if taken else 4, 4.2 if taken else 1.5)
		if pick_nodes.has(p):
			pick_nodes[p].queue_free()
			pick_nodes.erase(p))
	f.scored.connect(func(at: Vector2, n: int) -> void:
		if n > 1:
			number(p3(at, 1.6), "+%d" % n, "crit")
			puff(p3(at, 0.6), Color("#F7C437"), 24, 5.5))
	if f.rule == "guard":
		_picnic(f)
	f.hero_shielded.connect(func() -> void:
		puff(p3(f.hero_pos, 0.7), Color("#8FE3DA"), 22, 5.0)
		kick(0.25))
	f.hero_healed.connect(func(_a: float) -> void: puff(p3(f.hero_pos, 1.0), Color("#FF9DB0"), 5, 2.0))
	for q in f.friends:
		var pal := Puppet.make(q.id)
		pal.base_scale = 0.92
		pal.gait = 1.3
		pal.position = p3(q.pos)
		if q.lv >= Balance.PET_STAR:
			pal.wear("bow")
		add_child(pal)
		pal.jump_in()
		pals[q] = pal
	f.boss_phase.connect(func(b: Fight.Foe, _n: int) -> void:
		kick(0.7)
		puff(p3(b.pos, 1.0), Color(FLUFF[b.kind]), 26, 5.0))
	f.basket_changed.connect(_cookies)
	for i in f.rank("needles") + (1 if f.rank("needles") > 0 else 0):
		var n := _model("needle", Color.WHITE)
		needles.append(n)
	_camera(0.0, true)


## The basket in the middle, piled with cookies.
func _picnic(f: Fight) -> void:
	basket = _model("picnic", Color.WHITE, 0.05)
	for i in 10:
		var c := _model("cookie", Color.WHITE, 0.1)
		remove_child(c)
		basket.add_child(c)
		var ring := i < 6
		var a := i * TAU / (6.0 if ring else 4.0) + (0.0 if ring else 0.5)
		c.position = Vector3(cos(a), 0, sin(a)) * (0.4 if ring else 0.2) + Vector3(0, 0.4 if ring else 0.6, 0)
		c.rotation = Vector3(-0.5 + sin(i * 2.3) * 0.4, a, cos(i * 1.7) * 0.4)
		c.name = "c%d" % i
	_cookies(f.basket)


func _cookies(left: int) -> void:
	if basket == null:
		return
	for i in 10:
		basket.get_node("c%d" % i).visible = i < ceili(left / 2.0)
	basket.scale = Vector3(1.12, 0.86, 1.12)
	if fight and fight.time > 0.1:
		puff(Vector3(0, 0.8, 0), Color("#D9A05B"), 7, 2.8)


## Someone who got away, or was still here when the bell rang.
func _on_left(f: Fight.Foe) -> void:
	if puppets.has(f):
		puff(p3(f.pos, 0.5), Color(FLUFF[f.kind]), 10, 3.0)
		puppets[f].queue_free()
		puppets.erase(f)


static func dress(p: Puppet, look: Dictionary) -> void:
	if look.has("dye"):
		p.dye(Color(look.dye))
	p.wear(look.get("hat", ""))
	p.paint("scarf", Color(look.get("scarf", "#2FA6A0")))
	p.paint("scarf_end", Color(look.get("scarf", "#2FA6A0")))
	if look.get("mitt", "") != "":
		p.paint("arm_l", Color(look.mitt))
		p.paint("arm_r", Color(look.mitt))


# --- at home ----------------------------------------------------------------------

func show_home(look: Dictionary, boss: String, asleep: bool) -> void:
	clear()
	home = true
	outro = ""
	hero = Puppet.make("mochi")
	dress(hero, look)
	hero.position = Vector3(0, 0, 1.5)
	add_child(hero)
	hero.jump_in()
	var along: Array = look.get("friends", [])
	for i in along.size():  # friends who come along wait beside Mochi
		var id: String = along[i].id
		var pal := Puppet.make(id)
		pal.position = Vector3(-0.95 if i == 0 else 0.95, 0, 1.75)
		pal.yaw = 0.35 if i == 0 else -0.35
		if along[i].lv >= Balance.PET_STAR:
			pal.wear("bow")
		add_child(pal)
		pal.jump_in()
		pals[id] = pal
	guest = Puppet.make(boss)
	guest.position = Vector3(1.15, 0, -1.5)
	guest.yaw = -0.25
	add_child(guest)
	guest.jump_in()
	guest.pop_v = -3.0
	if not asleep:  # not met yet: only a shadow of who is waiting
		guest.mat.set_shader_parameter("tint", Color(0.3, 0.25, 0.42))
		guest.mat.set_shader_parameter("glow", 0.0)
	_camera_home(0.0, true)


func tick_home(dt: float) -> void:
	time += dt
	hero.tick(dt, Vector2.ZERO, Vector2(sin(time * 0.6) * 0.25, 1.0), home_state)
	guest.tick(dt, Vector2.ZERO, Vector2(-0.35, 1.0))
	for p: Puppet in pals.values():
		p.tick(dt, Vector2.ZERO, Vector2(-signf(p.position.x) * 0.35 + sin(time * 0.8 + p.position.x) * 0.2, 1.0), home_state)
	_fluff(dt)
	_camera_home(dt)


func _camera_home(dt: float, now := false) -> void:
	var at := Vector3(sin(time * 0.35) * 0.1, 0.72, 0.9)
	var k := 1.0 if now else 1.0 - exp(-6.0 * dt)
	cam.rotation_degrees = cam.rotation_degrees.lerp(Vector3(-15, sin(time * 0.35) * 1.2, 0), k)
	cam.position = cam.position.lerp(at + cam.basis.z * 7.6, k)
	cam.set_meta("look", Vector3.ZERO)


func clear() -> void:
	home = false
	if guest:
		guest.queue_free()
		guest = null
	if basket:
		basket.queue_free()
		basket = null
	for d: Dictionary in [puppets, ball_nodes, shot_nodes, marks, bars, pals, pick_nodes]:
		for n: Node in d.values():
			n.queue_free()
		d.clear()
	for d: Dictionary in zone_nodes.values():
		d.n.queue_free()
	zone_nodes.clear()
	if shell:
		shell.queue_free()
		shell = null
	for d in dying:
		d.p.queue_free()
	dying.clear()
	for n in needles:
		n.queue_free()
	needles.clear()
	snaps.clear()
	trail.clear()
	bits.clear()
	if hero:
		hero.queue_free()
		hero = null
	fight = null


func p3(v: Vector2, y := 0.0) -> Vector3:
	return Vector3(v.x, y, v.y)


func _model(name_: String, tint: Color, glow := 0.25) -> Node3D:
	var n: Node3D = (load("res://models/%s.glb" % name_) as PackedScene).instantiate()
	var mat := ShaderMaterial.new()
	mat.shader = Puppet.PLUSH
	mat.set_shader_parameter("tint", tint)
	mat.set_shader_parameter("glow", glow)
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		m.material_override = mat
	add_child(n)
	return n


# --- signals from the fight -----------------------------------------------------------

func _on_spawn(f: Fight.Foe) -> void:
	var p := Puppet.make(f.kind)
	p.base_scale = f.size
	p.gait = {"pompom": 0.9, "sock": 0.8, "beetle": 1.5}.get(f.kind, 1.0)
	p.position = p3(f.pos)
	p.yaw = atan2(f.dir.x, f.dir.y)
	p.jump_in()
	add_child(p)
	puppets[f] = p
	puff(p3(f.pos, 0.1), Color(CLOTH[theme].paper), 7 if not f.boss else 30, 2.4)
	if f.boss:
		kick(0.8)


func _on_hit(f: Fight.Foe, amount: float, kind: String) -> void:
	var p: Puppet = puppets.get(f)
	if p == null:
		return
	p.hit(Color("#FFF6E0") if kind != "burn" else Color("#FF9A4A"), (1.0 if kind in ["hit", "crit", "snap", "boom"] else 0.5) * (0.4 if f.boss else 1.0))
	if kind in ["hit", "crit"]:
		puff(p3(f.pos, 0.55), Color(FLUFF[f.kind]), 6, 3.2)
	if kind != "burn" and amount < 9999.0:
		number(p3(f.pos, 1.15 + 0.5 * float(f.boss) + (0.45 if kind == "snap" else 0.0)), str(roundi(amount)), kind)


func _on_died(f: Fight.Foe) -> void:
	var p: Puppet = puppets.get(f)
	if p == null:
		return
	puppets.erase(f)
	var away := f.push.limit_length(6.0) + (f.pos - fight.hero_pos).normalized() * 2.0
	dying.append({"p": p, "v": Vector3(away.x, 5.0, away.y), "t": 0.0, "spin": randf_range(-9, 9), "boss": f.boss})
	puff(p3(f.pos, 0.5), Color(FLUFF[f.kind]), 16 if not f.boss else 90, 4.6 if not f.boss else 8.0)
	if f.boss:
		kick(1.0)
		freeze = 0.18


func _on_throw(b: Fight.Ball) -> void:
	hero.throw_t = 1.0
	hero.squash_v += 2.5
	var n := _model("yarn", yarn)
	n.scale = Vector3.ONE * b.size
	ball_nodes[b] = n


func _on_bounce(b: Fight.Ball) -> void:
	if ball_nodes.has(b):
		ball_nodes[b].scale = Vector3(1.5, 0.6, 1.5) * b.size
	kick(0.1)


func _on_ball_done(b: Fight.Ball) -> void:
	if ball_nodes.has(b):
		ball_nodes[b].queue_free()
		ball_nodes.erase(b)
	hero.squash_v -= 2.0


func _on_snap(points: PackedVector2Array, links: int, _dmg: float) -> void:
	var pts: Array[Vector3] = [p3(fight.hero_pos, 0.55)]
	for q in points:
		pts.append(p3(q, 0.55))
	snaps.append({"pts": pts, "t": 0.0, "n": links})
	kick(0.12 + 0.1 * links)
	if links >= 3:
		freeze = maxf(freeze, 0.045)
	for q in points:
		puff(p3(q, 0.5), Color("#FFF1D6"), 3 + links, 3.0 + links * 0.5)


func _on_shot(s: Fight.Shot) -> void:
	var look: Array = SHOTS[s.kind]
	var n := _model(look[0], Color(look[1]), look[3])
	n.scale = Vector3.ONE * look[2] * maxf(1.0, s.r / 0.2)
	n.position = p3(s.pos, 0.45)
	shot_nodes[s] = n


func _on_boom(at: Vector2, _r: float) -> void:
	kick(0.4)
	for i in 5:
		puff(p3(at + Vector2.from_angle(i * 1.26) * 0.6, 0.3), [Color("#F7C948"), Color("#F0634F"), Color("#FFF1D6")][i % 3], 7, 5.0)


## A warning circle, and what is about to land in it.
func _on_zone(z: Fight.Zone) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = p3(z.pos, 0.025 + 0.0006 * (zone_nodes.size() % 12))
	var m := _flat("mark")
	m.mesh.size = Vector2.ONE * z.r * 2.0
	n.add_child(m)
	(m.material_override as ShaderMaterial).set_shader_parameter("shape", 0)
	if z.ours:
		(m.material_override as ShaderMaterial).set_shader_parameter("color", Color("#58C7E8"))
	var fall: Node3D = null
	var what: Array = {"lob": ["button", "#F3B23C", 1.2], "bolt": ["bolt", "#FFDC55", 1.7], "bomb": ["ball", "#4A3B5C", 1.7], "star": ["comet", "#FFFFFF", 1.0]}.get(z.kind, [])
	if theme == "bakery" and z.kind == "lob":
		what = ["ball", "#E0334C", 1.8]
	if not what.is_empty():
		fall = _model(what[0], Color(what[1]), 0.4)
		fall.scale = Vector3.ONE * what[2]
		remove_child(fall)
		n.add_child(fall)
		fall.visible = false
	zone_nodes[z] = {"n": n, "mark": m, "fall": fall}


func _on_zone_landed(z: Fight.Zone) -> void:
	if not zone_nodes.has(z):
		return
	var c: Color = {"puddle": Color("#A98BE8"), "fire": Color("#FF9A4A"), "slap": Color("#C79BE0"), "star": Color("#FFE27A"), "bolt": Color("#FFE98A")}.get(z.kind, Color(CLOTH[theme].paper))
	puff(p3(z.pos, 0.15), c, 3 if z.kind in ["fire", "slap", "puddle"] else 10, 2.0 + z.r * 2.0)
	if z.kind in ["lob", "bolt", "bomb", "stomp", "star"]:
		kick(0.16 if z.kind != "stomp" else 0.45)


func _zones(dt: float) -> void:
	for z: Fight.Zone in zone_nodes:
		var d: Dictionary = zone_nodes[z]
		var m := (d.mark as MeshInstance3D).material_override as ShaderMaterial
		m.set_shader_parameter("fill", clampf(z.t / maxf(z.delay, 0.01), 0.0, 1.0))
		if d.fall:
			var left := clampf((z.delay - z.t) / 0.5, 0.0, 1.0)
			d.fall.visible = z.t > z.delay - 0.5 and not z.landed
			d.fall.position = Vector3(left * 1.2, 0.3 + left * 7.0, -left * 1.6)
			d.fall.rotate_y(dt * 9.0)
		if z.landed:
			m.set_shader_parameter("shape", 2)
			m.set_shader_parameter("color", {"puddle": Color("#7F63C9"), "fire": Color("#FF8A3C")}.get(z.kind, Color("#FFF3D0")) if z.stay > 0.3 else Color("#FFF3D0"))
			if theme == "beach" and z.kind == "puddle":
				m.set_shader_parameter("color", Color("#D97DB4") if not (z.from and z.from.boss) else Color("#4B3A78"))
			m.set_shader_parameter("fill", clampf((z.t - z.delay) / maxf(z.stay, 0.01), 0.0, 1.0))


func _on_friend(p: Fight.Friend, at: Vector2, radius: float) -> void:
	var pal: Puppet = pals.get(p)
	if pal:
		pal.squash_v += 8.0
	var c: Color = {"seal": Color("#BFE6F7"), "turtle": Color("#8FE3DA"), "piglet": Color("#FF9DB0"), "owl": Color("#F2DEBB"), "dragonet": Color("#FF9A4A"), "starfox": Color("#FFE27A")}.get(p.id, Color("#FFF1D6"))
	var n := int(6 + radius * 5)
	for i in n:
		puff(p3(at + Vector2.from_angle(TAU * i / n) * radius * 0.6, 0.3), c, 1, 3.0)


func _friends(dt: float) -> void:
	for q: Fight.Friend in pals:
		var p: Puppet = pals[q]
		p.position = p3(q.pos)
		p.lift = sin(clampf(q.run / 0.26, 0.0, 1.0) * PI) * 0.5
		p.tick(dt, q.vel.limit_length(6.0) if outro == "" else Vector2.ZERO, q.dir if outro == "" else Vector2(0, 1), outro)
	if fight.shield > 0 and shell == null:
		shell = MeshInstance3D.new()
		var ball := SphereMesh.new()
		ball.radius = 0.95
		ball.height = 1.9
		shell.mesh = ball
		var sm := ShaderMaterial.new()
		sm.shader = preload("res://shaders/shell.gdshader")
		shell.material_override = sm
		shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shell)
	if shell:
		shell.visible = fight.shield > 0 and outro == ""
		shell.position = hero.position + Vector3(0, 0.75 + hero.lift, 0)


func _flat(shader: String) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = PlaneMesh.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/%s.gdshader" % shader)
	n.material_override = sm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


# --- little things that fly --------------------------------------------------------------

func kick(amount: float) -> void:
	if not still:
		shake = minf(1.0, shake + amount)


func puff(at: Vector3, color: Color, count: int, power: float) -> void:
	for i in count:
		if bits.size() >= 258:
			return
		var d := Vector3(randf_range(-1, 1), randf_range(0.2, 1.2), randf_range(-1, 1)).normalized()
		bits.append({"p": at + d * 0.1, "v": d * power * randf_range(0.35, 1.0), "s": randf_range(0.07, 0.17), "t": 0.0, "life": randf_range(0.45, 0.95),
			"c": color.lerp(Color.WHITE, randf() * 0.3), "to": null})


## Yarn bits that pop out and then run to Mochi.
func drop_yarn(at: Vector3, count: int) -> void:
	for i in count:
		if bits.size() >= 250:
			return
		bits.append({"p": at, "v": Vector3(randf_range(-2.4, 2.4), randf_range(3.5, 6), randf_range(-2.4, 2.4)), "s": 0.2, "t": 0.0, "life": 9.0, "c": Color("#F0634F").lerp(Color("#F7C948"), randf()), "to": true})


func number(at: Vector3, text: String, kind: String) -> void:
	var l: Label3D = labels[0]
	for q in labels:
		if q.get_meta("t") > l.get_meta("t"):
			l = q
	l.text = text
	l.modulate = {"snap": Color("#FFF3D9"), "crit": Color("#FFD34E"), "boom": Color("#FFB35A"), "static": Color("#FFE98A")}.get(kind, Color("#FFFFFF"))
	l.outline_modulate = {"snap": Color("#C93F37"), "crit": Color("#A84A12"), "boom": Color("#8A3A1A")}.get(kind, Color("#4A3426"))
	var size: float = {"snap": 1.25, "crit": 1.3, "boom": 1.0}.get(kind, 0.72)
	l.set_meta("t", 0.0)
	l.set_meta("size", size)
	for i in 3:  # hits that land together stack up: 9 and 9 must not read as 99
		for q in labels:
			var d: Vector3 = at - q.get_meta("at", Vector3.INF)
			if q != l and q.visible and q.get_meta("t") < 0.45 and absf(d.x) < 0.95 and absf(d.y) + absf(d.z) < 0.5:
				at.y = q.get_meta("at").y + 0.3 + 0.24 * (size + float(q.get_meta("size")))
	l.set_meta("at", at)
	l.visible = true


# --- every frame ----------------------------------------------------------------------------

## Wide windows (web, tablets) keep the same height of the page in view.
func fit(view: Vector2) -> void:
	if view.x / view.y > 0.62:
		cam.keep_aspect = Camera3D.KEEP_HEIGHT
		cam.fov = 43.0
	else:
		cam.keep_aspect = Camera3D.KEEP_WIDTH
		cam.fov = 28.0 if view.x / view.y > 0.48 else 29.5


func tick(dt_real: float) -> void:
	time += dt_real
	var dt := dt_real
	if freeze > 0.0:
		freeze -= dt_real
		dt *= 0.1
	if fight == null:
		return
	var run := fight.hero_vel
	hero.position = p3(fight.hero_pos)
	hero.lift = sin(clampf(fight.pounce_t / Balance.HERO.pounce_time, 0.0, 1.0) * PI) * 0.75
	var target := fight._nearest(fight.hero_pos, Balance.HERO.reach, [])
	var face := fight.hero_dir
	if target and run.length() < 0.6:
		face = target.pos - fight.hero_pos
	if outro == "win":
		face = Vector2(0, 1)
		run = Vector2.ZERO
	hero.tick(dt, run, face, outro)
	hero.visible = fight.safe <= 0.15 or outro != "" or fight.pounce_t > 0.0 or int(time * 16.0) % 3 > 0
	if run.length() > 3.0 and int(time * 9.0) != int((time - dt) * 9.0):
		puff(p3(fight.hero_pos, 0.06), Color(CLOTH[theme].b).lightened(0.3), 1, 1.1)

	for f: Fight.Foe in puppets:
		var p: Puppet = puppets[f]
		var before := p.position
		p.position = p3(f.pos)
		var v := Vector2(p.position.x - before.x, p.position.z - before.z) / maxf(dt, 0.004)
		if f.state == "pop" and f.t < 0.0:
			p.pop = 0.0
			p.pop_v = 0.0
		if Balance.FOES[f.kind].has("ai"):
			_show_state(f, p, dt)
		p.tick(dt, v.limit_length(7.0), f.dir, f.state if f.state in ["tell", "puff"] else "")
		if f.state == "puff":
			p.squash = lerpf(p.squash, 0.18 + 0.1 * sin(time * 30.0), 0.3)
		if f.kind == "tangle" and f.state == "dash":
			p.root.rotation.x = fmod(f.t * 11.0, TAU)
			p.root.position.y = 0.95 - 0.95 * cos(p.root.rotation.x)
			p.root.position.z = -0.95 * sin(p.root.rotation.x)
		elif f.kind == "tangle":
			p.root.position.z = 0.0
		p.mat.set_shader_parameter("tint", Color("#A9DDF5") if f.slow_t > 0.0 else (Color("#FFC9A8") if f.mark_t > 0.0 else Color.WHITE))
		_mark(f)
		_bar(f, p)
	for m: Variant in marks.keys():
		if not puppets.has(m):
			marks[m].queue_free()
			marks.erase(m)
	for m: Variant in bars.keys():
		if not puppets.has(m):
			bars[m].queue_free()
			bars.erase(m)

	for d: Dictionary in dying:
		d.t += dt
		d.v.y -= 17.0 * dt
		var p: Puppet = d.p
		p.position += d.v * dt
		if p.position.y < 0.0:
			p.position.y = 0.0
			d.v = Vector3(d.v.x * 0.4, -d.v.y * 0.35, d.v.z * 0.4)
			d.spin *= 0.4
		p.root.rotation.x -= absf(d.spin) * dt
		p.root.rotation.z += d.spin * dt * 0.4
		var life := 0.55 if not d.boss else 1.3
		p.scale = Vector3.ONE * clampf((life - d.t) / 0.25, 0.01, 1.0)
		if d.t >= life:
			puff(p.position + Vector3(0, 0.3, 0), Color("#FFF6E4"), 8 if not d.boss else 60, 3.0 if not d.boss else 8.0)
			if fight.kills > 0:
				drop_yarn(p.position + Vector3(0, 0.3, 0), 3 if not d.boss else 26)
			p.queue_free()
	dying = dying.filter(func(d: Dictionary) -> bool: return is_instance_valid(d.p) and not d.p.is_queued_for_deletion())

	if outro != "":  # the page is over: the yarn runs home
		for b: Fight.Ball in ball_nodes.keys():
			b.links.clear()
			b.points.clear()
			b.pos = b.pos.move_toward(fight.hero_pos, dt * 22.0)
			if b.pos.distance_to(fight.hero_pos) < 0.3:
				ball_nodes[b].queue_free()
				ball_nodes.erase(b)
	for b: Fight.Ball in ball_nodes:
		var n: Node3D = ball_nodes[b]
		n.position = p3(b.pos, 0.55)
		n.scale = n.scale.lerp(Vector3.ONE * b.size, 1.0 - exp(-14.0 * dt))
		n.rotate_object_local(Vector3(0.8, 0.5, 0).normalized(), dt * 16.0)
	for s: Fight.Shot in shot_nodes:
		var n: Node3D = shot_nodes[s]
		n.position = p3(s.pos, 0.45)
		n.rotation.y = atan2(s.vel.x, s.vel.y)
		if s.kind == "bolt":
			n.rotation = Vector3(-PI / 2.0, 0, 0)
			n.rotation.z = time * 8.0
		elif s.kind == "blade":
			n.rotation.y = time * 13.0
		elif s.kind == "button":
			n.rotation.y = time * 6.0
		elif s.kind in ["loop", "dust", "web", "snow", "candy"]:
			n.rotation.x = time * 7.0
	for i in needles.size():
		var q := fight.needle_pos(i)
		var a := fight.needle_a + TAU * i / needles.size()
		needles[i].position = p3(q, 0.55) - Vector3(cos(a + PI / 2), 0, sin(a + PI / 2)) * 0.45
		needles[i].rotation.y = -a + PI
	for q: Fight.Pick in pick_nodes:
		var n: Node3D = pick_nodes[q]
		n.position = p3(q.pos, maxf(0.0, -q.t) * 15.0 + 0.12 + absf(sin(time * 3.4 + q.pos.x)) * 0.16)
		n.rotation.y = sin(time * 2.2 + q.pos.y) * 0.6
		n.visible = q.life - q.t > 1.5 or int(time * 11.0) % 3 > 0
	if basket:
		basket.scale = basket.scale.lerp(Vector3.ONE, 1.0 - exp(-9.0 * dt))
	_zones(dt)
	_friends(dt)
	hero.mat.set_shader_parameter("tint", Color("#D9D3E6") if fight.web > 0.0 else Color.WHITE)
	_threads(dt)
	_fluff(dt)
	_numbers(dt_real)
	_camera(dt_real)


## Hiding, leaping, fading: what a foe's state looks like.
func _show_state(f: Fight.Foe, p: Puppet, dt: float) -> void:
	p.visible = f.state != "gone" or f.t < 0.12
	p.flying = Balance.FOES[f.kind].has("fly")
	p.act = f.state
	if f.state == "gone" and f.t < 0.1 and int(time * 40.0) % 2 == 0:
		puff(p3(f.pos, 0.6), Color(FLUFF[f.kind]), 3, 2.4)
	if f.state in ["fade", "tell"] and f.t <= dt * 1.5 and p.pop > 0.9 and Balance.FOES[f.kind].ai in ["phase", "blink"]:
		p.jump_in()
		puff(p3(f.pos, 0.5), Color(FLUFF[f.kind]), 8, 2.6)
	var high := 0.0
	if f.state == "leap":
		var air: float = Balance.FOES[f.kind].get("air", 0.62)
		high = sin(clampf(f.t / air, 0.0, 1.0) * PI) * (2.4 if f.boss else 1.7)
		if f.t <= dt * 1.5:
			p.squash_v += 9.0
	p.hop = lerpf(p.hop, high, 1.0 - exp(-40.0 * dt))
	if f.state == "rest" and p.act_was == "leap":
		p.squash_v -= 11.0
	p.act_was = f.state


func _mark(f: Fight.Foe) -> void:
	var d: Dictionary = Balance.FOES[f.kind]
	var ai: String = d.get("ai", "")
	var ring := f.kind == "cushion" or f.state == "puff"
	var on := (f.state == "tell" and f.kind != "spool") or (f.state == "puff" and f.kind != "wolf")
	if ai != "":
		ring = not Foes.lane(f)
		on = f.state == "tell" and (not ring or ai in ["ring", "ufo", "march"] or f.boss)
	if not on:
		if marks.has(f):
			marks[f].visible = false
		return
	if not marks.has(f):
		var n := MeshInstance3D.new()
		n.mesh = PlaneMesh.new()
		var sm := ShaderMaterial.new()
		sm.shader = preload("res://shaders/mark.gdshader")
		n.material_override = sm
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		marks[f] = n
	var m: MeshInstance3D = marks[f]
	var mat := m.material_override as ShaderMaterial
	m.visible = true
	if ring:
		m.mesh.size = Vector2(1, 1) * (f.r * 2.0 + 1.6)
		m.position = p3(f.pos, 0.02)
		m.rotation.y = 0.0
		mat.set_shader_parameter("shape", 0)
	else:
		var len_: float = {"beetle": 5.4, "tangle": 9.0, "mothqueen": 7.5, "wolf": 5.3}.get(f.kind, 5.5 if f.boss else clampf(d.get("v", 6.0) * d.get("dash", 0.7), 2.5, 6.5))
		m.mesh.size = Vector2(f.r * 1.9, len_)
		m.position = p3(f.pos + f.aim * len_ * 0.5, 0.02)
		m.rotation.y = atan2(f.aim.x, f.aim.y)
		mat.set_shader_parameter("shape", 1)
		mat.set_shader_parameter("ratio", len_)
	var whole: float = {"beetle": 0.75, "tangle": 0.9, "wolf": 0.6}.get(f.kind, Foes.TELL.get(f.move, d.get("tell", 0.8)))
	mat.set_shader_parameter("fill", clampf(f.t / whole, 0.0, 1.0))


func _bar(f: Fight.Foe, _p: Puppet) -> void:
	if f.boss or f.hp >= f.hp_max:
		return
	if not bars.has(f):
		var made := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.8, 0.13)
		made.mesh = q
		var sm := ShaderMaterial.new()
		sm.shader = preload("res://shaders/bar.gdshader")
		made.material_override = sm
		made.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(made)
		bars[f] = made
	var n: MeshInstance3D = bars[f]
	n.position = p3(f.pos, {"moth": 1.75, "ant": 1.2, "goldpom": 1.35, "sock": 1.45, "beetle": 0.95, "crab": 1.15, "jackbox": 1.75, "snake": 1.05, "ghost": 1.75, "cactus": 1.35, "scorpion": 1.35, "robot": 1.4}.get(f.kind, 1.7 if Balance.FOES[f.kind].has("fly") else 1.25) * f.size)
	n.global_basis = cam.global_basis
	(n.material_override as ShaderMaterial).set_shader_parameter("v", f.hp / f.hp_max)


func _ribbon(pts: PackedVector3Array, width: float, hot: float, alpha: float) -> void:
	if pts.size() < 2:
		return
	thread_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var run := 0.0
	var eye := cam.global_position
	for i in pts.size():
		var d := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var side := d.cross(eye - pts[i]).normalized() * width
		if i > 0:
			run += pts[i].distance_to(pts[i - 1])
		for s in 2:
			thread_mesh.surface_set_color(Color(hot, 0, 0, alpha))
			thread_mesh.surface_set_uv(Vector2(run, s))
			thread_mesh.surface_add_vertex(pts[i] + side * (1.0 if s == 0 else -1.0))
	thread_mesh.surface_end()


## A loose thread sags between its ends and ripples; a tight one is straight.
func _strand(from: Vector3, to: Vector3, slack: float, out: PackedVector3Array) -> void:
	var n := 9
	for i in n + 1:
		var k := i / float(n)
		var q := from.lerp(to, k)
		var w := sin(k * PI) * slack
		q.y -= w * 0.32
		q.x += sin(k * 9.0 + time * 15.0) * 0.1 * w
		q.z += cos(k * 7.0 + time * 13.0) * 0.1 * w
		if i > 0 or out.is_empty():
			out.append(q)


func _threads(dt: float) -> void:
	thread_mesh.clear_surfaces()
	for b: Fight.Ball in ball_nodes:
		var pts := PackedVector3Array()
		var from := p3(fight.hero_pos, 0.55)
		for i in b.links.size():
			var q := p3(b.points[i] if b.links[i].dead else b.links[i].pos, 0.55)
			_strand(from, q, 0.35 if b.back else 1.0, pts)
			from = q
		_strand(from, p3(b.pos, 0.55), 0.3, pts)
		_ribbon(pts, 0.045, 0.0, 1.0)
	for s: Dictionary in snaps:
		s.t += dt
		var k: float = s.t / 0.3
		var pts := PackedVector3Array()
		var mid := Vector3.ZERO
		for q: Vector3 in s.pts:
			mid += q
		mid /= s.pts.size()
		for i in s.pts.size():
			pts.append((s.pts[i] as Vector3).lerp(mid, minf(1.0, k * k) * 0.7))
		if s.pts.size() > 2:
			pts.append(pts[0])
		_ribbon(pts, lerpf(0.13, 0.02, k), clampf(1.4 - k * 1.6, 0.0, 1.0), clampf(1.5 - k * 1.5, 0.0, 1.0))
	snaps = snaps.filter(func(s: Dictionary) -> bool: return s.t < 0.3)


func _fluff(dt: float) -> void:
	var mm := fluff.multimesh
	var i := 0
	for b: Dictionary in bits:
		b.t += dt
		if b.to and b.t > 0.45 and hero:
			var goal := hero.position + Vector3(0, 0.6, 0)
			b.v = b.v.lerp((goal - b.p).normalized() * (8.0 + b.t * 9.0), 1.0 - exp(-9.0 * dt))
			if b.p.distance_to(goal) < 0.45:
				b.t = 99.0
		else:
			b.v.y -= (9.0 if b.to else 3.2) * dt
			if not b.to:
				b.v *= exp(-3.0 * dt)
		b.p += b.v * dt
		if b.p.y < 0.06:
			b.p.y = 0.06
			b.v.y = absf(b.v.y) * 0.4
		var s: float = b.s * (1.0 if b.to else 1.0 - pow(minf(b.t / b.life, 1.0), 2.0))
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(s, 0.001)), b.p))
		mm.set_instance_color(i, b.c)
		i += 1
	mm.visible_instance_count = i
	bits = bits.filter(func(b: Dictionary) -> bool: return b.t < b.life)


func _numbers(dt: float) -> void:
	for l in labels:
		if not l.visible:
			continue
		var t: float = l.get_meta("t") + dt
		l.set_meta("t", t)
		var size: float = l.get_meta("size")
		var pop := 1.0 + 0.7 * exp(-t * 16.0) * cos(t * 26.0)
		l.position = l.get_meta("at") + Vector3(0, 1.0 - pow(1.0 - minf(t / 0.7, 1.0), 3.0), 0) * 0.7
		l.scale = Vector3.ONE * size * pop
		var al := clampf((0.75 - t) / 0.25, 0.0, 1.0)
		l.modulate.a = al
		l.outline_modulate.a = al
		if t > 0.75:
			l.visible = false


func _camera(dt: float, snap_ := false) -> void:
	var h := fight.hero_pos if fight else Vector2.ZERO
	var want := Vector3(clampf(h.x * 0.6, -1.7, 1.7), 0.0, clampf(h.y * 0.62 - 0.4, -2.3, 2.6))
	var far := 1.0
	if fight:
		for f in fight.foes:
			if f.boss:  # keep both of them in the picture
				want = want.lerp(p3((h + f.pos) * 0.5) + Vector3(0, 0, -0.3), 0.75)
				far = clampf(maxf(absf(h.x - f.pos.x) / 4.4, absf(h.y - f.pos.y) / 7.5) + 0.35, 1.0, 1.3)
	if outro == "win":
		want = p3(h, -0.4) + Vector3(0, 0, 1.35)
	zoom = lerpf(zoom, 0.55 if outro == "win" else far, 1.0 - exp(-4.0 * dt))
	var look: Vector3 = want if snap_ else cam.get_meta("look", want).lerp(want, 1.0 - exp(-5.0 * dt))
	cam.set_meta("look", look)
	cam.rotation_degrees = Vector3(-56 + maxf(0.0, 1.0 - zoom) * 34.0, 0, 0)
	shake = maxf(0.0, shake - dt * 2.6)
	var s := shake * shake * 0.35
	var jolt := Vector3(sin(time * 71.0), sin(time * 83.0 + 1.0), 0) * s
	cam.position = look + cam.basis.z * 13.6 * zoom + cam.basis * jolt
