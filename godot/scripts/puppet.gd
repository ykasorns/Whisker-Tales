class_name Puppet
extends Node3D
## A plush model moved like a hand puppet: hops, squashes, leans, and its loose
## parts (head, ears, arms, tail, wings) lag behind on springs.

const PLUSH := preload("res://shaders/plush.gdshader")

var kind := ""
var parts := {}
var rest := {}
var mat: ShaderMaterial
var hat_mat: ShaderMaterial
var body_h := 0.0
var phase := 0.0
var time := randf() * 9.0
var yaw := 0.0
var lean := Vector2.ZERO  # forward, side
var lean_v := Vector2.ZERO
var squash := 0.0  # + tall, - flat
var squash_v := 0.0
var lag := Vector3.ZERO  # head and ears trail the motion
var lag_v := Vector3.ZERO
var last_v := Vector2.ZERO
var pop := 1.0  # 0 lying flat in the page, 1 standing
var pop_v := 0.0
var flash := 0.0
var flash_color := Color.WHITE
var lift := 0.0
var gait := 1.0
var throw_t := 0.0
var base_scale := 1.0
var root: Node3D
var limp := 0.0
var still := false  # reduced motion
var flying := false
var hop := 0.0  # height of a leap
var act := ""  # what the foe is doing, for parts that open and spin
var act_was := ""
var spin := 0.0


static func make(model: String, tint := Color.WHITE) -> Puppet:
	var p := Puppet.new()
	p.kind = model
	p.root = (load("res://models/%s.glb" % model) as PackedScene).instantiate()
	p.add_child(p.root)
	p.mat = ShaderMaterial.new()
	p.mat.shader = PLUSH
	p.mat.set_shader_parameter("tint", tint)
	for m: MeshInstance3D in p.root.find_children("*", "MeshInstance3D", true, false):
		m.material_override = p.mat
		p.parts[String(m.name)] = m
		p.rest[String(m.name)] = m.position
	return p


func paint(part: String, tint: Color) -> void:
	if parts.has(part):
		var m := mat.duplicate() as ShaderMaterial
		m.set_shader_parameter("tint", tint)
		m.set_shader_parameter("dye", Color(1, 1, 1, 0))
		parts[part].material_override = m


## The whole puppet knitted from another yarn. The eyes stay as they are.
func dye(c: Color) -> void:
	mat.set_shader_parameter("dye", Color(c, 0.85))
	paint("eyes", Color.WHITE)


func wear(model: String, to := "head") -> void:
	var old := parts.get("worn") as Node3D
	if old:
		old.queue_free()
		parts.erase("worn")
	if model == "":
		return
	if hat_mat == null:
		hat_mat = mat.duplicate()  # its own cloth: a dyed Mochi does not dye the hat
		hat_mat.set_shader_parameter("dye", Color(1, 1, 1, 0))
	var h: Node3D = (load("res://models/%s.glb" % model) as PackedScene).instantiate()
	for m: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false):
		m.material_override = hat_mat
		m.position = Vector3(-0.02, 0.36, 0.2) if model == "bow" else Vector3.ZERO
	parts[to].add_child(h)
	parts["worn"] = h


func hit(color := Color.WHITE, amount := 1.0) -> void:
	flash = amount
	flash_color = color
	squash_v -= 9.0 * amount


func jump_in() -> void:
	pop = 0.0
	pop_v = 0.0


func turn_part(n: String, r: Vector3) -> void:
	if parts.has(n):
		parts[n].rotation = r


