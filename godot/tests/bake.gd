extends SceneTree
# Bakes the quilted page of every chapter from shaders/ground.gdshader: -s tests/bake.gd [-- names]
const SIZE := Vector2(9.2, 12.6)
func _init() -> void:
	var src := (load("res://shaders/ground.gdshader") as Shader).code.replace("render_mode specular_disabled;", "render_mode unshaded;")
	src = src.substr(0, src.find("void light()"))
	var sh := Shader.new(); sh.code = src
	for id: String in Arena.CLOTH:
		if not OS.get_cmdline_user_args().is_empty() and not id in OS.get_cmdline_user_args(): continue
		var vp := SubViewport.new(); vp.size = Vector2i(1536, 2104); vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Viewport.MSAA_4X
		root.add_child(vp)
		var m := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = SIZE; m.mesh = pm
		var mat := ShaderMaterial.new(); mat.shader = sh; mat.set_shader_parameter("half_size", Balance.ARENA + Vector2(0.35, 0.35))
		for k in ["a", "b", "c", "thread", "paper"]: mat.set_shader_parameter(k, Color(Arena.CLOTH[id][k]))
		m.material_override = mat; vp.add_child(m)
		var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = SIZE.y; cam.rotation_degrees.x = -90; cam.position.y = 5; vp.add_child(cam)
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.save_webp("res://assets/ground/%s.webp" % id, true, 0.93)
		vp.free()
	quit()
