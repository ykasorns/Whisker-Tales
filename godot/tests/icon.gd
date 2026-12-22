extends SceneTree
# App icon and store feature art, posed with the real models: -s tests/icon.gd
func _init() -> void:
	for job in [["icon", Vector2i(1024, 1024), true], ["icon_fg", Vector2i(864, 864), false], ["feature", Vector2i(1024, 500), true]]:
		var vp := SubViewport.new(); vp.size = job[1]; vp.own_world_3d = true; vp.transparent_bg = not job[2]
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Viewport.MSAA_8X
		root.add_child(vp)
		var ar := Arena.new(); vp.add_child(ar)
		await process_frame
		if job[2]: ar.set_theme("meadow", 5)
		else:
			var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0, 0, 0, 0)
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("#C6D3EE"); env.ambient_light_energy = 0.4
			var we := WorldEnvironment.new(); we.environment = env; ar.add_child(we)
			var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-54, -36, 0); sun.light_energy = 0.72; sun.light_color = Color("#FFF0D2"); ar.add_child(sun)
		var m := Puppet.make("mochi"); Arena.dress(m, {"scarf": "#2FA6A0"}); m.position = Vector3(0, 0, 1.0); ar.add_child(m)
		for i in 60: m.tick(1.0 / 60.0, Vector2.ZERO, Vector2(0.12, 1))
		m.time = 1.0; m.throw_t = 0.0; m._pose(0, 0, "win"); m.parts["eyes"].scale.y = 1.0
		m.turn_part("head", Vector3(-0.1, 0, -0.12)); m.turn_part("arm_l", Vector3(0.1, 0, 0.12))
		var y := Puppet.make("yarn", Color("#F0634F")); ar.add_child(y)
		if job[0] == "feature":
			m.position = Vector3(-1.45, 0, 1.6)
			y.position = Vector3(0.75, 0.3, 2.2); y.scale = Vector3.ONE * 1.2
			var f := [["pompom", Vector3(0.9, 0, 0.6)], ["beetle", Vector3(2.1, 0, 0.9)], ["sock", Vector3(3.1, 0, 0.5)], ["tangle", Vector3(2.3, 0, -1.6)]]
			for q in f:
				var p := Puppet.make(q[0]); p.position = q[1]; ar.add_child(p)
				for i in 40: p.tick(1.0 / 60.0, Vector2.ZERO, Vector2(-0.35, 1))
			ar.cam.keep_aspect = Camera3D.KEEP_HEIGHT; ar.cam.fov = 26; ar.cam.rotation_degrees = Vector3(-17, 0, 0); ar.cam.position = Vector3(0.6, 0.85, 0.8) + ar.cam.basis.z * 6.6
		else:
			y.position = Vector3(0.5, 0.42, 1.62); y.scale = Vector3.ONE * 1.15; y.rotation_degrees = Vector3(20, 30, 10)
			ar.cam.keep_aspect = Camera3D.KEEP_HEIGHT; ar.cam.fov = 20; ar.cam.rotation_degrees = Vector3(-10, 0, 0)
			ar.cam.position = Vector3(0.05, 0.92, 1.0) + ar.cam.basis.z * (4.9 if job[2] else 7.6)
		ar.set_process(false)
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8)
		if job[0] == "icon": im.resize(512, 512, Image.INTERPOLATE_LANCZOS); im.save_png("res://icon.png")
		elif job[0] == "icon_fg": im.resize(432, 432, Image.INTERPOLATE_LANCZOS); im.save_png("res://assets/icon_fg.png")
		else: im.convert(Image.FORMAT_RGB8); im.save_png("res://store/feature_raw.png")
		vp.free()
	quit()