func tick(dt: float, v: Vector2, face: Vector2, state := "") -> void:
	time += dt
	var sp := v.length()
	# standing up out of the page, like a pop-up book
	pop_v += ((1.0 - pop) * 190.0 - pop_v * 15.0) * dt
	pop += pop_v * dt
	# turn toward where it looks
	if face.length() > 0.01:
		yaw = lerp_angle(yaw, atan2(face.x, face.y), 1.0 - exp(-14.0 * dt))
	# walking is hopping from foot to foot
	var moving := clampf(sp / 2.5, 0.0, 1.0)
	phase += dt * (5.5 + sp * 1.7) * (1.0 if moving > 0.05 else 0.0) * gait
	if moving <= 0.05:
		phase = lerpf(phase, roundf(phase / PI) * PI, 1.0 - exp(-12.0 * dt))
	var up := absf(sin(phase)) * moving
	# springs
	var acc := (v - last_v) / maxf(dt, 0.001)
	last_v = v
	var fwd := Vector2(sin(yaw), cos(yaw))
	var want := Vector2(clampf(acc.dot(fwd) * 0.006 + sp * 0.028, -0.4, 0.45), clampf(acc.dot(fwd.orthogonal()) * 0.005, -0.35, 0.35))
	lean_v += ((want - lean) * 160.0 - lean_v * 16.0) * dt
	lean += lean_v * dt
	squash_v += (-squash * 260.0 - squash_v * 15.0) * dt
	squash = clampf(squash + squash_v * dt, -0.45, 0.5)
	var pull := Vector3(-lean_v.x * 0.05, cos(phase) * 0.05 * moving, lean_v.y * 0.05)
	lag_v += ((pull - lag) * 90.0 - lag_v * 9.0) * dt
	lag += lag_v * dt
	flash = maxf(0.0, flash - dt * 7.0)
	mat.set_shader_parameter("flash", Color(flash_color, minf(flash, 1.0) * 0.85))
	if hat_mat:
		hat_mat.set_shader_parameter("flash", Color(flash_color, minf(flash, 1.0) * 0.85))
	throw_t = maxf(0.0, throw_t - dt * 4.5)
	limp = minf(1.0, limp + dt * 3.0) if state == "lose" else 0.0

	var breathe := sin(time * 2.6) * 0.018 * (1.0 - moving)
	var tall := 1.0 + squash + breathe + (up - 0.4) * 0.09 * moving
	var wide := 1.0 / sqrt(maxf(tall, 0.3))
	var p := clampf(pop, 0.0, 1.35)
	root.scale = Vector3(wide, tall, wide) * base_scale * minf(1.0, 0.25 + p)
	root.position.y = lift + hop + up * 0.17 * base_scale
	root.rotation = Vector3(lean.x - (1.0 - p) * 1.45, 0.0, -lean.y + sin(phase) * 0.07 * moving)
	rotation.y = yaw
	_pose(up, moving, state)


func _pose(_up: float, moving: float, state: String) -> void:
	var s := sin(phase)
	turn_part("head", Vector3(-0.16 + lag.x * 1.6 - lean.x * 0.5, 0.0, lag.z * 1.2 + sin(time * 1.7) * 0.02))
	turn_part("ear_l", Vector3(lag.x * 2.4 + lag.y, 0, lag.z * 1.5 - 0.05 + maxf(0.0, sin(time * 0.9) - 0.96) * 6.0))
	turn_part("ear_r", Vector3(lag.x * 2.4 + lag.y, 0, lag.z * 1.5 + 0.05))
	turn_part("foot_l", Vector3(s * 0.75 * moving, 0, 0))
	turn_part("foot_r", Vector3(-s * 0.75 * moving, 0, 0))
	turn_part("hind_l", Vector3(-s * 0.75 * moving, 0, 0))
	turn_part("hind_r", Vector3(s * 0.75 * moving, 0, 0))
	if kind == "mochi":
		# blinks now and then, and squeezes the eyes shut when happy or hurt
		var b := fmod(time, 3.7)
		var shut := 1.0 - clampf(absf(b - 0.09) / 0.09, 0.0, 1.0) if b < 0.2 else 0.0
		if state == "win" or flash > 0.3:
			shut = 0.86
		if state == "lose":
			shut = 0.7
		parts["eyes"].scale.y = lerpf(parts["eyes"].scale.y, 1.0 - shut * 0.9, 0.5)
		var th := sin(clampf(throw_t, 0.0, 1.0) * PI) * 2.3
		turn_part("arm_r", Vector3(-s * 0.7 * moving - th, 0, -0.12 - th * 0.15))
		turn_part("arm_l", Vector3(s * 0.7 * moving, 0, 0.12))
		turn_part("tail", Vector3(lag.x * 2.0 + sin(time * 2.1) * 0.07, sin(time * 1.6) * 0.35 + lag.z * 3.0, 0))
		turn_part("scarf_end", Vector3(-lean.x * 1.2 - 0.05 + sin(time * 3.0) * 0.04, 0, lag.z * 3.0))
		if state == "win":
			turn_part("arm_r", Vector3(-2.7 + sin(time * 11.0) * 0.25, 0, -0.35))
			turn_part("arm_l", Vector3(-2.7 - sin(time * 11.0) * 0.25, 0, 0.35))
	elif parts.has("wing_l"):
		var fl := sin(time * float({"moth": 26.0, "bee": 38.0, "kite": 5.0, "crane": 9.0}.get(kind, 15.0))) * 0.75
		turn_part("wing_l", Vector3(0, -0.35 + fl, 0))
		turn_part("wing_r", Vector3(0, 0.35 - fl, 0))
		if kind != "dragonet":
			lift = 0.45 + sin(time * 3.0) * 0.09
	elif parts.has("leg0_l"):
		for i in 3:
			var q := sin(phase * 1.6 + i * 2.1) * 0.5 * moving
			turn_part("leg%d_l" % i, Vector3(0, q, 0))
			turn_part("leg%d_r" % i, Vector3(0, q, 0))
	elif kind == "tangle":
		turn_part("ends", Vector3(sin(time * 5.0) * 0.12, 0, cos(time * 4.0) * 0.12))
	elif kind == "wolf":
		turn_part("tail", Vector3(sin(time * 4.0) * 0.12, sin(time * 2.4) * 0.3, 0))
	elif flying:
		lift = 0.4 + sin(time * 2.4 + rest.size()) * 0.1
	if kind != "mochi":
		_extra(moving, s)
	if state == "lose":  # flops over backwards
		root.rotation.x = lerpf(root.rotation.x, -1.35, clampf(limp, 0.0, 1.0))
		root.position.y += 0.12 * limp
	if state == "tell":  # shaking with anger before a big move
		root.position.x = sin(time * 60.0) * 0.045
		squash = lerpf(squash, -0.16, 0.2)
	else:
		root.position.x = 0.0


