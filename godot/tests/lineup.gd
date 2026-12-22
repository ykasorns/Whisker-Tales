extends SceneTree
# Renders a contact sheet of the models: godot --path . -s tests/lineup.gd -- out.png yaw name...
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var names := a.slice(2)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#a9b98a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#cfd6f0")
	env.ambient_light_energy = 0.4
	var we := WorldEnvironment.new(); we.environment = env; root.add_child(we)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-52, -38, 0); sun.light_energy = 0.7
	sun.light_color = Color("#fff0d8"); sun.shadow_enabled = true; root.add_child(sun)
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/plush.gdshader")
	var cols := int(ceil(sqrt(names.size() * 1.6)))
	for i in names.size():
		var n: Node3D = load("res://models/%s.glb" % names[i]).instantiate()
		n.position = Vector3((i % cols - (cols - 1) / 2.0) * 1.9, 0, (i / cols) * 2.2)
		n.rotation_degrees.y = float(a[1])
		for m in n.find_children("*", "MeshInstance3D", true, false): m.material_override = mat
		root.add_child(n)
	var cam := Camera3D.new(); root.add_child(cam)
	var rows := ceili(names.size() / float(cols))
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(cols * 1.9 / 1.5, rows * 2.0) + 0.3
	cam.rotation_degrees.x = -32
	cam.position = Vector3(0, 0.55, (rows - 1) * 1.1) + cam.basis.z * 12
	for i in 6: await process_frame
	root.get_texture().get_image().save_png(a[0])
	quit()
