extends SceneTree
# Renders UI icons from the 3D models: -s tests/icons.gd
const TINT := {"yarn": "#F0634F", "button": "#F3B23C", "rock": "#8CC060", "mitt": "#EF7F6B", "needle": "#F4F8FF", "spring": "#F3B23C", "flake": "#BFE6F7", "bell": "#F3B23C", "pin": "#F7C948"}
const YAW := {"mitt": 10, "button": 15, "fish": -20, "moon": -15, "needle": 40, "chest": 0, "knot": 0, "wolf": 25, "star": 0, "cookie": 0, "mimic": 18, "mothqueen": 0, "tangle": 10}
func _init() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(512, 512); vp.transparent_bg = true; vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Viewport.MSAA_4X
	root.add_child(vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR; env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("#d8dcf0"); env.ambient_light_energy = 0.42
	var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-42, -34, 0); sun.light_energy = 0.7; sun.light_color = Color("#fff0d8"); vp.add_child(sun)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; vp.add_child(cam)
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/plush.gdshader")
	var jobs := []
	for n in ["yarn", "button", "heart", "chest", "spring", "flame", "flake", "knot", "paw", "rock", "needle", "fish", "bell", "bolt", "moon", "mitt", "hat_acorn", "hat_beanie", "hat_frog", "hat_witch", "hat_crown", "tangle", "mothqueen", "wolf", "octopus", "gingerking", "scarecrow", "nutcracker", "cobra", "kite", "unraveler", "chick", "mouse", "seal", "turtle", "piglet", "owl", "pup", "fennec", "dragonet", "starfox", "mimic", "goldpom", "star", "cookie", "ant", "picnic"]:
		if OS.get_cmdline_user_args().is_empty() or n in OS.get_cmdline_user_args(): jobs.append([n, n, TINT.get(n, "#FFFFFF")])
	var cloth := ["#CDB694", "#8CC060", "#4FB0D0", "#A873C8", "#F3B23C"]
	for i in 5 if OS.get_cmdline_user_args().is_empty() else 0:
		jobs.append(["mitt_%d" % i, "mitt", cloth[i]])
		jobs.append(["charm_%d" % i, ["button", "fish", "bell", "moon", "heart"][i], ["#CDB694", "#FFFFFF", "#4FB0D0", "#FFFFFF", "#FFFFFF"][i]])
		jobs.append(["scarf_%d" % i, "mochi", cloth[i]])
	for j in jobs:
		var n: Node3D = load("res://models/%s.glb" % j[1]).instantiate()
		mat.set_shader_parameter("tint", Color(j[2]) * (1.35 if j[0] in ["star", "goldpom", "cookie"] else 1.0))
		var box := AABB(); var first := true
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			if j[0].begins_with("scarf") and not String(m.name).begins_with("scarf"):
				m.mesh = null; continue
			m.material_override = mat
		vp.add_child(n)
		n.rotation_degrees.y = YAW.get(j[1], 20)
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			if m.mesh == null: continue
			var b: AABB = m.global_transform * m.get_aabb()
			box = b if first else box.merge(b); first = false
		cam.rotation_degrees = Vector3(-58 if j[0].begins_with("scarf") else -22, 0, 0)
		cam.size = box.size.length() * 1.02
		cam.position = box.get_center() + cam.basis.z * 10
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		var used := im.get_used_rect()
		var side := maxi(used.size.x, used.size.y) + 24
		var out := Image.create(side, side, false, Image.FORMAT_RGBA8)
		out.blit_rect(im, used, (Vector2i(side, side) - used.size) / 2)
		out.resize(224, 224, Image.INTERPOLATE_LANCZOS)
		out.save_png("res://assets/icons/%s.png" % j[0])
		n.free()
	quit()