## Small touches that make each new toy move like itself.
func _extra(moving: float, s: float) -> void:
	var dt := get_process_delta_time()
	if kind != "wolf":
		turn_part("tail", Vector3(sin(time * 3.1) * 0.12, sin(time * 2.6) * 0.3 * (0.3 if flying or kind == "unraveler" else 1.0), 0))
	if parts.has("arm_l"):
		var wave := sin(time * 2.2) * 0.12
		var raised := 1.1 if act == "tell" and kind in ["gingerking", "scarecrow", "nutcracker", "unraveler", "octopus"] else 0.0
		turn_part("arm_l", Vector3(s * 0.5 * moving - raised, 0, wave + 0.05))
		turn_part("arm_r", Vector3(-s * 0.5 * moving - raised, 0, -wave - 0.05))
	match kind:
		"top":
			spin += dt * (16.0 if act == "dash" else 5.0)
			turn_part("body", Vector3(0, spin, 0))
			root.rotation.z += sin(time * 7.0) * 0.1
		"donut":
			spin = spin + dt * 11.0 if act == "dash" else lerp_angle(spin, 0.0, minf(1.0, dt * 9.0))
			turn_part("body", Vector3(0, 0, -spin))
		"robot":
			turn_part("key", Vector3(0, 0, time * 4.0))
		"jackbox":
			var out := 1.0 if act == "tell" else 0.0
			spin = lerpf(spin, out, 1.0 - exp(-16.0 * dt))
			parts["jack"].scale = Vector3(minf(1.0, 0.3 + spin), maxf(0.02, spin * (1.0 + sin(time * 9.0) * 0.06)), minf(1.0, 0.3 + spin))
			parts["jack"].visible = spin > 0.06
			turn_part("lid", Vector3(-spin * 1.9, 0, 0))
		"ant":
			parts["load"].visible = act == "carry"
		"mimic":
			var wide := 1.0 if act == "open" else (0.18 if act in ["leap", "rest"] else 0.0)
			spin = lerpf(spin, wide, 1.0 - exp(-13.0 * dt))
			turn_part("lid", Vector3(-spin * 1.05 - (absf(sin(time * 9.0)) * 0.1 if act == "open" else 0.0), 0, 0))
			parts["tongue"].visible = spin > 0.3
			turn_part("tongue", Vector3(sin(time * 5.0) * 0.12, sin(time * 3.7) * 0.22, 0))
		"ufo":
			turn_part("body", Vector3(0, sin(time * 1.4) * 0.35, sin(time * 2.0) * 0.12))
		"cobra":
			turn_part("head", Vector3(sin(time * 1.9) * 0.08, 0, sin(time * 1.4) * 0.14))
		"unraveler":
			turn_part("tail", Vector3(0, 0, time * 0.5))
