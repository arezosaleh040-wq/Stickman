extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const PLAYER_HOME_CENTER := Vector3(-40.0, 0.0, 40.0)
const INTERACTABLE_SCRIPT = preload("res://scripts/interactable.gd")
var day_clock := 0.22
var sun: DirectionalLight3D
var world_sky_material: ProceduralSkyMaterial
var world_environment_resource: Environment
var building_facade_materials: Array[StandardMaterial3D] = []
var clock_label: Label
var cloud_layers: Array[Node3D] = []
var wind_trees: Array[Node3D] = []
var flying_birds: Array[Dictionary] = []
var terrain_material: StandardMaterial3D
var asphalt_material: StandardMaterial3D
var bark_material: StandardMaterial3D
var plaster_material: StandardMaterial3D
var stone_material: StandardMaterial3D
var leaf_shader: Shader
var traffic_cars: Array[Dictionary] = []
var traffic_lights: Array[Dictionary] = []
var traffic_elapsed := 0.0
var traffic_dim_materials: Array[StandardMaterial3D] = []
var menu_root: Control
var loading_label: Label
var loading_bar: ProgressBar
var skin_preview_container: SubViewportContainer
var skin_preview_root: Node3D
var skin_preview_model: Node3D
var skin_preview_limbs: Array[Node3D] = []
var skin_preview_arms: Array[Node3D] = []
var skin_preview_arm_elbows: Array[Node3D] = []
var skin_preview_legs: Array[Node3D] = []
var skin_preview_leg_knees: Array[Node3D] = []
var skin_preview_parts: Dictionary = {}
var skin_preview_time := 0.0
var skin_preview_dragging := false
var skin_studio_panel: PanelContainer
var skin_name_input: LineEdit
var skin_details_label: Label

func _ready() -> void:
	# Keep a visible loading screen while the world is prepared.
	_create_startup_screen()
	_set_loading_progress(2, "STARTING STICKMAN")
	await get_tree().process_frame
	await get_tree().process_frame
	_set_loading_progress(5, "PREPARING CITY ENGINE")
	_create_environment()
	await get_tree().process_frame
	_create_surface_materials()
	await get_tree().process_frame
	_create_ground()
	await get_tree().process_frame
	_create_roads()
	await get_tree().process_frame

	# Phones have a tighter memory and GPU budget. Build the playable home
	# and nearby town first, and defer optional scenery that can stall startup.
	if OS.has_feature("mobile"):
		_set_loading_progress(35, "BUILDING THE CITY")
		await get_tree().process_frame
		_create_town()
		await get_tree().process_frame
		_set_loading_progress(72, "PREPARING YOUR HOME")
		_create_sample_interior()
		await get_tree().process_frame
		_create_player()
		_create_world_hud()
		await get_tree().process_frame
		_set_loading_progress(100, "WORLD READY")
		await get_tree().create_timer(0.25).timeout
		_show_main_menu()
		return

	_create_cloud_layers()
	await get_tree().process_frame
	_create_pedestrian_overpasses()
	await get_tree().process_frame
	_create_rolling_hills()
	_set_loading_progress(25, "LOADING TERRAIN AND ROADS")
	await get_tree().process_frame
	_create_walkable_staircases()
	await get_tree().process_frame
	_create_city_decor()
	await get_tree().process_frame
	_create_flying_birds()
	await get_tree().process_frame
	_create_park()
	_set_loading_progress(40, "BUILDING THE CITY")
	await get_tree().process_frame
	_create_parking_lot()
	await get_tree().process_frame
	_create_giant_forest()
	_set_loading_progress(65, "GENERATING THE GREAT FOREST")
	await get_tree().process_frame
	_create_landmarks()
	await get_tree().process_frame
	_create_courthouse()
	await get_tree().process_frame
	_create_city_services()
	await get_tree().process_frame
	_create_supermarket()
	await get_tree().process_frame
	_create_residents()
	await get_tree().process_frame
	_create_police_officer()
	await get_tree().process_frame
	_create_sample_interior()
	_set_loading_progress(82, "ADDING PEOPLE AND BUILDINGS")
	await get_tree().process_frame
	_create_traffic_system()
	await get_tree().process_frame
	_create_player()
	await get_tree().process_frame
	_create_world_hud()
	_set_loading_progress(100, "WORLD READY")
	await get_tree().create_timer(0.45).timeout
	_show_main_menu()

func _process(delta: float) -> void:
	day_clock = fposmod(day_clock + delta * 0.0007, 1.0)
	for cloud in cloud_layers:
		cloud.position.x += delta * float(cloud.get_meta("drift_speed", 0.7))
		if cloud.position.x > 145.0:
			cloud.position.x = -145.0
	var wind_time := Time.get_ticks_msec() * 0.001
	for tree in wind_trees:
		var phase := float(tree.get_meta("wind_phase", 0.0))
		var strength := float(tree.get_meta("wind_strength", 1.0))
		tree.rotation.z = sin(wind_time * 0.72 + phase) * 0.012 * strength
		tree.rotation.x = cos(wind_time * 0.57 + phase * 1.4) * 0.008 * strength
	for flock_data in flying_birds:
		var progress := float(flock_data["progress"])
		if not bool(flock_data["active"]):
			flock_data["wait"] = maxf(0.0, float(flock_data["wait"]) - delta)
			if float(flock_data["wait"]) <= 0.0:
				_start_bird_flock(flock_data)
			continue
		progress += float(flock_data["speed"]) * delta
		flock_data["progress"] = progress
		var start_point: Vector3 = flock_data["start"]
		var end_point: Vector3 = flock_data["finish"]
		var direction := (end_point - start_point).normalized()
		var side := direction.cross(Vector3.UP).normalized()
		for bird_data in flock_data["birds"]:
			var bird: Node3D = bird_data["root"]
			var offset: Vector3 = bird_data["offset"]
			var wave := sin(wind_time * 1.7 + float(bird_data["phase"])) * 0.55
			bird.position = start_point.lerp(end_point, clampf(progress, 0.0, 1.0)) + side * offset.x + Vector3.UP * (offset.y + wave)
			bird.look_at(bird.position + direction + Vector3.UP * (wave * 0.025), Vector3.UP)
			bird.rotation.z += sin(wind_time * 1.8 + float(bird_data["phase"])) * 0.035
			var flap := sin(wind_time * 11.0 + float(bird_data["phase"]) * 2.0) * 0.68
			(bird_data["left_wing"] as Node3D).rotation.z = -flap
			(bird_data["right_wing"] as Node3D).rotation.z = flap
		if progress >= 1.0:
			flock_data["active"] = false
			flock_data["wait"] = randf_range(4.0, 16.0)
			for bird_data in flock_data["birds"]:
				(bird_data["root"] as Node3D).visible = false
	var angle := day_clock * TAU
	var daylight := clampf(sin(angle) * 0.5 + 0.5, 0.0, 1.0)
	var golden_hour := 1.0 - clampf(abs(daylight - 0.5) * 3.2, 0.0, 1.0)
	if sun:
		sun.rotation_degrees.x = -rad_to_deg(angle) + 90.0
		sun.light_energy = lerpf(0.12, 1.30, daylight)
		sun.light_color = Color(0.50, 0.61, 0.82).lerp(Color(1.0, 0.94, 0.84), daylight).lerp(Color(1.0, 0.60, 0.38), golden_hour * 0.36)
	if world_sky_material:
		world_sky_material.sky_top_color = Color(0.012, 0.024, 0.065).lerp(Color(0.18, 0.40, 0.68), daylight)
		var horizon := Color(0.075, 0.095, 0.16).lerp(Color(0.69, 0.79, 0.88), daylight)
		world_sky_material.sky_horizon_color = horizon.lerp(Color(0.96, 0.50, 0.31), golden_hour * 0.42)
		world_sky_material.ground_bottom_color = Color(0.018, 0.023, 0.040).lerp(Color(0.13, 0.16, 0.18), daylight)
		world_sky_material.ground_horizon_color = Color(0.045, 0.060, 0.10).lerp(Color(0.36, 0.40, 0.43), daylight)
	if world_environment_resource:
		world_environment_resource.ambient_light_color = Color(0.15, 0.19, 0.31).lerp(Color(0.66, 0.73, 0.84), daylight)
		world_environment_resource.ambient_light_energy = lerpf(0.30, 0.78, daylight)
		world_environment_resource.fog_light_color = Color(0.13, 0.17, 0.28).lerp(Color(0.65, 0.73, 0.82), daylight)
		world_environment_resource.fog_density = lerpf(0.00135, 0.00072, daylight)
	if clock_label:
		var hour := int(day_clock * 24.0)
		clock_label.text = "WORLD TIME  %02d:%02d" % [hour, int(fposmod(day_clock * 1440.0, 60.0))]
	_update_traffic(delta)
	_animate_skin_preview(delta)

func _create_surface_materials() -> void:
	terrain_material = _noise_material(Color(0.31, 0.40, 0.27), 0.98, 0.17, 4, 512)
	asphalt_material = _noise_material(Color(0.20, 0.22, 0.24), 0.98, 0.21, 3, 512)
	bark_material = _noise_material(Color(0.34, 0.20, 0.11), 1.0, 0.19, 4, 256)
	plaster_material = _noise_material(Color(0.66, 0.57, 0.43), 0.92, 0.085, 4, 512)
	stone_material = _noise_material(Color(0.43, 0.41, 0.37), 0.94, 0.14, 4, 512)
	building_facade_materials.clear()
	for facade_tint in [Color(0.69, 0.61, 0.49), Color(0.56, 0.59, 0.59), Color(0.73, 0.69, 0.60), Color(0.50, 0.45, 0.39)]:
		building_facade_materials.append(_noise_material(facade_tint, 0.90, 0.095, 4, 384))
	leaf_shader = Shader.new()
	leaf_shader.code = """
shader_type spatial;
render_mode cull_back;
uniform vec4 leaf_tint : source_color = vec4(0.13, 0.34, 0.18, 1.0);
uniform float wind_strength = 0.09;
uniform float wind_phase = 0.0;
void vertex() {
	float height_weight = clamp(VERTEX.y * 0.8 + 0.35, 0.0, 1.0);
	float gust = sin(TIME * 1.25 + wind_phase + VERTEX.y * 1.7);
	float cross_gust = cos(TIME * 0.82 + wind_phase * 1.6 + VERTEX.x);
	VERTEX.x += gust * wind_strength * height_weight;
	VERTEX.z += cross_gust * wind_strength * 0.34 * height_weight;
}
void fragment() {
	float leaf_variation = 0.91 + 0.07 * sin(UV.x * 31.0 + UV.y * 17.0) * cos(UV.y * 23.0);
	ALBEDO = leaf_tint.rgb * leaf_variation;
	ROUGHNESS = 0.94;
}
"""

func _noise_material(tint: Color, roughness_value: float, frequency: float, octaves: int, resolution: int) -> StandardMaterial3D:
	# Mobile GPUs can stall while generating many large procedural noise and
	# normal textures during the first scene load. Keep the same material look
	# but use a much smaller texture budget on phones and tablets.
	var mobile := OS.has_feature("mobile")
	var texture_size := mini(resolution, 128) if mobile else resolution
	var normal_size := maxi(64, int(texture_size / 2))
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = frequency
	noise.fractal_octaves = mini(octaves, 3) if mobile else octaves
	noise.fractal_gain = 0.52
	var texture := NoiseTexture2D.new()
	texture.noise = noise
	texture.width = texture_size
	texture.height = texture_size
	texture.seamless = true
	texture.generate_mipmaps = true
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.albedo_texture = texture
	if not mobile:
		var normal_noise := noise.duplicate() as FastNoiseLite
		normal_noise.frequency = frequency * 1.22
		normal_noise.fractal_octaves = maxi(2, octaves - 1)
		var normal_texture := NoiseTexture2D.new()
		normal_texture.noise = normal_noise
		normal_texture.width = normal_size
		normal_texture.height = normal_size
		normal_texture.seamless = true
		normal_texture.generate_mipmaps = true
		normal_texture.as_normal_map = true
		normal_texture.bump_strength = 0.62
		material.normal_enabled = true
		material.normal_texture = normal_texture
		material.normal_scale = 0.24
	material.roughness = roughness_value
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if mobile else BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	material.uv1_triplanar = not mobile
	material.uv1_scale = Vector3(2.35, 2.35, 2.35)
	return material

func _leaf_material(tint: Color, phase: float, strength: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = leaf_shader
	material.set_shader_parameter("leaf_tint", tint)
	material.set_shader_parameter("wind_phase", phase)
	material.set_shader_parameter("wind_strength", strength)
	return material

func _create_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	world_environment_resource = environment
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.08, 0.15, 0.29)
	sky_material.sky_horizon_color = Color(0.82, 0.49, 0.31)
	sky_material.ground_bottom_color = Color(0.12, 0.13, 0.16)
	sky_material.ground_horizon_color = Color(0.36, 0.32, 0.29)
	world_sky_material = sky_material
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.68, 0.75, 0.92)
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.02
	environment.adjustment_contrast = 1.08
	environment.adjustment_saturation = 1.10
	environment.glow_enabled = not OS.has_feature("mobile")
	environment.glow_intensity = 0.28
	environment.glow_strength = 0.68
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.58, 0.68, 0.80)
	environment.fog_density = 0.0009
	environment.fog_sky_affect = 0.32
	world_env.environment = environment
	world_env.add_to_group("world_environment")
	add_child(world_env)
	sun = DirectionalLight3D.new()
	sun.name = "DynamicSun"
	sun.add_to_group("world_sun")
	sun.rotation_degrees = Vector3(-38, -28, 0)
	sun.light_energy = 1.30
	sun.light_color = Color(1.0, 0.91, 0.78)
	sun.shadow_enabled = not OS.has_feature("mobile")
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_max_distance = 55.0 if OS.has_feature("mobile") else 110.0
	sun.shadow_bias = 0.035
	sun.shadow_normal_bias = 1.6
	sun.light_size = 0.08
	add_child(sun)


func _create_cloud_layers() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 881204
	var cloud_material := StandardMaterial3D.new()
	cloud_material.albedo_color = Color(0.91, 0.94, 1.0, 0.84)
	cloud_material.roughness = 1.0
	cloud_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cloud_material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	for cloud_index in range(12):
		var cloud := Node3D.new()
		cloud.name = "DynamicCloud_%02d" % cloud_index
		cloud.position = Vector3(rng.randf_range(-135.0, 135.0), rng.randf_range(34.0, 48.0), rng.randf_range(-125.0, 125.0))
		cloud.set_meta("drift_speed", rng.randf_range(0.35, 0.95))
		cloud.add_to_group("world_clouds")
		if cloud_index >= 6:
			cloud.add_to_group("world_clouds_cinematic")
		add_child(cloud)
		cloud_layers.append(cloud)
		var puff_count := rng.randi_range(6, 10)
		for puff_index in range(puff_count):
			var puff := MeshInstance3D.new()
			var puff_mesh := SphereMesh.new()
			puff_mesh.radius = 1.0
			puff_mesh.height = 1.7
			puff.mesh = puff_mesh
			puff.position = Vector3(rng.randf_range(-5.0, 5.0), rng.randf_range(-0.65, 0.65), rng.randf_range(-2.4, 2.4))
			puff.scale = Vector3(rng.randf_range(2.1, 4.0), rng.randf_range(0.55, 1.05), rng.randf_range(1.7, 3.1))
			puff.material_override = cloud_material
			cloud.add_child(puff)

func _create_ground() -> void:
	var ground := StaticBody3D.new()
	ground.name = "Terrain"
	add_child(ground)
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(240, 240)
	mesh.mesh = plane
	mesh.material_override = terrain_material
	ground.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(240, 0.2, 240)
	collision.shape = shape
	collision.position.y = -0.1
	ground.add_child(collision)

func _create_roads() -> void:
	var road_mat: Material = asphalt_material
	var line_mat := _mat(Color(0.88, 0.72, 0.36), 0.8)
	for axis in [-1, 1]:
		var road := MeshInstance3D.new()
		var road_mesh := BoxMesh.new()
		road_mesh.size = Vector3(14, 0.08, 220) if axis == -1 else Vector3(220, 0.08, 14)
		road.mesh = road_mesh
		road.position.y = 0.045
		road.material_override = road_mat
		add_child(road)
		var road_body := StaticBody3D.new()
		road_body.name = "RoadCollision_%d" % axis
		road_body.position = road.position
		add_child(road_body)
		var road_collision := CollisionShape3D.new()
		var road_shape := BoxShape3D.new()
		road_shape.size = road_mesh.size
		road_collision.shape = road_shape
		road_body.add_child(road_collision)

	var sidewalk := _mat(Color(0.39,0.39,0.37),0.94)
	for side in [-1.0,1.0]:
		_add_road_surface(Vector3(side*8.25,0.055,0),Vector3(2.0,0.11,220),sidewalk,"ArterialSidewalkV")
		_add_road_surface(Vector3(0,0.055,side*8.25),Vector3(220,0.11,2.0),sidewalk,"ArterialSidewalkH")


func _create_startup_screen() -> void:
	var layer := CanvasLayer.new()
	layer.name = "StartupMenu"
	layer.layer = 40
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	menu_root = Control.new()
	menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_root.process_mode = Node.PROCESS_MODE_ALWAYS
	menu_root.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(menu_root)
	var backdrop := TextureRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(0.018,0.04,0.085), Color(0.10,0.18,0.29), Color(0.48,0.25,0.19)])
	gradient.offsets = PackedFloat32Array([0.0,0.58,1.0])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 1280
	texture.height = 720
	texture.fill_from = Vector2(0,0)
	texture.fill_to = Vector2(0,1)
	backdrop.texture = texture
	menu_root.add_child(backdrop)
	var skyline := Control.new()
	skyline.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	skyline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_root.add_child(skyline)
	for i in range(20):
		var tower := ColorRect.new()
		var h := 90.0 + float((i * 47) % 190)
		tower.color = Color(0.012,0.026,0.048,0.96)
		tower.anchor_left = float(i) / 20.0
		tower.anchor_right = float(i + 1) / 20.0
		tower.anchor_top = 1.0
		tower.anchor_bottom = 1.0
		tower.offset_left = 1
		tower.offset_right = -1
		tower.offset_top = -h
		tower.offset_bottom = 0
		skyline.add_child(tower)
		for w in range(2):
			var window := ColorRect.new()
			window.color = Color(0.95,0.56,0.25,0.55) if (i+w)%3==0 else Color(0.18,0.55,0.78,0.38)
			window.position = Vector2(8+w*18, -h+25+float((i*13+w*17)%65))
			window.size = Vector2(5,9)
			tower.add_child(window)
	var shade := ColorRect.new()
	shade.color = Color(0.005,0.012,0.025,0.42)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_root.add_child(shade)
	var center := CenterContainer.new()
	center.name = "LoadingCenter"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_root.add_child(center)
	var stack := VBoxContainer.new()
	stack.custom_minimum_size = Vector2(520,210)
	stack.add_theme_constant_override("separation",14)
	center.add_child(stack)
	var title := Label.new()
	title.text = "STICKMAN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",56)
	title.add_theme_color_override("font_color",Color(0.88,0.95,1.0))
	stack.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "SHADOW WORLD  •  A LIVING CITY"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size",18)
	subtitle.add_theme_color_override("font_color",Color(0.38,0.82,1.0))
	stack.add_child(subtitle)
	loading_label = Label.new()
	loading_label.text = "INITIALIZING..."
	loading_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(loading_label)
	loading_bar = ProgressBar.new()
	loading_bar.custom_minimum_size = Vector2(380,12)
	loading_bar.show_percentage = false
	stack.add_child(loading_bar)


func _set_loading_progress(value: float, message: String) -> void:
	if loading_bar:
		loading_bar.value = value
	if loading_label:
		loading_label.text = message


func _show_main_menu() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var loading_center := menu_root.get_node_or_null("LoadingCenter")
	if loading_center:
		loading_center.queue_free()
	loading_label.visible = false
	loading_bar.visible = false
	var center := CenterContainer.new()
	center.name = "MainMenuCenter"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.anchor_right = 0.53
	menu_root.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(390,420)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.018,0.04,0.07,0.94)
	panel_style.border_color = Color(0.12,0.63,0.88,0.9)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(18)
	panel_style.content_margin_left = 28
	panel_style.content_margin_right = 28
	panel_style.content_margin_top = 22
	panel_style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel",panel_style)
	center.add_child(panel)
	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation",12)
	panel.add_child(buttons)
	var heading := Label.new()
	heading.text = "YOUR CITY. YOUR STORY."
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size",20)
	buttons.add_child(heading)
	_add_menu_button(buttons,"▶   PLAY FROM HOME",_start_new_game)
	var continue_button := _add_menu_button(buttons,"↻   CONTINUE",_start_game)
	continue_button.disabled = not SaveSystem.has_save()
	_add_menu_button(buttons,"⚙   SETTINGS",_show_menu_settings)
	_add_menu_button(buttons,"EXIT",func(): get_tree().quit())
	var footer := Label.new()
	footer.text = "EXPLORE  •  WORK  •  DRIVE  •  BUILD"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size",11)
	footer.add_theme_color_override("font_color",Color(0.48,0.65,0.78))
	buttons.add_child(footer)
	_add_menu_button(buttons, "✦   SKIN STUDIO", _open_skin_studio)
	_create_skin_preview()


func _skin_palettes() -> Array:
	return [
		{"name":"SHADOW RUNNER","detail":"MIDNIGHT ARMOR  •  CYAN ENERGY","dark":Color(0.035,0.045,0.065),"accent":Color(0.0,0.78,1.0),"skin":Color(0.92,0.78,0.62)},
		{"name":"INFERNO","detail":"EMBER CORE  •  CRIMSON GLOW","dark":Color(0.12,0.035,0.025),"accent":Color(1.0,0.24,0.055),"skin":Color(0.78,0.57,0.42)},
		{"name":"TOXIC GHOST","detail":"DARK CAMO  •  NEON LIME","dark":Color(0.045,0.075,0.045),"accent":Color(0.48,0.95,0.23),"skin":Color(0.84,0.68,0.52)},
		{"name":"VOID REAPER","detail":"ABYSS SUIT  •  VIOLET PLASMA","dark":Color(0.035,0.025,0.075),"accent":Color(0.72,0.25,1.0),"skin":Color(0.72,0.63,0.57)},
		{"name":"FROST SENTINEL","detail":"GLACIER PLATE  •  ARCTIC BLUE","dark":Color(0.055,0.11,0.18),"accent":Color(0.32,0.86,1.0),"skin":Color(0.83,0.9,0.96)},
		{"name":"CRIMSON RONIN","detail":"SHOGUN ARMOR  •  SCARLET EDGE","dark":Color(0.16,0.025,0.045),"accent":Color(1.0,0.12,0.18),"skin":Color(0.9,0.69,0.55)},
		{"name":"SOLAR KNIGHT","detail":"ROYAL GOLD  •  SUNFIRE CORE","dark":Color(0.16,0.12,0.045),"accent":Color(1.0,0.72,0.18),"skin":Color(0.92,0.77,0.58)},
		{"name":"PHANTOM CIRCUIT","detail":"STEALTH WEAVE  •  MAGENTA PULSE","dark":Color(0.085,0.025,0.12),"accent":Color(1.0,0.14,0.62),"skin":Color(0.89,0.72,0.68)},
		{"name":"OCEAN WARDEN","detail":"DEEP-SEA ARMOR  •  TURQUOISE","dark":Color(0.02,0.10,0.11),"accent":Color(0.0,0.88,0.78),"skin":Color(0.72,0.82,0.75)},
		{"name":"OBSIDIAN TITAN","detail":"FORGED BLACK  •  AMBER REACTOR","dark":Color(0.08,0.065,0.04),"accent":Color(1.0,0.52,0.1),"skin":Color(0.72,0.60,0.48)},
		{"name":"RUBY STORM","detail":"RUBY RED  •  HOT PINK ENERGY","dark":Color(0.34,0.025,0.075),"accent":Color(1.0,0.12,0.42),"skin":Color(0.92,0.76,0.63)},
		{"name":"ARCTIC STEEL","detail":"SILVER ARMOR  •  ICE BLUE CORE","dark":Color(0.48,0.58,0.68),"accent":Color(0.22,0.82,1.0),"skin":Color(0.86,0.73,0.62)},
		{"name":"EMERALD EDGE","detail":"DEEP EMERALD  •  MINT ENERGY","dark":Color(0.025,0.24,0.14),"accent":Color(0.18,1.0,0.62),"skin":Color(0.79,0.65,0.53)},
		{"name":"PURPLE NOVA","detail":"ROYAL PURPLE  •  LILAC PLASMA","dark":Color(0.20,0.055,0.34),"accent":Color(0.72,0.35,1.0),"skin":Color(0.88,0.72,0.61)},
		{"name":"DESERT PHANTOM","detail":"SANDSTONE  •  SOLAR ORANGE","dark":Color(0.48,0.29,0.13),"accent":Color(1.0,0.57,0.18),"skin":Color(0.91,0.76,0.61)},
		{"name":"NEON CYBER","detail":"GRAPHITE  •  ELECTRIC GREEN","dark":Color(0.12,0.15,0.17),"accent":Color(0.55,1.0,0.05),"skin":Color(0.82,0.68,0.55)},
		{"name":"WHITE PHANTOM","detail":"PEARL WHITE  •  BLUE HALO","dark":Color(0.78,0.84,0.9),"accent":Color(0.25,0.65,1.0),"skin":Color(0.91,0.78,0.67)}
	]

func _create_skin_preview() -> void:
	var card := PanelContainer.new()
	card.name = "SkinPreviewCard"
	card.anchor_left = 0.55
	card.anchor_top = 0.105
	card.anchor_right = 0.985
	card.anchor_bottom = 0.94
	card.offset_left = 0
	card.offset_top = 0
	card.offset_right = 0
	card.offset_bottom = 0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012,0.026,0.052,0.76)
	style.border_color = Color(0.08,0.68,0.94,0.8)
	style.set_border_width_all(2)
	style.set_corner_radius_all(22)
	card.add_theme_stylebox_override("panel",style)
	menu_root.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",5)
	card.add_child(column)
	var title := Label.new()
	title.name = "SkinPreviewTitle"
	title.text = "3D CHARACTER PREVIEW"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",18)
	title.add_theme_color_override("font_color",Color(0.38,0.86,1.0))
	column.add_child(title)
	skin_preview_container = SubViewportContainer.new()
	skin_preview_container.name = "SkinPreview3D"
	skin_preview_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	skin_preview_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skin_preview_container.custom_minimum_size = Vector2(420,440)
	skin_preview_container.stretch = true
	skin_preview_container.mouse_filter = Control.MOUSE_FILTER_STOP
	skin_preview_container.gui_input.connect(_on_skin_preview_gui_input)
	column.add_child(skin_preview_container)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(600,620)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	skin_preview_container.add_child(viewport)
	var preview_world := World3D.new()
	viewport.world_3d = preview_world
	var camera := Camera3D.new()
	camera.position = Vector3(0,1.45,5.4)
	camera.fov = 38
	camera.look_at(Vector3(0,1.05,0),Vector3.UP)
	viewport.add_child(camera)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-32,-28,0)
	key_light.light_energy = 1.55
	key_light.shadow_enabled = true
	viewport.add_child(key_light)
	var rim_light := OmniLight3D.new()
	rim_light.position = Vector3(-2.1,2.2,-1.5)
	rim_light.light_color = Color(0.08,0.55,1.0)
	rim_light.light_energy = 2.0
	rim_light.omni_range = 7.0
	viewport.add_child(rim_light)
	var warm_light := OmniLight3D.new()
	warm_light.position = Vector3(2.0,1.7,1.4)
	warm_light.light_color = Color(1.0,0.28,0.08)
	warm_light.light_energy = 1.1
	warm_light.omni_range = 6.0
	viewport.add_child(warm_light)
	skin_preview_root = Node3D.new()
	skin_preview_root.name = "PreviewTurntable"
	viewport.add_child(skin_preview_root)
	var pedestal := MeshInstance3D.new()
	var pedestal_mesh := CylinderMesh.new()
	pedestal_mesh.top_radius = 0.88
	pedestal_mesh.bottom_radius = 1.02
	pedestal_mesh.height = 0.18
	pedestal.mesh = pedestal_mesh
	pedestal.position.y = 0.08
	var pedestal_mat := StandardMaterial3D.new()
	pedestal_mat.albedo_color = Color(0.025,0.065,0.11)
	pedestal_mat.metallic = 0.72
	pedestal_mat.roughness = 0.24
	pedestal.material_override = pedestal_mat
	skin_preview_root.add_child(pedestal)
	skin_preview_model = Node3D.new()
	skin_preview_model.position.y = 0.355
	skin_preview_root.add_child(skin_preview_model)
	_build_skin_preview_model()
	var hint := Label.new()
	hint.text = "DRAG TO ROTATE  •  FULL 3D VIEW"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",11)
	hint.add_theme_color_override("font_color",Color(0.48,0.78,0.91))
	column.add_child(hint)
	_apply_skin_preview_palette()


func _build_skin_preview_model() -> void:
	var palette: Dictionary = _skin_palettes()[clampi(GameState.character_skin,0,15)]
	var dark_mat := _skin_material(palette.dark,0.34)
	var accent_mat := _skin_material(palette.accent,0.24)
	var skin_mat := _skin_material(Color(0.018,0.022,0.03),0.34)

	var torso := _skin_mesh("PreviewTorso",CapsuleMesh.new(),Vector3(0,1.15,0),dark_mat)
	(torso.mesh as CapsuleMesh).radius = 0.115
	(torso.mesh as CapsuleMesh).height = 0.72
	skin_preview_model.add_child(torso)
	skin_preview_parts["Torso"] = torso
	var head := _skin_mesh("PreviewHead",SphereMesh.new(),Vector3(0,1.72,0),skin_mat)
	(head.mesh as SphereMesh).radius = 0.255
	(head.mesh as SphereMesh).height = 0.51
	skin_preview_model.add_child(head)
	skin_preview_parts["Head"] = head
	var hip := _skin_mesh("PreviewHip",CapsuleMesh.new(),Vector3(0,0.72,0),dark_mat)
	(hip.mesh as CapsuleMesh).radius = 0.105
	(hip.mesh as CapsuleMesh).height = 0.28
	skin_preview_model.add_child(hip)
	skin_preview_parts["Hip"] = hip
	var chest_line := _skin_mesh("PreviewAccent",CapsuleMesh.new(),Vector3(0,1.27,-0.105),accent_mat)
	(chest_line.mesh as CapsuleMesh).radius = 0.018
	(chest_line.mesh as CapsuleMesh).height = 0.30
	chest_line.rotation.z = PI / 2.0
	skin_preview_model.add_child(chest_line)
	skin_preview_parts["Accent"] = chest_line

	for side in [-1.0,1.0]:
		var arm_pivot := Node3D.new()
		arm_pivot.position = Vector3(side*0.15,1.43,0)
		skin_preview_model.add_child(arm_pivot)
		var upper_arm := _skin_mesh("UpperArm",CapsuleMesh.new(),Vector3(0,-0.17,0),dark_mat)
		(upper_arm.mesh as CapsuleMesh).radius = 0.052
		(upper_arm.mesh as CapsuleMesh).height = 0.39
		arm_pivot.add_child(upper_arm)
		skin_preview_parts["UpperArm%d" % int(side)] = upper_arm
		var elbow := Node3D.new()
		elbow.position.y = -0.34
		arm_pivot.add_child(elbow)
		var forearm := _skin_mesh("Forearm",CapsuleMesh.new(),Vector3(0,-0.15,0),dark_mat)
		(forearm.mesh as CapsuleMesh).radius = 0.048
		(forearm.mesh as CapsuleMesh).height = 0.34
		elbow.add_child(forearm)
		skin_preview_parts["Forearm%d" % int(side)] = forearm
		var hand := _skin_mesh("Hand",SphereMesh.new(),Vector3(0,-0.32,0),dark_mat)
		(hand.mesh as SphereMesh).radius = 0.06
		(hand.mesh as SphereMesh).height = 0.12
		elbow.add_child(hand)
		skin_preview_parts["Hand%d" % int(side)] = hand
		skin_preview_arms.append(arm_pivot)
		skin_preview_arm_elbows.append(elbow)

		var leg_pivot := Node3D.new()
		leg_pivot.position = Vector3(side*0.085,0.68,0)
		skin_preview_model.add_child(leg_pivot)
		var upper_leg := _skin_mesh("UpperLeg",CapsuleMesh.new(),Vector3(0,-0.19,0),dark_mat)
		(upper_leg.mesh as CapsuleMesh).radius = 0.064
		(upper_leg.mesh as CapsuleMesh).height = 0.43
		leg_pivot.add_child(upper_leg)
		skin_preview_parts["UpperLeg%d" % int(side)] = upper_leg
		var knee := Node3D.new()
		knee.position.y = -0.38
		leg_pivot.add_child(knee)
		var lower_leg := _skin_mesh("LowerLeg",CapsuleMesh.new(),Vector3(0,-0.19,0),dark_mat)
		(lower_leg.mesh as CapsuleMesh).radius = 0.058
		(lower_leg.mesh as CapsuleMesh).height = 0.40
		knee.add_child(lower_leg)
		skin_preview_parts["LowerLeg%d" % int(side)] = lower_leg
		var foot := _skin_mesh("Foot",CapsuleMesh.new(),Vector3(0,-0.39,-0.08),dark_mat)
		(foot.mesh as CapsuleMesh).radius = 0.065
		(foot.mesh as CapsuleMesh).height = 0.22
		foot.rotation.x = PI/2.0
		knee.add_child(foot)
		skin_preview_parts["Foot%d" % int(side)] = foot
		skin_preview_legs.append(leg_pivot)
		skin_preview_leg_knees.append(knee)


func _skin_mesh(label: String, mesh: Mesh, position_value: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = position_value
	node.material_override = material
	return node


func _skin_material(color: Color, roughness_value: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	material.metallic = 0.42
	return material


func _apply_skin_preview_palette() -> void:
	if skin_preview_parts.is_empty():
		return
	var palette: Dictionary = _skin_palettes()[clampi(GameState.character_skin,0,15)]
	var preview_title := menu_root.find_child("SkinPreviewTitle",true,false) as Label
	if preview_title:
		preview_title.text = str(palette.name) + "  •  3D SKIN PREVIEW"
	for part_name in skin_preview_parts:
		var node: MeshInstance3D = skin_preview_parts[part_name]
		var tint: Color
		if part_name == "Head":
			tint = palette.skin
		elif part_name in ["Visor","ChestCore","Accent"]:
			tint = palette.accent
		else:
			tint = palette.dark
		var material := _skin_material(tint,0.3)
		if part_name in ["Visor","ChestCore"]:
			material.emission_enabled = true
			material.emission = palette.accent
			material.emission_energy_multiplier = 0.9
		node.material_override = material


func _animate_skin_preview(delta: float) -> void:
	if skin_preview_model == null or not is_instance_valid(skin_preview_model):
		return
	skin_preview_time += delta
	var pulse := sin(skin_preview_time*2.8)
	skin_preview_model.position.y = 0.18 + sin(skin_preview_time*1.7)*0.045
	skin_preview_model.rotation.y += delta*0.13
	for i in range(skin_preview_arms.size()):
		var arm_phase := skin_preview_time*1.55 + (PI if i == 1 else 0.0)
		skin_preview_arms[i].rotation.x = sin(arm_phase)*0.075
		skin_preview_arms[i].rotation.z = (-0.035 if i == 0 else 0.035) + sin(arm_phase*0.5)*0.018
		if i < skin_preview_arm_elbows.size():
			skin_preview_arm_elbows[i].rotation.x = 0.12 + maxf(0.0,sin(arm_phase))*0.05
	for i in range(skin_preview_legs.size()):
		var leg_phase := skin_preview_time*1.55 + (PI if i == 1 else 0.0)
		skin_preview_legs[i].rotation.x = sin(leg_phase)*0.045
		if i < skin_preview_leg_knees.size():
			skin_preview_leg_knees[i].rotation.x = maxf(0.0,-cos(leg_phase))*0.07
	var palette: Dictionary = _skin_palettes()[clampi(GameState.character_skin,0,15)]
	if skin_preview_parts.has("Visor"):
		var visor: MeshInstance3D = skin_preview_parts["Visor"]
		var material := visor.material_override as StandardMaterial3D
		if material:
			material.emission_enabled = true
			material.emission = palette.accent
			material.emission_energy_multiplier = 0.7 + absf(pulse)*1.4
	if skin_preview_parts.has("ChestCore"):
		var reactor: MeshInstance3D = skin_preview_parts["ChestCore"]
		var reactor_material := reactor.material_override as StandardMaterial3D
		if reactor_material:
			reactor_material.emission_energy_multiplier = 0.65 + absf(pulse)*1.55

func _on_skin_preview_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		skin_preview_root.rotation.y += event.relative.x*0.012
	elif event is InputEventMouseButton:
		skin_preview_dragging = event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	elif event is InputEventMouseMotion and skin_preview_dragging and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		skin_preview_root.rotation.y += event.relative.x*0.012


func _open_skin_studio() -> void:
	var old := menu_root.get_node_or_null("SkinStudioPanel")
	if old:
		old.queue_free()
	var menu_center := menu_root.get_node_or_null("MainMenuCenter")
	if menu_center:
		menu_center.visible = false
	var panel := PanelContainer.new()
	panel.name = "SkinStudioPanel"
	panel.anchor_left = 0.035
	panel.anchor_top = 0.13
	panel.anchor_right = 0.52
	panel.anchor_bottom = 0.88
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012,0.028,0.055,0.97)
	style.border_color = Color(0.1,0.72,0.98,0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(20)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel",style)
	menu_root.add_child(panel)
	skin_studio_panel = panel
	var skin_close := _add_menu_close_button(menu_root, func():
		panel.queue_free()
		var main := menu_root.get_node_or_null("MainMenuCenter")
		if main:
			main.visible = true
	)
	skin_close.anchor_left = panel.anchor_right
	skin_close.anchor_right = panel.anchor_right
	skin_close.anchor_top = panel.anchor_top
	skin_close.anchor_bottom = panel.anchor_top
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	panel.add_child(column)
	var title := Label.new()
	title.text = "✦  SHADOW SKIN LAB"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",25)
	title.add_theme_color_override("font_color",Color(0.3,0.85,1.0))
	column.add_child(title)
	var instruction := Label.new()
	instruction.text = "CHOOSE YOUR 3D IDENTITY"
	instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instruction.add_theme_font_size_override("font_size",13)
	column.add_child(instruction)
	var skin_row := HBoxContainer.new()
	skin_row.add_theme_constant_override("separation",10)
	column.add_child(skin_row)
	var previous := Button.new()
	previous.text = "◀"
	previous.custom_minimum_size = Vector2(54,58)
	previous.pressed.connect(func(): _change_preview_skin(-1))
	skin_row.add_child(previous)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skin_row.add_child(info)
	var skin_name := Label.new()
	skin_name.name = "SelectedSkinName"
	skin_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skin_name.add_theme_font_size_override("font_size",19)
	info.add_child(skin_name)
	skin_details_label = Label.new()
	skin_details_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skin_details_label.add_theme_font_size_override("font_size",11)
	skin_details_label.add_theme_color_override("font_color",Color(0.55,0.73,0.85))
	info.add_child(skin_details_label)
	var next := Button.new()
	next.text = "▶"
	next.custom_minimum_size = Vector2(54,58)
	next.pressed.connect(func(): _change_preview_skin(1))
	skin_row.add_child(next)
	var name_title := Label.new()
	name_title.text = "CHARACTER NAME"
	column.add_child(name_title)
	skin_name_input = LineEdit.new()
	skin_name_input.placeholder_text = "Enter your character name"
	skin_name_input.text = GameState.character_name
	skin_name_input.max_length = 22
	column.add_child(skin_name_input)
	var animation_label := Label.new()
	animation_label.text = "SPECIAL ANIMATION  •  SHADOW SURGE"
	animation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	animation_label.add_theme_color_override("font_color",Color(0.1,0.85,1.0))
	column.add_child(animation_label)
	var animation_info := Label.new()
	animation_info.text = "A dramatic 3D idle loop with energy pulse, floating motion and moving armor."
	animation_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	animation_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	animation_info.add_theme_font_size_override("font_size",12)
	column.add_child(animation_info)
	var save := Button.new()
	save.text = "SAVE MY SKIN"
	save.custom_minimum_size.y = 48
	save.pressed.connect(func():
		GameState.character_name = skin_name_input.text.strip_edges()
		if GameState.character_name.is_empty():
			GameState.character_name = "SHADOW RUNNER"
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty():
			players[0].apply_selected_skin()
		SaveSystem.save_game()
		_refresh_skin_name_display()
	)
	column.add_child(save)
	var back := Button.new()
	back.text = "BACK TO MAIN MENU"
	back.custom_minimum_size.y = 42
	back.pressed.connect(func():
		panel.queue_free()
		var main := menu_root.get_node_or_null("MainMenuCenter")
		if main:
			main.visible = true
	)
	column.add_child(back)
	_refresh_skin_name_display()


func _change_preview_skin(step: int) -> void:
	GameState.character_skin = posmod(GameState.character_skin + step, _skin_palettes().size())
	_apply_skin_preview_palette()
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		players[0].apply_selected_skin()
	_refresh_skin_name_display()


func _refresh_skin_name_display() -> void:
	if skin_studio_panel == null or not is_instance_valid(skin_studio_panel):
		return
	var name_label := skin_studio_panel.find_child("SelectedSkinName",true,false) as Label
	var palette: Dictionary = _skin_palettes()[clampi(GameState.character_skin,0,15)]
	if name_label:
		name_label.text = str(palette.name)
	if skin_details_label:
		skin_details_label.text = str(palette.detail)


func _add_menu_button(parent: Control, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(320,48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_NONE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06,0.16,0.24,0.98)
	style.border_color = Color(0.12,0.55,0.76,0.85)
	style.set_border_width_all(1)
	style.set_corner_radius_all(24)
	style.shadow_color = Color(0.0, 0.35, 0.62, 0.24)
	style.shadow_size = 4
	button.add_theme_stylebox_override("normal",style)
	button.add_theme_color_override("font_color",Color(0.9,0.97,1.0))
	button.add_theme_font_size_override("font_size",18)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _add_menu_close_button(parent: Control, callback: Callable) -> Button:
	var close := Button.new()
	close.name = "MenuCloseButton"
	close.text = "×"
	close.anchor_left = 1.0
	close.anchor_right = 1.0
	close.anchor_top = 0.0
	close.anchor_bottom = 0.0
	close.offset_left = -62
	close.offset_right = -12
	close.offset_top = 12
	close.offset_bottom = 62
	close.custom_minimum_size = Vector2(50, 50)
	close.add_theme_font_size_override("font_size", 28)
	close.focus_mode = Control.FOCUS_NONE
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.34, 0.055, 0.075, 0.96)
	normal.border_color = Color(1.0, 0.28, 0.32, 1.0)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(26)
	close.add_theme_stylebox_override("normal", normal)
	close.add_theme_stylebox_override("hover", normal)
	close.add_theme_stylebox_override("pressed", normal)
	close.add_theme_color_override("font_color", Color.WHITE)
	close.pressed.connect(callback)
	parent.add_child(close)
	return close


func _show_menu_settings() -> void:
	var old := menu_root.get_node_or_null("MenuSettings")
	if old:
		old.queue_free()
	var panel := PanelContainer.new()
	panel.name = "MenuSettings"
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.position = Vector2(-380, 24)
	panel.custom_minimum_size = Vector2(350, 220)
	menu_root.add_child(panel)
	var settings_close := _add_menu_close_button(menu_root, func(): panel.queue_free())
	settings_close.offset_left = -92
	settings_close.offset_right = -42
	settings_close.offset_top = 34
	settings_close.offset_bottom = 84
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "GRAPHICS QUALITY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	for option in [["PERFORMANCE",0],["BALANCED",1],["HIGH",2],["CINEMATIC",3]]:
		var button := Button.new()
		button.text = option[0]
		button.pressed.connect(func():
			var players := get_tree().get_nodes_in_group("player")
			if not players.is_empty():
				players[0]._apply_graphics_quality(int(option[1]))
			panel.queue_free()
		)
		column.add_child(button)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): panel.queue_free())
	column.add_child(close)


func _start_game() -> void:
	get_tree().paused = false
	menu_root.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _start_new_game() -> void:
	# Start from the personal home without deleting the player's saved economy,
	# inventory, missions or progression.
	var player := get_tree().get_first_node_in_group("player") as CharacterBody3D
	if player:
		player.global_position = PLAYER_HOME_CENTER + Vector3(0.0, 0.14, 0.0)
		player.global_rotation = Vector3.ZERO
		player.velocity = Vector3.ZERO
		SaveSystem.save_game()
	_start_game()

func _create_traffic_system() -> void:
	_create_city_streets()
	# Four approach roads, with three different exits from each approach.
	# Cars use separate lanes on the circular section to keep spacing natural.
	var car_index := 0
	for approach in range(4):
		var entry_angle := float(approach) * PI * 0.5
		for turn_steps in range(1, 4):
			var lane_radius := 8.15 + float(turn_steps - 1) * 0.62
			_create_traffic_car("x", 1, 0.0, car_index)
			var car_data: Dictionary = traffic_cars[traffic_cars.size() - 1]
			var route := _build_roundabout_route(entry_angle, turn_steps, lane_radius)
			car_data["axis"] = "route"
			car_data["route"] = route
			car_data["route_length"] = _traffic_route_length(route)
			car_data["route_distance"] = float((approach * 3 + turn_steps - 1) % 4) * 7.5
			car_data["speed"] = 5.2 + float((approach + turn_steps) % 3) * 0.65
			car_index += 1
			_update_route_car(car_data, 0.0)


func _build_roundabout_route(entry_angle: float, turn_steps: int, lane_radius: float) -> PackedVector3Array:
	var route := PackedVector3Array()
	var exit_angle := entry_angle + float(turn_steps) * PI * 0.5
	# Approach from a distant road, bend into the circulating lane, then leave
	# toward the selected street. The extra points soften the entry and exit.
	for item in [
		Vector3(cos(entry_angle) * 48.0, 0.0, sin(entry_angle) * 48.0),
		Vector3(cos(entry_angle) * 30.0, 0.0, sin(entry_angle) * 30.0),
		Vector3(cos(entry_angle + 0.12) * 17.0, 0.0, sin(entry_angle + 0.12) * 17.0),
		Vector3(cos(entry_angle + 0.34) * lane_radius, 0.0, sin(entry_angle + 0.34) * lane_radius)
	]:
		route.append(item)
	var arc_start := entry_angle + 0.34
	var arc_end := exit_angle + 0.34
	var arc_segments := maxi(8, turn_steps * 10)
	for step in range(1, arc_segments + 1):
		var angle := lerpf(arc_start, arc_end, float(step) / float(arc_segments))
		route.append(Vector3(cos(angle) * lane_radius, 0.0, sin(angle) * lane_radius))
	for item in [
		Vector3(cos(exit_angle + 0.48) * 17.0, 0.0, sin(exit_angle + 0.48) * 17.0),
		Vector3(cos(exit_angle + 0.58) * 30.0, 0.0, sin(exit_angle + 0.58) * 30.0),
		Vector3(cos(exit_angle + 0.58) * 48.0, 0.0, sin(exit_angle + 0.58) * 48.0)
	]:
		route.append(item)
	return route


func _traffic_route_length(route: PackedVector3Array) -> float:
	var total := 0.0
	for index in range(route.size() - 1):
		total += route[index].distance_to(route[index + 1])
	return total


func _update_route_car(car_data: Dictionary, delta: float) -> void:
	var route: PackedVector3Array = car_data["route"]
	var route_length := float(car_data["route_length"])
	if route.size() < 2 or route_length <= 0.01:
		return
	var distance := float(car_data["route_distance"]) + float(car_data["speed"]) * delta
	distance = fposmod(distance, route_length)
	car_data["route_distance"] = distance
	var remaining := distance
	for index in range(route.size() - 1):
		var start_point := route[index]
		var end_point := route[index + 1]
		var segment_length := start_point.distance_to(end_point)
		if remaining <= segment_length or index == route.size() - 2:
			var direction := (end_point - start_point).normalized()
			var ratio := clampf(remaining / maxf(segment_length, 0.001), 0.0, 1.0)
			var car: Node3D = car_data["root"]
			car.position = start_point.lerp(end_point, ratio)
			if direction.length_squared() > 0.001:
				car.look_at(car.position + direction, Vector3.UP)
			for child in car.get_children():
				if child is MeshInstance3D and child.name == "Wheel":
					child.rotate_x(delta * 7.0)
			return
		remaining -= segment_length


func _create_city_streets() -> void:
	var sidewalk := _mat(Color(0.43,0.43,0.41),0.96)
	var curb := _mat(Color(0.57,0.54,0.48),0.9)
	for index in range(-5,6):
		var offset := float(index)*16.0+8.0
		_add_road_surface(Vector3(offset,0.035,0),Vector3(5.2,0.07,220),asphalt_material,"StreetV_%d"%index)
		_add_road_surface(Vector3(0,0.035,offset),Vector3(220,0.07,5.2),asphalt_material,"StreetH_%d"%index)
		var side := 1.0 if index % 2 == 0 else -1.0
		_add_road_surface(Vector3(offset+side*3.25,0.055,0),Vector3(1.35,0.11,220),sidewalk,"WalkV_%d"%index)
		_add_road_surface(Vector3(0,0.055,offset+side*3.25),Vector3(220,0.11,1.35),sidewalk,"WalkH_%d"%index)
		_add_road_surface(Vector3(offset+side*2.58,0.075,0),Vector3(0.12,0.15,220),curb,"CurbV_%d"%index)
		_add_road_surface(Vector3(0,0.075,offset+side*2.58),Vector3(220,0.15,0.12),curb,"CurbH_%d"%index)


func _add_road_surface(pos: Vector3, dimensions: Vector3, material: Material, label: String) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.position = pos
	mesh_instance.material_override = material
	add_child(mesh_instance)
	if label == "ArterialSidewalkV" or label == "ArterialSidewalkH":
		var sidewalk_body := StaticBody3D.new()
		sidewalk_body.name = label + "Collision"
		sidewalk_body.position = pos
		add_child(sidewalk_body)
		var sidewalk_collision := CollisionShape3D.new()
		var sidewalk_shape := BoxShape3D.new()
		sidewalk_shape.size = dimensions
		sidewalk_collision.shape = sidewalk_shape
		sidewalk_body.add_child(sidewalk_collision)


func _glow_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 3.5
	material.roughness = 0.25
	return material


func _create_crosswalks() -> void:
	var paint := _mat(Color(0.88,0.89,0.86),0.78)
	for side in [-1.0,1.0]:
		for stripe_index in range(7):
			var offset := -4.2+float(stripe_index)*1.4
			_add_road_surface(Vector3(offset,0.105,side*7.0),Vector3(0.82,0.025,2.6),paint,"CrosswalkX_%d_%d"%[int(side),stripe_index])
			_add_road_surface(Vector3(side*7.0,0.105,offset),Vector3(2.6,0.025,0.82),paint,"CrosswalkZ_%d_%d"%[int(side),stripe_index])


func _create_traffic_lights() -> void:
	var red := _glow_material(Color(0.95,0.025,0.015))
	var yellow := _glow_material(Color(1.0,0.56,0.015))
	var green := _glow_material(Color(0.025,0.95,0.18))
	var housing := _mat(Color(0.025,0.035,0.045),0.4)
	var pole_mat := _mat(Color(0.12,0.14,0.16),0.5)
	var placements := [[Vector3(-9.2,0,-9.2),"x"],[Vector3(9.2,0,-9.2),"z"],[Vector3(9.2,0,9.2),"x"],[Vector3(-9.2,0,9.2),"z"]]
	for i in range(placements.size()):
		var item: Array = placements[i]
		var root := Node3D.new()
		root.name = "TrafficSignal_%d"%i
		root.position = item[0]
		add_child(root)
		var pole := MeshInstance3D.new()
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.06
		pole_mesh.bottom_radius = 0.09
		pole_mesh.height = 4.8
		pole.mesh = pole_mesh
		pole.position.y = 2.4
		pole.material_override = pole_mat
		root.add_child(pole)
		var case := MeshInstance3D.new()
		var case_mesh := BoxMesh.new()
		case_mesh.size = Vector3(0.52,1.45,0.38)
		case.mesh = case_mesh
		case.position = Vector3(0,4.05,0)
		case.material_override = housing
		root.add_child(case)
		var bulbs: Array[MeshInstance3D] = []
		for bulb_index in range(3):
			var bulb := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.145
			sphere.height = 0.29
			bulb.mesh = sphere
			bulb.position = Vector3(0,4.55-float(bulb_index)*0.48,0.205)
			bulb.material_override = _dim_traffic_material(bulb_index)
			root.add_child(bulb)
			bulbs.append(bulb)
		traffic_lights.append({"axis":str(item[1]),"bulbs":bulbs,"materials":[red,yellow,green]})


func _dim_traffic_material(index: int) -> StandardMaterial3D:
	if traffic_dim_materials.is_empty():
		var colors := [Color(0.12,0.018,0.012),Color(0.12,0.065,0.008),Color(0.008,0.10,0.025)]
		for color in colors:
			var material := StandardMaterial3D.new()
			material.albedo_color = color
			material.roughness = 0.35
			traffic_dim_materials.append(material)
	return traffic_dim_materials[index]


func _create_traffic_car(axis: String, direction: int, start: float, index: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7331 + index * 31 + (1 if axis == "x" else 0) + direction * 7
	var paints := [Color(0.72, 0.12, 0.09), Color(0.08, 0.34, 0.62), Color(0.72, 0.69, 0.59), Color(0.12, 0.16, 0.19), Color(0.63, 0.48, 0.22)]
	var paint := _mat(paints[rng.randi_range(0, paints.size() - 1)], 0.2)
	paint.metallic = 0.72
	var glass := _mat(Color(0.018, 0.075, 0.105), 0.12)
	glass.metallic = 0.24
	var rubber := _mat(Color(0.018, 0.02, 0.023), 0.96)
	var chrome := _mat(Color(0.58, 0.63, 0.67), 0.2)
	chrome.metallic = 0.82
	var headlamp := _glow_material(Color(1.0, 0.84, 0.58))
	var taillamp := _glow_material(Color(0.95, 0.035, 0.025))
	var car := AnimatableBody3D.new()
	car.name = "TrafficCar_%s_%d_%d" % [axis, direction, index]
	car.sync_to_physics = true
	var lane := -float(direction) * 2.1
	if axis == "x":
		car.position = Vector3(start, 0, lane)
		car.rotation.y = -PI * 0.5 if direction > 0 else PI * 0.5
	else:
		car.position = Vector3(lane, 0, start)
		car.rotation.y = PI if direction > 0 else 0.0
	add_child(car)
	_add_car_box(car, "Chassis", Vector3(1.9, 0.4, 3.55), Vector3(0, 0.65, 0), rubber)
	_add_car_box(car, "Body", Vector3(2.05, 0.62, 3.8), Vector3(0, 0.92, 0), paint)
	_add_car_box(car, "Hood", Vector3(1.92, 0.18, 1.02), Vector3(0, 1.28, -1.32), paint)
	_add_car_box(car, "Cabin", Vector3(1.62, 0.72, 1.85), Vector3(0, 1.49, 0.05), glass)
	_add_car_box(car, "Roof", Vector3(1.52, 0.12, 1.65), Vector3(0, 1.88, 0.05), paint)
	_add_car_box(car, "FrontWindshield", Vector3(1.42, 0.48, 0.075), Vector3(0, 1.52, -0.91), glass)
	_add_car_box(car, "RearWindshield", Vector3(1.38, 0.46, 0.075), Vector3(0, 1.52, 1.02), glass)
	_add_car_box(car, "FrontBumper", Vector3(2.0, 0.20, 0.16), Vector3(0, 0.63, -1.96), chrome)
	_add_car_box(car, "RearBumper", Vector3(2.0, 0.20, 0.16), Vector3(0, 0.63, 1.96), chrome)
	_add_car_box(car, "FrontGrille", Vector3(0.68, 0.23, 0.045), Vector3(0, 0.99, -1.955), rubber)
	for side in [-1.0, 1.0]:
		_add_car_box(car, "SideWindowFront", Vector3(0.07, 0.43, 0.75), Vector3(side * 0.835, 1.50, -0.45), glass)
		_add_car_box(car, "SideWindowRear", Vector3(0.07, 0.43, 0.64), Vector3(side * 0.835, 1.50, 0.52), glass)
		_add_car_box(car, "SideMirror", Vector3(0.18, 0.15, 0.26), Vector3(side * 1.03, 1.43, -0.66), chrome)
		_add_car_box(car, "DoorHandleFront", Vector3(0.045, 0.055, 0.28), Vector3(side * 1.04, 1.03, -0.38), chrome)
		_add_car_box(car, "DoorHandleRear", Vector3(0.045, 0.055, 0.25), Vector3(side * 1.04, 1.03, 0.54), chrome)
	var vehicle_collision := CollisionShape3D.new()
	var vehicle_shape := BoxShape3D.new()
	vehicle_shape.size = Vector3(2.1, 1.55, 3.9)
	vehicle_collision.shape = vehicle_shape
	vehicle_collision.position.y = 1.0
	car.add_child(vehicle_collision)
	for side in [-1.0, 1.0]:
		for axle in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			wheel.name = "Wheel"
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.37
			wheel_mesh.bottom_radius = 0.37
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(side, 0.48, axle * 1.22)
			wheel.rotation.z = PI * 0.5
			wheel.material_override = rubber
			car.add_child(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.16
			hub_mesh.bottom_radius = 0.16
			hub_mesh.height = 0.23
			hub.mesh = hub_mesh
			hub.position = wheel.position
			hub.rotation.z = PI * 0.5
			hub.material_override = chrome
			car.add_child(hub)
		_add_car_box(car, "Headlight", Vector3(0.42, 0.16, 0.06), Vector3(side * 0.66, 0.98, -1.94), headlamp)
		_add_car_box(car, "TailLight", Vector3(0.34, 0.18, 0.06), Vector3(side * 0.69, 0.98, 1.94), taillamp)
	traffic_cars.append({"root": car, "axis": axis, "direction": direction, "position": start, "speed": rng.randf_range(5.0, 7.0), "lane": lane})

func _add_car_box(parent: Node3D, label: String, dimensions: Vector3, pos: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.position = pos
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)


func _update_traffic(delta: float) -> void:
	if traffic_cars.is_empty():
		return
	traffic_elapsed += delta
	for car_data in traffic_cars:
		if car_data.get("axis", "") == "route":
			_update_route_car(car_data, delta)
			continue
		var direction := int(car_data["direction"])
		var car: Node3D = car_data["root"]
		var position_value := float(car_data["position"])
		position_value += float(direction) * float(car_data["speed"]) * delta
		if direction > 0 and position_value > 108.0:
			position_value = -108.0
		elif direction < 0 and position_value < -108.0:
			position_value = 108.0
		car_data["position"] = position_value
		if car_data["axis"] == "x":
			car.position = Vector3(position_value, 0.0, float(car_data["lane"]))
		else:
			car.position = Vector3(float(car_data["lane"]), 0.0, position_value)
		for child in car.get_children():
			if child is MeshInstance3D and child.name == "Wheel":
				child.rotate_x(delta * float(direction) * 7.0)

func _create_town() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4127
	for x in range(-6, 7):
		for z in range(-6, 7):
			var reserved_park_plot := (x == -3 or x == -2) and (z == -3 or z == -2)
			var reserved_parking_plot := (x == 2 or x == 3) and (z == 2 or z == 3)
			var reserved_home_plot := (x == -3 or x == -2) and (z == 2 or z == 3)
			var reserved_forest_plot := x >= 3 and x <= 6 and z <= -3 and z >= -6
			if abs(x) <= 1 or abs(z) <= 1 or reserved_park_plot or reserved_parking_plot or reserved_home_plot or reserved_forest_plot:
				continue
			var width := rng.randf_range(6.0, 9.0)
			var depth := rng.randf_range(6.0, 9.0)
			var height := float(rng.randi_range(2, 5)) * rng.randf_range(2.8, 3.2)
			var building := StaticBody3D.new()
			building.name = "Building_%d_%d" % [x, z]
			building.position = Vector3(x * 16.0, height * 0.5, z * 16.0)
			add_child(building)
			var facade := MeshInstance3D.new()
			var box_mesh := BoxMesh.new()
			box_mesh.size = Vector3(width, height, depth)
			facade.mesh = box_mesh
			var facade_index := abs(x * 13 + z * 7) % building_facade_materials.size()
			facade.material_override = building_facade_materials[facade_index] if not building_facade_materials.is_empty() else plaster_material
			building.add_child(facade)
			var roof := MeshInstance3D.new()
			var roof_mesh := BoxMesh.new()
			roof_mesh.size = Vector3(width + 0.55, 0.28, depth + 0.55)
			roof.mesh = roof_mesh
			roof.position.y = height * 0.5 + 0.14
			roof.material_override = _mat(Color(0.105, 0.125, 0.15), 0.72)
			building.add_child(roof)
			_add_windows(building, width, height, depth)
			_add_building_details(building, width, height, depth)
			var collision := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = Vector3(width, height, depth)
			collision.shape = shape
			building.add_child(collision)

func _add_windows(parent: Node3D, width: float, height: float, depth: float) -> void:
	var glass := _mat(Color(0.055, 0.18, 0.25), 0.12)
	glass.metallic = 0.26
	var frame := _mat(Color(0.20, 0.23, 0.25), 0.36)
	frame.metallic = 0.56
	for floor_index in range(int(height / 3.0)):
		for side in [-1, 1]:
			for column in range(2):
				var x_pos := (float(column) - 0.5) * width * 0.48
				var y_pos := -height * 0.5 + 1.8 + float(floor_index) * 3.0
				var z_pos := float(side) * (depth * 0.5 + 0.055)
				_add_parent_box(parent, "FacadeGlass_%d_%d_%d" % [floor_index, side, column], Vector3(x_pos, y_pos, z_pos), Vector3(0.96, 1.28, 0.07), glass)
				_add_parent_box(parent, "WindowFrameLeft", Vector3(x_pos - 0.53, y_pos, z_pos), Vector3(0.075, 1.48, 0.12), frame)
				_add_parent_box(parent, "WindowFrameRight", Vector3(x_pos + 0.53, y_pos, z_pos), Vector3(0.075, 1.48, 0.12), frame)
				_add_parent_box(parent, "WindowFrameTop", Vector3(x_pos, y_pos + 0.70, z_pos), Vector3(1.12, 0.075, 0.12), frame)
				_add_parent_box(parent, "WindowFrameBottom", Vector3(x_pos, y_pos - 0.70, z_pos), Vector3(1.12, 0.075, 0.12), frame)

func _create_roundabout() -> void:
	var plaza := StaticBody3D.new()
	plaza.name = "CentralRoundabout"
	add_child(plaza)
	var asphalt_disc := MeshInstance3D.new()
	asphalt_disc.name = "RoundaboutPavedApron"
	var disc := CylinderMesh.new()
	disc.top_radius = 11.7
	disc.bottom_radius = 11.7
	disc.height = 0.12
	disc.radial_segments = 96
	asphalt_disc.mesh = disc
	asphalt_disc.position.y = 0.055
	asphalt_disc.material_override = asphalt_material
	plaza.add_child(asphalt_disc)

	var ring := MeshInstance3D.new()
	ring.name = "CircularDrivingLane"
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(96):
		var a0 := TAU * float(i) / 96.0
		var a1 := TAU * float(i + 1) / 96.0
		var i0 := Vector3(cos(a0) * 7.15, 0.135, sin(a0) * 7.15)
		var i1 := Vector3(cos(a1) * 7.15, 0.135, sin(a1) * 7.15)
		var o0 := Vector3(cos(a0) * 10.25, 0.135, sin(a0) * 10.25)
		var o1 := Vector3(cos(a1) * 10.25, 0.135, sin(a1) * 10.25)
		surface.add_vertex(i0)
		surface.add_vertex(i1)
		surface.add_vertex(o0)
		surface.add_vertex(i1)
		surface.add_vertex(o1)
		surface.add_vertex(o0)
	surface.generate_normals()
	ring.mesh = surface.commit()
	ring.material_override = _mat(Color(0.19, 0.21, 0.22), 0.88)
	plaza.add_child(ring)

	var island := MeshInstance3D.new()
	island.name = "LandscapedCenterIsland"
	var island_mesh := CylinderMesh.new()
	island_mesh.top_radius = 6.85
	island_mesh.bottom_radius = 6.85
	island_mesh.height = 0.34
	island_mesh.radial_segments = 96
	island.mesh = island_mesh
	island.position.y = 0.17
	island.material_override = stone_material
	plaza.add_child(island)
	var island_collision := CollisionShape3D.new()
	var island_shape := CylinderShape3D.new()
	island_shape.radius = 6.85
	island_shape.height = 0.36
	island_collision.shape = island_shape
	island_collision.position.y = 0.17
	plaza.add_child(island_collision)

	var lawn := MeshInstance3D.new()
	lawn.name = "RoundaboutGarden"
	var lawn_mesh := CylinderMesh.new()
	lawn_mesh.top_radius = 5.95
	lawn_mesh.bottom_radius = 5.95
	lawn_mesh.height = 0.10
	lawn_mesh.radial_segments = 96
	lawn.mesh = lawn_mesh
	lawn.position.y = 0.39
	lawn.material_override = _mat(Color(0.20, 0.38, 0.22), 0.98)
	plaza.add_child(lawn)

	var fountain_base := MeshInstance3D.new()
	var fountain_mesh := CylinderMesh.new()
	fountain_mesh.top_radius = 1.25
	fountain_mesh.bottom_radius = 1.42
	fountain_mesh.height = 0.42
	fountain_base.mesh = fountain_mesh
	fountain_base.position.y = 0.65
	fountain_base.material_override = _mat(Color(0.48, 0.52, 0.53), 0.48)
	plaza.add_child(fountain_base)
	var water := MeshInstance3D.new()
	var water_mesh := CylinderMesh.new()
	water_mesh.top_radius = 1.05
	water_mesh.bottom_radius = 1.05
	water_mesh.height = 0.08
	water.mesh = water_mesh
	water.position.y = 0.90
	water.material_override = _glow_material(Color(0.035, 0.36, 0.52))
	plaza.add_child(water)
	var spire := MeshInstance3D.new()
	var spire_mesh := CylinderMesh.new()
	spire_mesh.top_radius = 0.12
	spire_mesh.bottom_radius = 0.27
	spire_mesh.height = 1.25
	spire.mesh = spire_mesh
	spire.position.y = 1.38
	spire.material_override = _mat(Color(0.68, 0.72, 0.72), 0.3)
	plaza.add_child(spire)


func _create_pedestrian_overpasses() -> void:
	var deck_mat := _mat(Color(0.22, 0.29, 0.34), 0.48)
	var rail_mat := _mat(Color(0.10, 0.17, 0.21), 0.38)
	var light_mat := _glow_material(Color(0.04, 0.58, 0.78))
	_create_overpass("NorthOverpass", Vector3(0, 0, -40), "z", deck_mat, rail_mat, light_mat)
	_create_overpass("EastOverpass", Vector3(40, 0, 0), "x", deck_mat, rail_mat, light_mat)


func _create_overpass(label: String, center: Vector3, axis: String, deck_mat: Material, rail_mat: Material, light_mat: Material) -> void:
	var bridge := Node3D.new()
	bridge.name = label
	bridge.position = center
	add_child(bridge)
	var deck_body := StaticBody3D.new()
	bridge.add_child(deck_body)
	var deck := MeshInstance3D.new()
	var deck_box := BoxMesh.new()
	deck_box.size = Vector3(19.0, 0.34, 2.8) if axis == "z" else Vector3(2.8, 0.34, 19.0)
	deck.mesh = deck_box
	deck.position.y = 4.45
	deck.material_override = deck_mat
	deck_body.add_child(deck)
	var deck_collision := CollisionShape3D.new()
	var deck_shape := BoxShape3D.new()
	deck_shape.size = deck_box.size
	deck_collision.shape = deck_shape
	deck_collision.position = deck.position
	deck_body.add_child(deck_collision)
	for side in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		var rail_box := BoxMesh.new()
		rail_box.size = Vector3(19.0, 0.16, 0.16) if axis == "z" else Vector3(0.16, 0.16, 19.0)
		rail.mesh = rail_box
		rail.position = Vector3(0, 5.25, side * 1.28) if axis == "z" else Vector3(side * 1.28, 5.25, 0)
		rail.material_override = rail_mat
		bridge.add_child(rail)
		var glow := MeshInstance3D.new()
		var glow_box := BoxMesh.new()
		glow_box.size = Vector3(18.6, 0.035, 0.035) if axis == "z" else Vector3(0.035, 0.035, 18.6)
		glow.mesh = glow_box
		glow.position = rail.position + Vector3(0, -0.35, 0)
		glow.material_override = light_mat
		bridge.add_child(glow)
	for side in [-1.0, 1.0]:
		_add_overpass_stairs(bridge, axis, side, deck_mat, rail_mat)


func _add_overpass_stairs(bridge: Node3D, axis: String, side: float, step_mat: Material, rail_mat: Material) -> void:
	var rise := 0.42
	var run := 0.68
	for i in range(10):
		var top := 4.45 - float(i + 1) * rise
		var body := StaticBody3D.new()
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(3.4, rise, run) if axis == "z" else Vector3(run, rise, 3.4)
		mesh.mesh = box
		body.position = Vector3(0, top - rise * 0.5, side * (1.7 + (float(i) + 0.5) * run)) if axis == "z" else Vector3(side * (1.7 + (float(i) + 0.5) * run), top - rise * 0.5, 0)
		mesh.material_override = step_mat
		body.add_child(mesh)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box.size
		collision.shape = shape
		body.add_child(collision)
		bridge.add_child(body)
	for rail_side in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.14, 0.14, 7.8) if axis == "z" else Vector3(7.8, 0.14, 0.14)
		rail.mesh = box
		rail.position = Vector3(rail_side * 1.78, 2.45, side * 5.05) if axis == "z" else Vector3(side * 5.05, 2.45, rail_side * 1.78)
		if axis == "z":
			rail.rotation.x = side * atan(4.2 / 6.8)
		else:
			rail.rotation.z = -side * atan(4.2 / 6.8)
		rail.material_override = rail_mat
		bridge.add_child(rail)


func _create_landmarks() -> void:
	_create_roundabout()
	var tower := StaticBody3D.new()
	tower.name = "OldClockTower"
	tower.position = Vector3(0, 9, -24)
	add_child(tower)
	var tower_mesh := MeshInstance3D.new()
	var tower_box := BoxMesh.new()
	tower_box.size = Vector3(7, 18, 7)
	tower_mesh.mesh = tower_box
	tower_mesh.material_override = stone_material
	tower.add_child(tower_mesh)
	var tower_collision := CollisionShape3D.new()
	var tower_shape := BoxShape3D.new()
	tower_shape.size = Vector3(7, 18, 7)
	tower_collision.shape = tower_shape
	tower.add_child(tower_collision)

func _create_courthouse() -> void:
	var court := StaticBody3D.new()
	court.name = "CityCourthouse"
	court.position = Vector3(34.0, 0.0, -2.0)
	add_child(court)
	var stone := _mat(Color(0.67, 0.65, 0.59), 0.88)
	var dark_stone := _mat(Color(0.28, 0.31, 0.34), 0.72)
	var facade := MeshInstance3D.new()
	var facade_mesh := BoxMesh.new()
	facade_mesh.size = Vector3(18.0, 8.0, 3.0)
	facade.mesh = facade_mesh
	facade.position = Vector3(0, 4.0, 0)
	facade.material_override = stone
	court.add_child(facade)
	var facade_collision := CollisionShape3D.new()
	var facade_shape := BoxShape3D.new()
	facade_shape.size = facade_mesh.size
	facade_collision.shape = facade_shape
	facade_collision.position = facade.position
	court.add_child(facade_collision)
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(19.0, 0.55, 3.8)
	roof.mesh = roof_mesh
	roof.position = Vector3(0, 8.25, 0)
	roof.material_override = dark_stone
	court.add_child(roof)
	for x in [-7.0, -3.5, 3.5, 7.0]:
		var column := MeshInstance3D.new()
		var column_mesh := CylinderMesh.new()
		column_mesh.top_radius = 0.42
		column_mesh.bottom_radius = 0.52
		column_mesh.height = 6.8
		column.mesh = column_mesh
		column.position = Vector3(x, 3.45, 1.8)
		column.material_override = stone
		court.add_child(column)
	var sign := Label3D.new()
	sign.text = "CITY COURTHOUSE"
	sign.font_size = 64
	sign.pixel_size = 0.012
	sign.position = Vector3(0, 6.4, 1.62)
	sign.modulate = Color(0.08, 0.18, 0.25)
	court.add_child(sign)
	var entrance := StaticBody3D.new()
	entrance.name = "CourthouseReleasePoint"
	entrance.set_script(INTERACTABLE_SCRIPT)
	entrance.set("display_name", "Courthouse Entrance")
	entrance.set("description", "The courthouse is where the police bring you after an arrest.")
	entrance.set("interaction_type", "courthouse")
	entrance.position = Vector3(34.0, 0.9, 7.0)
	add_child(entrance)
	var marker := MeshInstance3D.new()
	var marker_mesh := BoxMesh.new()
	marker_mesh.size = Vector3(2.4, 0.08, 1.0)
	marker.mesh = marker_mesh
	marker.position.y = -0.82
	marker.material_override = _mat(Color(0.08, 0.55, 0.72), 0.35)
	entrance.add_child(marker)
	var entrance_collision := CollisionShape3D.new()
	var entrance_shape := BoxShape3D.new()
	entrance_shape.size = Vector3(2.8, 2.0, 2.0)
	entrance_collision.shape = entrance_shape
	entrance.add_child(entrance_collision)

func _create_city_services() -> void:
	_spawn_service("Mission Board", "Find your first city mission.", "mission", Vector3(3.5, 0.9, 3.5), Color(0.18, 0.55, 0.78))
	_spawn_service("Work Office", "Take a quick city job.", "job", Vector3(-3.5, 0.9, 3.5), Color(0.78, 0.55, 0.18))
	_spawn_service("Supply Shop", "Buy the animated travel cape for 120 coins, then equip or store it here.", "shop", Vector3(3.5, 0.9, -3.5), Color(0.24, 0.68, 0.42))
	_spawn_service("Small Townhouse", "Purchase your first property.", "property", Vector3(-3.5, 0.9, -3.5), Color(0.64, 0.34, 0.72))
	_create_card_terminal(Vector3(11.1, 0.0, -4.2))

func _create_card_terminal(pos: Vector3) -> void:
	var terminal := StaticBody3D.new()
	terminal.name = "CityCardReader"
	terminal.set_script(INTERACTABLE_SCRIPT)
	terminal.set("display_name", "Card Reader")
	terminal.set("description", "Transfer all your wallet cash to your bank card.")
	terminal.set("interaction_type", "card_terminal")
	terminal.position = pos
	add_child(terminal)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(0.76, 1.35, 0.48)
	body.mesh = body_mesh
	body.position.y = 0.68
	body.material_override = _mat(Color(0.045, 0.075, 0.095), 0.42)
	terminal.add_child(body)
	var screen := MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.48, 0.34, 0.035)
	screen.mesh = screen_mesh
	screen.position = Vector3(0, 1.02, 0.255)
	screen.material_override = _glow_material(Color(0.05, 0.72, 0.95))
	terminal.add_child(screen)
	var slot := MeshInstance3D.new()
	var slot_mesh := BoxMesh.new()
	slot_mesh.size = Vector3(0.34, 0.045, 0.04)
	slot.mesh = slot_mesh
	slot.position = Vector3(0, 0.68, 0.26)
	slot.material_override = _mat(Color(0.01, 0.015, 0.02), 0.3)
	terminal.add_child(slot)
	var keypad := MeshInstance3D.new()
	var keypad_mesh := BoxMesh.new()
	keypad_mesh.size = Vector3(0.38, 0.22, 0.05)
	keypad.mesh = keypad_mesh
	keypad.position = Vector3(0, 0.38, 0.26)
	keypad.material_override = _mat(Color(0.16, 0.21, 0.25), 0.55)
	terminal.add_child(keypad)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.82, 1.45, 0.55)
	collision.shape = shape
	collision.position.y = 0.72
	terminal.add_child(collision)

func _create_supermarket() -> void:
	var center := Vector3(16.0, 0.0, -16.0)
	var store := Node3D.new()
	store.name = "Supermarket"
	store.position = center
	add_child(store)
	var wall_mat := _mat(Color(0.64, 0.67, 0.65), 0.88)
	var floor_mat := _mat(Color(0.34, 0.36, 0.35), 0.92)
	_add_market_wall(store, Vector3(0, 0.12, 0), Vector3(9.4, 0.24, 8.2), floor_mat, "MarketFloor")
	_add_market_wall(store, Vector3(0, 2.1, -4.0), Vector3(9.4, 4.2, 0.3), wall_mat, "MarketBackWall")
	_add_market_wall(store, Vector3(-4.55, 2.1, 0), Vector3(0.3, 4.2, 8.2), wall_mat, "MarketLeftWall")
	_add_market_wall(store, Vector3(4.55, 2.1, 0), Vector3(0.3, 4.2, 8.2), wall_mat, "MarketRightWall")
	_add_market_wall(store, Vector3(-3.45, 2.1, 4.0), Vector3(2.5, 4.2, 0.3), wall_mat, "MarketFrontLeft")
	_add_market_wall(store, Vector3(3.45, 2.1, 4.0), Vector3(2.5, 4.2, 0.3), wall_mat, "MarketFrontRight")
	_add_market_wall(store, Vector3(0, 3.85, 4.0), Vector3(4.6, 0.7, 0.3), wall_mat, "MarketFrontHeader")
	_add_market_wall(store, Vector3(0, 4.25, 0), Vector3(9.5, 0.2, 8.3), _mat(Color(0.12, 0.17, 0.19), 0.68), "MarketRoof")
	var sign_label := Label3D.new()
	sign_label.text = "SUPERMARKET"
	sign_label.position = Vector3(0, 3.65, 4.22)
	sign_label.font_size = 52
	sign_label.modulate = Color(0.18, 0.88, 0.95)
	sign_label.outline_size = 8
	store.add_child(sign_label)
	for shelf_z in [-2.6, -0.2]:
		for shelf_x in [-2.6, 0.0, 2.6]:
			_add_market_wall(store, Vector3(shelf_x, 0.9, shelf_z), Vector3(1.35, 1.8, 0.48), _mat(Color(0.36, 0.25, 0.16), 0.85), "MarketShelf")
			for level in range(3):
				var product_color: Color = [Color(0.18, 0.58, 0.34), Color(0.88, 0.58, 0.15), Color(0.22, 0.52, 0.82)][level]
				_add_market_wall(store, Vector3(shelf_x, 0.45 + float(level) * 0.48, shelf_z + 0.27), Vector3(1.1, 0.22, 0.14), _mat(product_color, 0.72), "ProductRow")
	_add_market_wall(store, Vector3(2.8, 0.72, 2.6), Vector3(2.8, 1.2, 0.8), _mat(Color(0.24, 0.27, 0.29), 0.55), "CheckoutCounter")
	_spawn_service("Supermarket Shift", "Work one store shift and earn $45 cash.", "market_job", Vector3(16.0, 0.9, -12.6), Color(0.17, 0.63, 0.46))
	_spawn_service("Store Shelf", "Take a snack pack from the shelf. This raises your wanted level.", "market_shelf", Vector3(13.1, 0.9, -16.0), Color(0.82, 0.42, 0.18))

func _add_market_wall(parent: Node3D, local_pos: Vector3, dimensions: Vector3, material: Material, node_name: String) -> void:
	var wall_body := StaticBody3D.new()
	wall_body.name = node_name
	wall_body.position = local_pos
	parent.add_child(wall_body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	mesh.material_override = material
	wall_body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	wall_body.add_child(collision)

func _create_police_officer() -> void:
	var officer := CharacterBody3D.new()
	officer.name = "CityPoliceOfficer"
	officer.set_script(load("res://scripts/police.gd"))
	officer.position = Vector3(-12.0, 0.1, -10.0)
	add_child(officer)

func _spawn_service(title: String, info: String, kind: String, pos: Vector3, tint: Color) -> void:
	var item := StaticBody3D.new()
	item.name = "ServiceKiosk_" + kind
	item.set_script(INTERACTABLE_SCRIPT)
	item.set("display_name", title)
	item.set("description", info)
	item.set("interaction_type", kind)
	item.position = pos
	add_child(item)
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.48
	base_mesh.bottom_radius = 0.56
	base_mesh.height = 0.20
	base.mesh = base_mesh
	base.position.y = -0.68
	base.material_override = _mat(Color(0.16, 0.20, 0.23), 0.48)
	item.add_child(base)
	var panel := MeshInstance3D.new()
	panel.name = "KioskBody"
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(0.82, 1.22, 0.18)
	panel.mesh = panel_mesh
	panel.position.y = 0.02
	panel.material_override = _mat(tint.lerp(Color(0.12, 0.16, 0.19), 0.62), 0.48)
	item.add_child(panel)
	var screen := MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.60, 0.42, 0.035)
	screen.mesh = screen_mesh
	screen.position = Vector3(0, 0.20, -0.11)
	screen.material_override = _glow_material(tint.lerp(Color(0.28, 0.58, 0.72), 0.35))
	item.add_child(screen)
	var strip := MeshInstance3D.new()
	var strip_mesh := BoxMesh.new()
	strip_mesh.size = Vector3(0.62, 0.055, 0.04)
	strip.mesh = strip_mesh
	strip.position = Vector3(0, -0.30, -0.12)
	strip.material_override = _mat(tint.lerp(Color(0.22, 0.26, 0.28), 0.48), 0.38)
	item.add_child(strip)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.92, 1.62, 0.70)
	collision.shape = shape
	collision.position.y = -0.02
	item.add_child(collision)

func _create_player() -> void:
	var player := PLAYER_SCENE.instantiate()
	# New games begin inside the two-storey player home. Existing saves still
	# restore the saved position through SaveSystem in the player script.
	player.position = PLAYER_HOME_CENTER + Vector3(0.0, 0.14, 0.0)
	add_child(player)

	# Re-assert the gameplay camera after the player enters the active scene.
	# Some Android startup paths can leave the viewport without an active
	# camera even though the Camera3D node is marked current in the scene file.
	var gameplay_camera := player.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	if gameplay_camera:
		gameplay_camera.current = true
		gameplay_camera.make_current()
	else:
		push_error("STICKMAN STARTUP: Player camera node is missing.")
		var fallback_camera := Camera3D.new()
		fallback_camera.name = "StartupFallbackCamera"
		fallback_camera.position = player.position + Vector3(0.0, 2.8, 5.0)
		fallback_camera.look_at(player.position + Vector3(0.0, 1.0, 0.0), Vector3.UP)
		add_child(fallback_camera)
		fallback_camera.make_current()

func _create_world_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var label := Label.new()
	label.anchor_left = 0.76
	label.anchor_top = 0.025
	label.anchor_right = 0.98
	label.anchor_bottom = 0.09
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.add_theme_color_override("font_color", Color(0.9, 0.8, 0.58))
	label.add_theme_font_size_override("font_size", 16)
	layer.add_child(label)
	clock_label = label

func _mat(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _create_sample_interior() -> void:
	var room_center := PLAYER_HOME_CENTER
	var exterior_stone := _noise_material(Color(0.42, 0.43, 0.43), 0.84, 0.10, 4, 512)
	var interior_wall := _mat(Color(0.78, 0.75, 0.67), 0.9)
	var floor_material := _noise_material(Color(0.38, 0.31, 0.24), 0.72, 0.16, 4, 512)
	var trim_material := _mat(Color(0.16, 0.19, 0.22), 0.42)

	# Ground floor and its collision.
	var floor_body := StaticBody3D.new()
	floor_body.name = "PlayerHomeGroundFloor"
	floor_body.position = room_center + Vector3(0, -0.16, 0)
	add_child(floor_body)
	var floor_mesh := MeshInstance3D.new()
	var floor_box := BoxMesh.new()
	floor_box.size = Vector3(20.0, 0.44, 18.0)
	floor_mesh.mesh = floor_box
	floor_mesh.material_override = floor_material
	floor_body.add_child(floor_mesh)
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = floor_box.size
	floor_collision.shape = floor_shape
	floor_body.add_child(floor_collision)

	# Two-storey exterior shell with a real opening for the front door.
	_add_home_wall(room_center, Vector3(0, 3.65, -8.82), Vector3(20.0, 7.3, 0.36), exterior_stone, "HomeBackWall")
	_add_home_wall(room_center, Vector3(-9.82, 3.65, 0), Vector3(0.36, 7.3, 18.0), exterior_stone, "HomeLeftWall")
	_add_home_wall(room_center, Vector3(9.82, 3.65, 0), Vector3(0.36, 7.3, 18.0), exterior_stone, "HomeRightWall")
	_add_home_wall(room_center, Vector3(-5.55, 3.65, 8.82), Vector3(8.9, 7.3, 0.36), exterior_stone, "HomeFrontLeftWall")
	_add_home_wall(room_center, Vector3(5.55, 3.65, 8.82), Vector3(8.9, 7.3, 0.36), exterior_stone, "HomeFrontRightWall")
	_add_home_wall(room_center, Vector3(0, 6.58, 8.82), Vector3(2.2, 1.45, 0.36), exterior_stone, "HomeDoorHeader")

	# Upper level is split into sections to leave a clear stairwell.
	_add_home_platform(room_center, Vector3(0, 3.76, -5.72), Vector3(19.1, 0.36, 6.0), floor_material, "UpperRearFloor")
	_add_home_platform(room_center, Vector3(-4.0, 3.76, -1.25), Vector3(11.0, 0.36, 3.0), floor_material, "UpperWestFloor")
	_add_home_platform(room_center, Vector3(6.65, 3.76, -2.1), Vector3(5.7, 0.36, 3.25), floor_material, "UpperStairLanding")
	_add_home_wall(room_center, Vector3(0.0, 5.42, -5.5), Vector3(0.18, 3.0, 5.7), interior_wall, "UpperBedroomPartition")
	_add_home_wall(room_center, Vector3(4.0, 5.42, -5.5), Vector3(0.18, 3.0, 5.7), interior_wall, "UpperRoomDivider")
	_add_home_wall(room_center, Vector3(-8.9, 5.42, -4.8), Vector3(0.18, 3.0, 6.0), interior_wall, "UpperWestBedroomSideWall")
	_add_home_wall(room_center, Vector3(8.9, 5.42, -4.8), Vector3(0.18, 3.0, 6.0), interior_wall, "UpperEastBedroomSideWall")
	_add_home_wall(room_center, Vector3(-2.2, 5.42, -2.35), Vector3(5.4, 3.0, 0.18), interior_wall, "UpperLandingBackWall")

	# Smooth, continuous stair ramp: decorative treads have no collision so
	# the player never catches on 31 cm step edges while walking upstairs.
	for step_index in range(12):
		var step_top := float(step_index + 1) * 0.31
		var step_z := 6.75 - (float(step_index) + 0.5) * 0.68
		var stair_step := Node3D.new()
		stair_step.name = "HomeStair_%02d" % step_index
		stair_step.position = room_center + Vector3(6.65, step_top - 0.155, step_z)
		add_child(stair_step)
		var tread := MeshInstance3D.new()
		var tread_box := BoxMesh.new()
		tread_box.size = Vector3(2.2, 0.31, 0.74)
		tread.mesh = tread_box
		tread.material_override = trim_material
		stair_step.add_child(tread)

	var stair_ramp := StaticBody3D.new()
	stair_ramp.name = "HomeStairContinuousWalkableRamp"
	stair_ramp.position = room_center + Vector3(6.65, 1.96, 2.67)
	stair_ramp.rotation.x = atan2(3.76, 8.16)
	add_child(stair_ramp)
	var ramp_mesh := MeshInstance3D.new()
	var ramp_box := BoxMesh.new()
	ramp_box.size = Vector3(2.12, 0.18, 8.99)
	ramp_mesh.mesh = ramp_box
	ramp_mesh.material_override = _mat(Color(0.20, 0.23, 0.27), 0.88)
	stair_ramp.add_child(ramp_mesh)
	var ramp_collision := CollisionShape3D.new()
	var ramp_shape := BoxShape3D.new()
	ramp_shape.size = ramp_box.size
	ramp_collision.shape = ramp_shape
	stair_ramp.add_child(ramp_collision)

	# Solid guard rails on both sides of the stair opening.
	for side in [-1.0, 1.0]:
		var stair_rail := MeshInstance3D.new()
		var rail_box := BoxMesh.new()
		rail_box.size = Vector3(0.14, 0.16, 8.7)
		stair_rail.mesh = rail_box
		stair_rail.position = room_center + Vector3(6.65 + side * 1.18, 2.18, 2.67)
		stair_rail.rotation.x = atan2(3.76, 8.16)
		stair_rail.material_override = trim_material
		add_child(stair_rail)

	# Roof / ceiling, front glazing, and warm interior lighting.
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(20.2, 0.32, 18.2)
	roof.mesh = roof_mesh
	roof.position = room_center + Vector3(0, 7.38, 0)
	roof.material_override = trim_material
	add_child(roof)
	for window_x in [-6.2, 6.2]:
		for floor_y in [2.45, 5.35]:
			_add_room_box("HomeWindowFrame", room_center + Vector3(window_x, floor_y, 8.64), Vector3(2.15, 1.72, 0.12), trim_material)
			_add_room_box("HomeWindowGlass", room_center + Vector3(window_x, floor_y, 8.55), Vector3(1.78, 1.35, 0.045), _mat(Color(0.075, 0.22, 0.31), 0.12))
	for light_pos in [Vector3(-5.0, 6.95, -5.0), Vector3(0.0, 6.95, 1.0), Vector3(-5.0, 2.95, 1.5)]:
		_add_room_box("WarmCeilingLight", room_center + light_pos, Vector3(1.05, 0.08, 0.42), _glow_material(Color(1.0, 0.73, 0.42)))
	# Actual omni lights illuminate both floors; emissive meshes alone do not light the room.
	for light_data in [
		{"pos": Vector3(-5.0, 5.9, -5.0), "energy": 1.35, "range": 11.0},
		{"pos": Vector3(0.0, 5.9, 1.0), "energy": 1.15, "range": 10.0},
		{"pos": Vector3(-5.0, 2.35, 1.5), "energy": 1.45, "range": 12.0},
		{"pos": Vector3(5.5, 2.35, 4.0), "energy": 0.9, "range": 8.0}
	]:
		var room_light := OmniLight3D.new()
		room_light.name = "HomeInteriorLight"
		room_light.position = room_center + light_data["pos"]
		room_light.light_color = Color(1.0, 0.79, 0.60)
		room_light.light_energy = float(light_data["energy"])
		room_light.omni_range = float(light_data["range"])
		room_light.shadow_enabled = false
		add_child(room_light)

	_create_interior_furniture(room_center)
	_create_storage_chest(room_center)
	_create_home_door(room_center)
	_create_home_marker(room_center)
	_create_home_exterior_details(room_center)
	_create_home_interior_finish(room_center)
	_spawn_door("Townhouse Entrance", "Return to the city through the front entrance.", Vector3(7, 1, 10), room_center + Vector3(0, 0.18, 6.2), "Welcome home.", true)
	_spawn_door("Exit Player Home", "Return to the city plaza.", room_center + Vector3(4.0, 1.0, 7.0), Vector3(7, 1, 12), "You returned to the city.", false)

func _create_storage_chest(room_center: Vector3) -> void:
	var chest := StaticBody3D.new()
	chest.name = "HomeStorageChest"
	chest.set_script(INTERACTABLE_SCRIPT)
	chest.set("display_name", "Storage Chest")
	chest.set("description", "Open your stored items.")
	chest.set("interaction_type", "storage_chest")
	chest.position = room_center + Vector3(-4.2, 0.43, -3.6)
	add_child(chest)
	var base := MeshInstance3D.new()
	var base_mesh := BoxMesh.new()
	base_mesh.size = Vector3(1.35, 0.82, 0.9)
	base.mesh = base_mesh
	base.material_override = _mat(Color(0.35, 0.19, 0.075), 0.78)
	chest.add_child(base)
	var lid := MeshInstance3D.new()
	var lid_mesh := BoxMesh.new()
	lid_mesh.size = Vector3(1.4, 0.2, 0.95)
	lid.mesh = lid_mesh
	lid.position.y = 0.5
	lid.material_override = _mat(Color(0.48, 0.27, 0.11), 0.68)
	chest.add_child(lid)
	var latch := MeshInstance3D.new()
	var latch_mesh := BoxMesh.new()
	latch_mesh.size = Vector3(0.16, 0.28, 0.08)
	latch.mesh = latch_mesh
	latch.position = Vector3(0, 0.18, -0.49)
	latch.material_override = _mat(Color(0.82, 0.65, 0.25), 0.35)
	chest.add_child(latch)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.45, 1.1, 1.0)
	collision.shape = shape
	collision.position.y = 0.05
	chest.add_child(collision)


func _spawn_door(title: String, info: String, pos: Vector3, destination: Vector3, feedback: String, enters_home: bool = false) -> void:
	var portal := Area3D.new()
	portal.set_script(load("res://scripts/door_portal.gd"))
	portal.set("display_name", title)
	portal.set("destination", destination)
	portal.set("message", feedback)
	portal.set("enters_home", enters_home)
	portal.position = pos
	add_child(portal)
	var mesh := MeshInstance3D.new()
	var frame := BoxMesh.new()
	frame.size = Vector3(1.4, 2.3, 0.18)
	mesh.mesh = frame
	mesh.material_override = _mat(Color(0.08, 0.65, 0.86), 0.32)
	portal.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 2.5, 1.3)
	collision.shape = shape
	portal.add_child(collision)

func _create_residents() -> void:
	var residents := [
		["Mira the Merchant", "The supply shop has useful items for long journeys.", Vector3(8.25, 0.1, 5.5)],
		["Old Rowan", "The clock tower is the oldest landmark in this district.", Vector3(-8.25, 0.1, 5.0)],
		["Kai the Courier", "The town office always has small jobs available.", Vector3(8.25, 0.1, -10.0)],
		["Lena the Builder", "Some houses are for sale. Save your coins!", Vector3(-8.25, 0.1, -9.5)],
		["Noah the Explorer", "Try jumping near low obstacles to vault across them.", Vector3(14.0, 0.1, 8.25)],
		["Ari the Guide", "Explore the plaza, then visit the townhouse entrance.", Vector3(-14.0, 0.1, -8.25)],
		["Milo the Student", "The crosswalk lights change automatically. Wait for green.", Vector3(8.25, 0.1, 13.0)],
		["Nora the Photographer", "The old district looks beautiful at sunset.", Vector3(-8.25, 0.1, -14.0)],
		["Evan the Musician", "You can explore the side streets beyond the plaza.", Vector3(27.25, 0.1, 8.0)],
		["Sana the Gardener", "The small parks are tucked between the city blocks.", Vector3(-27.25, 0.1, -8.0)]
	]
	for resident_index in range(residents.size()):
		var resident: Array = residents[resident_index]
		var npc := CharacterBody3D.new()
		npc.set_script(load("res://scripts/npc.gd"))
		npc.set("display_name", resident[0])
		npc.set("dialogue", resident[1])
		npc.set("wander_radius", 105.0)
		npc.set("move_speed", 1.42 + float(resident_index % 4) * 0.13)
		npc.set("schedule_offset", float(resident_index) * 0.087)
		npc.position = resident[2]
		add_child(npc)

func _create_city_decor() -> void:
	# Street corridors stay clear; all dense planting is grouped into the city park.
	for i in range(-4, 5):
		for side in [-1, 1]:
			var lamp := MeshInstance3D.new()
			lamp.name = "StreetLamp_%d_%d" % [i, side]
			var pole := CylinderMesh.new()
			pole.top_radius = 0.055
			pole.bottom_radius = 0.105
			pole.height = 4.6
			lamp.mesh = pole
			lamp.position = Vector3(float(i) * 22.0 + 9.0, 2.3, float(side) * 10.5)
			lamp.material_override = _mat(Color(0.10, 0.13, 0.17), 0.42)
			add_child(lamp)
			var arm := MeshInstance3D.new()
			var arm_mesh := BoxMesh.new()
			arm_mesh.size = Vector3(0.8, 0.08, 0.08)
			arm.mesh = arm_mesh
			arm.position = lamp.position + Vector3(0.34, 2.02, 0)
			arm.material_override = _mat(Color(0.12, 0.15, 0.18), 0.38)
			add_child(arm)
			var lantern := MeshInstance3D.new()
			var globe := SphereMesh.new()
			globe.radius = 0.19
			globe.height = 0.38
			lantern.mesh = globe
			lantern.position = lamp.position + Vector3(0.62, 1.96, 0)
			lantern.material_override = _glow_material(Color(1.0, 0.72, 0.38))
			add_child(lantern)

func _create_flying_birds() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 93417
	var feather_material := _mat(Color(0.105, 0.12, 0.14), 0.82)
	var belly_material := _mat(Color(0.42, 0.39, 0.34), 0.9)
	var beak_material := _mat(Color(0.78, 0.48, 0.16), 0.68)
	# Several independent flocks enter from different map edges at intervals.
	for flock_index in range(5):
		var flock: Array[Dictionary] = []
		var bird_count := rng.randi_range(4, 6)
		for index in range(bird_count):
			var bird := Node3D.new()
			bird.name = "SkyBird_%02d_%02d" % [flock_index, index]
			add_child(bird)
			var body := MeshInstance3D.new()
			var body_mesh := SphereMesh.new()
			body_mesh.radius = 0.13
			body_mesh.height = 0.22
			body.mesh = body_mesh
			body.scale = Vector3(0.72, 0.72, 1.55)
			body.material_override = feather_material
			bird.add_child(body)
			var belly := MeshInstance3D.new()
			var belly_mesh := SphereMesh.new()
			belly_mesh.radius = 0.105
			belly_mesh.height = 0.15
			belly.mesh = belly_mesh
			belly.position = Vector3(0, -0.055, -0.005)
			belly.scale = Vector3(0.7, 0.44, 1.2)
			belly.material_override = belly_material
			bird.add_child(belly)
			var head := MeshInstance3D.new()
			var head_mesh := SphereMesh.new()
			head_mesh.radius = 0.085
			head_mesh.height = 0.16
			head.mesh = head_mesh
			head.position = Vector3(0, 0.035, -0.145)
			head.material_override = feather_material
			bird.add_child(head)
			var beak := MeshInstance3D.new()
			var beak_mesh := CylinderMesh.new()
			beak_mesh.top_radius = 0.0
			beak_mesh.bottom_radius = 0.035
			beak_mesh.height = 0.12
			beak.mesh = beak_mesh
			beak.position = Vector3(0, 0.015, -0.245)
			beak.rotation.x = -PI * 0.5
			beak.material_override = beak_material
			bird.add_child(beak)
			var left_wing := Node3D.new()
			left_wing.position = Vector3(-0.085, 0.025, 0.015)
			bird.add_child(left_wing)
			var left_wing_mesh := MeshInstance3D.new()
			var left_shape := SphereMesh.new()
			left_shape.radius = 0.12
			left_shape.height = 0.12
			left_wing_mesh.mesh = left_shape
			left_wing_mesh.position.x = -0.205
			left_wing_mesh.scale = Vector3(2.15, 0.18, 0.78)
			left_wing_mesh.material_override = feather_material
			left_wing.add_child(left_wing_mesh)
			var right_wing := Node3D.new()
			right_wing.position = Vector3(0.085, 0.025, 0.015)
			bird.add_child(right_wing)
			var right_wing_mesh := MeshInstance3D.new()
			var right_shape := SphereMesh.new()
			right_shape.radius = 0.12
			right_shape.height = 0.12
			right_wing_mesh.mesh = right_shape
			right_wing_mesh.position.x = 0.205
			right_wing_mesh.scale = Vector3(2.15, 0.18, 0.78)
			right_wing_mesh.material_override = feather_material
			right_wing.add_child(right_wing_mesh)
			bird.visible = false
			flock.append({
				"root": bird,
				"left_wing": left_wing,
				"right_wing": right_wing,
				"offset": Vector3(rng.randf_range(-2.8, 2.8), rng.randf_range(-1.6, 1.6), rng.randf_range(-2.8, 2.8)),
				"phase": rng.randf_range(0.0, TAU)
			})
		var flock_data := {
			"birds": flock,
			"active": false,
			"wait": float(flock_index) * 3.2 + rng.randf_range(0.5, 2.0),
			"progress": 0.0,
			"speed": rng.randf_range(0.018, 0.028),
			"start": Vector3.ZERO,
			"finish": Vector3.ZERO
		}
		flying_birds.append(flock_data)


func _start_bird_flock(flock_data: Dictionary) -> void:
	var side_index := randi_range(0, 3)
	var side_value := 112.0
	var height := randf_range(25.0, 39.0)
	var start_point := Vector3.ZERO
	var finish_point := Vector3.ZERO
	match side_index:
		0:
			start_point = Vector3(-side_value, height, randf_range(-85.0, 85.0))
			finish_point = Vector3(side_value, height + randf_range(-3.0, 3.0), randf_range(-85.0, 85.0))
		1:
			start_point = Vector3(side_value, height, randf_range(-85.0, 85.0))
			finish_point = Vector3(-side_value, height + randf_range(-3.0, 3.0), randf_range(-85.0, 85.0))
		2:
			start_point = Vector3(randf_range(-85.0, 85.0), height, -side_value)
			finish_point = Vector3(randf_range(-85.0, 85.0), height + randf_range(-3.0, 3.0), side_value)
		_:
			start_point = Vector3(randf_range(-85.0, 85.0), height, side_value)
			finish_point = Vector3(randf_range(-85.0, 85.0), height + randf_range(-3.0, 3.0), -side_value)
	flock_data["start"] = start_point
	flock_data["finish"] = finish_point
	flock_data["progress"] = 0.0
	flock_data["speed"] = randf_range(0.018, 0.028)
	flock_data["active"] = true
	for bird_data in flock_data["birds"]:
		(bird_data["root"] as Node3D).visible = true

func _create_rolling_hills() -> void:
	_create_hill_mound("NorthwestRollingRise", Vector3(-44.0, 0.0, -18.0), 13.0, 3.1, 507)
	_create_hill_mound("SoutheastRollingRise", Vector3(44.0, 0.0, 18.0), 13.0, 2.7, 814)


func _create_hill_mound(label: String, center: Vector3, radius: float, peak_height: float, seed_value: int) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.22
	noise.fractal_octaves = 3
	noise.fractal_gain = 0.48
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := 28
	for z_index in range(segments + 1):
		for x_index in range(segments + 1):
			var local_x := -radius + (2.0 * radius * float(x_index) / float(segments))
			var local_z := -radius + (2.0 * radius * float(z_index) / float(segments))
			var local_y := _hill_height(local_x, local_z, radius, peak_height, noise)
			surface.set_uv(Vector2((local_x / radius + 1.0) * 0.5, (local_z / radius + 1.0) * 0.5))
			surface.add_vertex(Vector3(local_x, local_y, local_z))
	for z_index in range(segments):
		for x_index in range(segments):
			var a := z_index * (segments + 1) + x_index
			var b := a + 1
			var c := a + segments + 1
			var d := c + 1
			surface.add_index(a)
			surface.add_index(c)
			surface.add_index(b)
			surface.add_index(b)
			surface.add_index(c)
			surface.add_index(d)
	surface.generate_normals()
	var hill_mesh := surface.commit()
	var hill_body := StaticBody3D.new()
	hill_body.name = label
	hill_body.position = center
	add_child(hill_body)
	var hill_visual := MeshInstance3D.new()
	hill_visual.mesh = hill_mesh
	hill_visual.material_override = terrain_material
	hill_body.add_child(hill_visual)
	var hill_collision := CollisionShape3D.new()
	hill_collision.shape = hill_mesh.create_trimesh_shape()
	hill_body.add_child(hill_collision)

	var rock_material := _mat(Color(0.35, 0.34, 0.31), 0.98)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 44
	for rock_index in range(16):
		var angle := rng.randf_range(0.0, TAU)
		var distance := rng.randf_range(radius * 0.38, radius * 0.91)
		var rock_x := cos(angle) * distance
		var rock_z := sin(angle) * distance
		var rock := MeshInstance3D.new()
		var rock_mesh := SphereMesh.new()
		rock_mesh.radius = 0.5
		rock_mesh.height = 0.85
		rock.mesh = rock_mesh
		rock.position = Vector3(rock_x, _hill_height(rock_x, rock_z, radius, peak_height, noise) + 0.16, rock_z)
		rock.scale = Vector3(rng.randf_range(0.25, 0.72), rng.randf_range(0.18, 0.48), rng.randf_range(0.22, 0.62))
		rock.rotation = Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(0.0, TAU), rng.randf_range(-0.2, 0.2))
		rock.material_override = rock_material
		hill_body.add_child(rock)

func _hill_height(local_x: float, local_z: float, radius: float, peak_height: float, noise: FastNoiseLite) -> float:
	var distance := Vector2(local_x, local_z).length()
	var edge := clampf(1.0 - distance / radius, 0.0, 1.0)
	var natural_variation := noise.get_noise_2d(local_x + radius * 2.0, local_z - radius) * 0.10 * edge
	return maxf(0.0, peak_height * pow(edge, 1.62) + natural_variation)


func _create_walkable_staircases() -> void:
	var stone_tread := _mat(Color(0.49, 0.46, 0.40), 0.93)
	var riser_stone := _mat(Color(0.31, 0.32, 0.31), 0.96)
	var rail_material := _mat(Color(0.105, 0.13, 0.15), 0.48)
	_create_staircase("WestTerraceStairs", Vector3(-17.0, 0.0, 14.0), Vector3(1, 0, 0), 12, 0.36, 0.14, 3.5, stone_tread, riser_stone, rail_material)
	_create_staircase("EastTerraceStairs", Vector3(17.0, 0.0, -14.0), Vector3(-1, 0, 0), 12, 0.36, 0.14, 3.5, stone_tread, riser_stone, rail_material)


func _create_staircase(label: String, start: Vector3, forward: Vector3, step_count: int, tread_depth: float, step_height: float, width: float, tread_material: Material, riser_material: Material, rail_material: Material) -> void:
	var stair_root := Node3D.new()
	stair_root.name = label
	stair_root.position = start
	add_child(stair_root)
	stair_root.look_at(start + forward.normalized(), Vector3.UP)
	var total_run := float(step_count) * tread_depth
	var total_rise := float(step_count) * step_height
	var slope_angle := atan2(total_rise, total_run)

	for step_index in range(step_count):
		var tread_body := StaticBody3D.new()
		tread_body.name = "StoneTread_%02d" % step_index
		stair_root.add_child(tread_body)
		var tread_box := BoxMesh.new()
		tread_box.size = Vector3(width, step_height, tread_depth + 0.06)
		var tread_mesh := MeshInstance3D.new()
		tread_mesh.mesh = tread_box
		tread_mesh.position = Vector3(0, (step_index + 1) * step_height - step_height * 0.5, -(step_index * tread_depth + tread_depth * 0.5))
		tread_mesh.material_override = tread_material
		tread_body.add_child(tread_mesh)
		var tread_collision := CollisionShape3D.new()
		var tread_shape := BoxShape3D.new()
		tread_shape.size = tread_box.size
		tread_collision.shape = tread_shape
		tread_collision.position = tread_mesh.position
		tread_body.add_child(tread_collision)

		var riser := MeshInstance3D.new()
		var riser_box := BoxMesh.new()
		riser_box.size = Vector3(width, step_height + 0.025, 0.09)
		riser.mesh = riser_box
		riser.position = Vector3(0, (step_index + 0.5) * step_height, -((step_index + 1) * tread_depth))
		riser.material_override = riser_material
		tread_body.add_child(riser)

		var edge_strip := MeshInstance3D.new()
		var strip_box := BoxMesh.new()
		strip_box.size = Vector3(width - 0.08, 0.035, 0.055)
		edge_strip.mesh = strip_box
		edge_strip.position = tread_mesh.position + Vector3(0, step_height * 0.5 + 0.008, -tread_depth * 0.5 + 0.012)
		edge_strip.material_override = _mat(Color(0.68, 0.61, 0.48), 0.86)
		tread_body.add_child(edge_strip)

	for side in [-1.0, 1.0]:
		for post_index in range(step_count + 1):
			var post := MeshInstance3D.new()
			var post_mesh := CylinderMesh.new()
			post_mesh.top_radius = 0.055
			post_mesh.bottom_radius = 0.075
			post_mesh.height = 0.92
			post.mesh = post_mesh
			post.position = Vector3(side * (width * 0.5 + 0.10), post_index * step_height + 0.46, -(post_index * tread_depth))
			post.material_override = rail_material
			stair_root.add_child(post)
		var rail := MeshInstance3D.new()
		var rail_box := BoxMesh.new()
		rail_box.size = Vector3(0.13, 0.13, sqrt(total_run * total_run + total_rise * total_rise))
		rail.mesh = rail_box
		rail.position = Vector3(side * (width * 0.5 + 0.10), total_rise * 0.5 + 0.88, -total_run * 0.5)
		rail.rotation.x = slope_angle
		rail.material_override = rail_material
		stair_root.add_child(rail)

	var ramp_body := StaticBody3D.new()
	ramp_body.name = "AccessibleSideRamp"
	ramp_body.position = Vector3(width * 0.5 + 1.15, total_rise * 0.5, -total_run * 0.5)
	ramp_body.rotation.x = slope_angle
	stair_root.add_child(ramp_body)
	var ramp_box := BoxMesh.new()
	ramp_box.size = Vector3(1.65, 0.18, sqrt(total_run * total_run + total_rise * total_rise))
	var ramp_mesh := MeshInstance3D.new()
	ramp_mesh.mesh = ramp_box
	ramp_mesh.material_override = riser_material
	ramp_body.add_child(ramp_mesh)
	var ramp_collision := CollisionShape3D.new()
	var ramp_shape := BoxShape3D.new()
	ramp_shape.size = ramp_box.size
	ramp_collision.shape = ramp_shape
	ramp_body.add_child(ramp_collision)

	var top_landing := StaticBody3D.new()
	top_landing.name = "UpperLanding"
	top_landing.position = Vector3(0, total_rise - 0.1, -(total_run + 0.72))
	stair_root.add_child(top_landing)
	var landing_box := BoxMesh.new()
	landing_box.size = Vector3(width + 0.6, 0.2, 1.5)
	var landing_mesh := MeshInstance3D.new()
	landing_mesh.mesh = landing_box
	landing_mesh.material_override = stone_material
	top_landing.add_child(landing_mesh)
	var landing_collision := CollisionShape3D.new()
	var landing_shape := BoxShape3D.new()
	landing_shape.size = landing_box.size
	landing_collision.shape = landing_shape
	top_landing.add_child(landing_collision)


func _create_interior_furniture(center: Vector3) -> void:
	var walnut := _mat(Color(0.25, 0.12, 0.065), 0.48)
	var cream := _mat(Color(0.83, 0.77, 0.66), 0.82)
	var fabric := _mat(Color(0.12, 0.28, 0.39), 0.78)
	var dark_fabric := _mat(Color(0.055, 0.095, 0.13), 0.86)
	var steel := _mat(Color(0.42, 0.48, 0.52), 0.28)
	var cabinet := _mat(Color(0.20, 0.25, 0.29), 0.52)
	var countertop := _mat(Color(0.64, 0.65, 0.62), 0.28)

	# Ground-floor living room.
	_add_room_box("LivingSofaBase", center + Vector3(-5.6, 0.62, 3.7), Vector3(4.4, 0.48, 1.25), fabric)
	_add_room_box("LivingSofaBack", center + Vector3(-5.6, 1.25, 4.18), Vector3(4.4, 0.88, 0.28), dark_fabric)
	_add_room_box("LivingSofaArmLeft", center + Vector3(-7.55, 1.0, 3.7), Vector3(0.35, 0.8, 1.3), fabric)
	_add_room_box("LivingSofaArmRight", center + Vector3(-3.65, 1.0, 3.7), Vector3(0.35, 0.8, 1.3), fabric)
	_add_room_box("CoffeeTableTop", center + Vector3(-1.7, 0.62, 3.2), Vector3(2.2, 0.16, 1.25), walnut)
	for leg_x in [-0.82, 0.82]:
		for leg_z in [-0.42, 0.42]:
			_add_room_box("CoffeeTableLeg", center + Vector3(-1.7 + leg_x, 0.32, 3.2 + leg_z), Vector3(0.12, 0.55, 0.12), walnut)
	_add_room_box("TVConsole", center + Vector3(-5.5, 0.48, -0.7), Vector3(4.3, 0.72, 0.55), walnut)
	_add_room_box("TelevisionScreen", center + Vector3(-5.5, 1.55, -0.85), Vector3(3.1, 1.65, 0.12), _mat(Color(0.018, 0.03, 0.045), 0.16))

	# L-shaped kitchen with cabinets, worktops, island, sink, stove and fridge.
	_add_room_box("KitchenLowerCabinetsBack", center + Vector3(-5.1, 0.48, -7.25), Vector3(8.4, 0.92, 1.0), cabinet)
	_add_room_box("KitchenCounterBack", center + Vector3(-5.1, 1.02, -7.25), Vector3(8.55, 0.16, 1.08), countertop)
	_add_room_box("KitchenLowerCabinetsSide", center + Vector3(-9.05, 0.48, -4.65), Vector3(1.0, 0.92, 4.2), cabinet)
	_add_room_box("KitchenCounterSide", center + Vector3(-9.05, 1.02, -4.65), Vector3(1.08, 0.16, 4.25), countertop)
	_add_room_box("KitchenUpperCabinets", center + Vector3(-5.1, 2.0, -8.0), Vector3(7.6, 1.55, 0.32), walnut)
	_add_room_box("KitchenIslandBase", center + Vector3(-1.2, 0.52, -5.3), Vector3(3.2, 1.0, 1.35), walnut)
	_add_room_box("KitchenIslandTop", center + Vector3(-1.2, 1.1, -5.3), Vector3(3.35, 0.16, 1.48), countertop)
	_add_room_box("KitchenSink", center + Vector3(-6.4, 1.13, -7.2), Vector3(1.2, 0.08, 0.65), steel)
	_add_room_box("KitchenStove", center + Vector3(-3.6, 1.13, -7.2), Vector3(1.2, 0.08, 0.72), steel)
	_add_room_box("KitchenFridge", center + Vector3(-8.65, 1.45, -2.0), Vector3(1.15, 2.9, 1.15), _mat(Color(0.66, 0.70, 0.72), 0.24))
	_add_room_box("FridgeHandle", center + Vector3(-8.02, 1.48, -2.0), Vector3(0.06, 0.68, 0.08), steel)

	# Dining table and chairs.
	_add_room_box("DiningTableTop", center + Vector3(1.1, 1.0, -1.5), Vector3(3.0, 0.18, 1.75), walnut)
	for leg_x in [-1.15, 1.15]:
		for leg_z in [-0.65, 0.65]:
			_add_room_box("DiningTableLeg", center + Vector3(1.1 + leg_x, 0.5, -1.5 + leg_z), Vector3(0.16, 0.95, 0.16), walnut)
	for chair_pos in [Vector3(-0.7, 0.55, -3.0), Vector3(2.9, 0.55, -3.0), Vector3(-0.7, 0.55, 0.0), Vector3(2.9, 0.55, 0.0)]:
		_add_room_box("DiningChairSeat", center + chair_pos, Vector3(0.75, 0.16, 0.72), fabric)
		_add_room_box("DiningChairBack", center + chair_pos + Vector3(0, 0.48, 0.28), Vector3(0.75, 0.82, 0.14), fabric)

	# Upstairs bedrooms, wardrobe and work/study corner.
	_add_room_box("MainBedBase", center + Vector3(-5.4, 4.35, -5.8), Vector3(3.1, 0.55, 3.8), walnut)
	_add_room_box("MainBedMattress", center + Vector3(-5.4, 4.72, -5.8), Vector3(3.0, 0.30, 3.7), cream)
	_add_room_box("MainBedPillows", center + Vector3(-5.4, 4.92, -7.15), Vector3(2.0, 0.18, 0.65), fabric)
	_add_room_box("BedroomWardrobe", center + Vector3(-8.3, 5.15, -3.5), Vector3(1.4, 2.65, 1.0), walnut)
	_add_room_box("SecondBedBase", center + Vector3(5.2, 4.35, -5.8), Vector3(2.8, 0.55, 3.5), walnut)
	_add_room_box("SecondBedMattress", center + Vector3(5.2, 4.72, -5.8), Vector3(2.7, 0.3, 3.4), cream)
	_add_room_box("StudyDesk", center + Vector3(1.7, 4.5, -3.65), Vector3(2.8, 0.16, 1.1), walnut)
	_add_room_box("StudyDeskLegLeft", center + Vector3(0.55, 4.05, -3.65), Vector3(0.12, 0.9, 0.12), walnut)
	_add_room_box("StudyDeskLegRight", center + Vector3(2.85, 4.05, -3.65), Vector3(0.12, 0.9, 0.12), walnut)
	_add_room_box("StudyMonitor", center + Vector3(1.7, 5.05, -4.0), Vector3(1.25, 0.85, 0.12), _mat(Color(0.025, 0.045, 0.065), 0.18))

func _add_room_box(label: String, pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var solid_labels := [
		"LivingSofaBase", "LivingSofaBack", "LivingSofaArmLeft", "LivingSofaArmRight",
		"CoffeeTableTop", "TVConsole", "TelevisionScreen",
		"KitchenLowerCabinetsBack", "KitchenLowerCabinetsSide", "KitchenIslandBase", "KitchenFridge",
		"DiningTableTop", "DiningChairSeat", "DiningChairBack",
		"MainBedBase", "SecondBedBase", "BedroomWardrobe", "StudyDesk"
	]
	var box := BoxMesh.new()
	box.size = dimensions
	if label in solid_labels:
		var furniture_body := StaticBody3D.new()
		furniture_body.name = label + "Collision"
		furniture_body.position = pos
		add_child(furniture_body)
		var furniture_mesh := MeshInstance3D.new()
		furniture_mesh.name = label
		furniture_mesh.mesh = box
		furniture_mesh.material_override = material
		furniture_body.add_child(furniture_mesh)
		var furniture_collision := CollisionShape3D.new()
		var furniture_shape := BoxShape3D.new()
		furniture_shape.size = dimensions
		furniture_collision.shape = furniture_shape
		furniture_body.add_child(furniture_collision)
	else:
		var furniture := MeshInstance3D.new()
		furniture.name = label
		furniture.mesh = box
		furniture.position = pos
		furniture.material_override = material
		add_child(furniture)


func _add_parent_box(parent: Node3D, label: String, local_position: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = label
	var box := BoxMesh.new()
	box.size = dimensions
	item.mesh = box
	item.position = local_position
	item.material_override = material
	parent.add_child(item)
	return item


func _add_building_details(building: Node3D, width: float, height: float, depth: float) -> void:
	var trim := _mat(Color(0.24, 0.27, 0.29), 0.42)
	trim.metallic = 0.38
	var accent := _mat(Color(0.51, 0.43, 0.32), 0.58)
	var dark_glass := _mat(Color(0.025, 0.075, 0.10), 0.16)
	dark_glass.metallic = 0.22
	_add_parent_box(building, "FacadeBaseCourse", Vector3(0, -height * 0.5 + 0.24, depth * 0.5 + 0.045), Vector3(width + 0.18, 0.34, 0.13), trim)
	_add_parent_box(building, "RoofCornice", Vector3(0, height * 0.5 - 0.04, depth * 0.5 + 0.06), Vector3(width + 0.4, 0.22, 0.18), accent)
	for side_x in [-1.0, 1.0]:
		for side_z in [-1.0, 1.0]:
			_add_parent_box(building, "FacadeCornerTrim", Vector3(side_x * (width * 0.5 - 0.11), 0, side_z * (depth * 0.5 + 0.055)), Vector3(0.16, height, 0.14), trim)
	var entrance_y := -height * 0.5 + 1.18
	_add_parent_box(building, "BuildingEntranceDoor", Vector3(0, entrance_y, depth * 0.5 + 0.085), Vector3(1.18, 2.28, 0.12), trim)
	_add_parent_box(building, "EntranceCanopy", Vector3(0, entrance_y + 1.45, depth * 0.5 + 0.48), Vector3(2.0, 0.13, 0.95), accent)
	_add_parent_box(building, "EntranceGlass", Vector3(0, entrance_y + 0.1, depth * 0.5 + 0.155), Vector3(0.72, 1.72, 0.045), dark_glass)
	var upper_floors := clampi(int(height / 3.0) - 1, 0, 3)
	for floor_index in range(upper_floors):
		var balcony_y := -height * 0.5 + 3.05 + float(floor_index) * 3.0
		var balcony_z := depth * 0.5 + 0.58
		_add_parent_box(building, "BalconySlab", Vector3(0, balcony_y - 0.55, balcony_z), Vector3(2.45, 0.13, 1.05), accent)
		_add_parent_box(building, "BalconyFrontRail", Vector3(0, balcony_y - 0.08, balcony_z + 0.48), Vector3(2.42, 0.12, 0.10), trim)
		for rail_x in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			_add_parent_box(building, "BalconyRailPost", Vector3(rail_x * 1.12, balcony_y - 0.31, balcony_z + 0.48), Vector3(0.065, 0.52, 0.075), trim)
		var sign := MeshInstance3D.new()
		var sign_mesh := BoxMesh.new()
		sign_mesh.size = Vector3(1.45, 0.24, 0.07)
		sign.mesh = sign_mesh
		sign.position = Vector3(0, height * 0.5 - 0.62, depth * 0.5 + 0.08)
		sign.material_override = accent
		building.add_child(sign)


func _add_home_wall(center: Vector3, local_position: Vector3, dimensions: Vector3, material: Material, label: String) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = center + local_position
	add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)


func _add_home_platform(center: Vector3, local_position: Vector3, dimensions: Vector3, material: Material, label: String) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = center + local_position
	add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)


func _create_home_exterior_details(center: Vector3) -> void:
	# A polished modern-villa facade around the existing two-storey collision shell.
	var ivory := _mat(Color(0.83, 0.78, 0.67), 0.76)
	var dark_stone := _mat(Color(0.105, 0.145, 0.17), 0.48)
	var bronze := _mat(Color(0.48, 0.31, 0.16), 0.28)
	var glass := _mat(Color(0.035, 0.13, 0.19), 0.12)
	glass.metallic = 0.42
	var warm_light := _glow_material(Color(1.0, 0.67, 0.32))
	var green := _mat(Color(0.10, 0.29, 0.15), 0.96)
	var paving := _noise_material(Color(0.52, 0.50, 0.45), 0.9, 0.12, 3, 256)

	# Layered parapet and facade bands make the flat roofline read as a finished home.
	_add_room_box("VillaRoofParapetFront", center + Vector3(0, 7.48, 8.98), Vector3(20.35, 0.34, 0.42), dark_stone)
	_add_room_box("VillaRoofParapetRear", center + Vector3(0, 7.48, -8.98), Vector3(20.35, 0.34, 0.42), dark_stone)
	for side in [-1.0, 1.0]:
		_add_room_box("VillaRoofParapetSide", center + Vector3(side * 9.98, 7.48, 0), Vector3(0.42, 0.34, 18.0), dark_stone)
		_add_room_box("VillaCornerCladding", center + Vector3(side * 9.63, 3.65, 8.60), Vector3(0.34, 7.0, 0.20), ivory)
		_add_room_box("VillaFrontFacadeBand", center + Vector3(side * 5.7, 3.78, 9.03), Vector3(8.45, 0.22, 0.20), bronze)
	_add_room_box("VillaUpperFacadeBand", center + Vector3(0, 4.05, 9.04), Vector3(19.2, 0.20, 0.20), ivory)
	_add_room_box("VillaEntranceCanopy", center + Vector3(0, 3.35, 9.72), Vector3(5.4, 0.22, 2.15), dark_stone)
	_add_room_box("VillaCanopyUnderside", center + Vector3(0, 3.22, 9.72), Vector3(5.0, 0.08, 1.92), ivory)
	for x_pos in [-2.35, 2.35]:
		_add_room_box("VillaEntryColumn", center + Vector3(x_pos, 1.72, 9.36), Vector3(0.28, 3.25, 0.32), ivory)
		_add_room_box("VillaColumnCap", center + Vector3(x_pos, 3.38, 9.36), Vector3(0.52, 0.18, 0.52), bronze)
		_add_room_box("VillaEntrySconce", center + Vector3(x_pos * 0.72, 2.72, 9.18), Vector3(0.20, 0.42, 0.14), warm_light)

	# Dark-framed panoramic windows and lower window sills.
	for x_pos in [-6.2, 6.2]:
		for y_pos in [2.45, 5.35]:
			_add_room_box("VillaWindowOuterFrame", center + Vector3(x_pos, y_pos, 8.49), Vector3(2.42, 1.94, 0.16), dark_stone)
			_add_room_box("VillaWindowReflectiveGlass", center + Vector3(x_pos, y_pos, 8.39), Vector3(2.08, 1.60, 0.045), glass)
			_add_room_box("VillaWindowMullion", center + Vector3(x_pos, y_pos, 8.34), Vector3(0.055, 1.60, 0.035), bronze)
			_add_room_box("VillaWindowSill", center + Vector3(x_pos, y_pos - 1.02, 8.47), Vector3(2.62, 0.14, 0.38), ivory)

	# A broad entrance terrace, three shallow steps and a clean stone path.
	_add_room_box("VillaFrontTerrace", center + Vector3(0, 0.10, 10.25), Vector3(12.0, 0.20, 3.0), paving)
	for step in range(3):
		_add_room_box("VillaEntranceStep", center + Vector3(0, 0.08 + float(step) * 0.08, 11.65 + float(step) * 0.56), Vector3(6.4, 0.16, 0.72), ivory)
	_add_room_box("VillaGardenPath", center + Vector3(0, 0.045, 15.2), Vector3(4.2, 0.09, 5.2), paving)
	for side in [-1.0, 1.0]:
		_add_room_box("VillaGardenBorder", center + Vector3(side * 4.9, 0.10, 13.2), Vector3(3.1, 0.20, 4.2), dark_stone)
		for shrub_index in range(4):
			var shrub := MeshInstance3D.new()
			var shrub_mesh := SphereMesh.new()
			shrub_mesh.radius = 0.58
			shrub_mesh.height = 0.92
			shrub.mesh = shrub_mesh
			shrub.position = center + Vector3(side * 4.9, 0.55, 11.9 + float(shrub_index) * 0.88)
			shrub.material_override = green
			add_child(shrub)
		var planter := MeshInstance3D.new()
		var planter_mesh := BoxMesh.new()
		planter_mesh.size = Vector3(1.0, 0.55, 1.0)
		planter.mesh = planter_mesh
		planter.position = center + Vector3(side * 7.8, 0.28, 9.5)
		planter.material_override = dark_stone
		add_child(planter)
		var small_tree_trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.12
		trunk_mesh.bottom_radius = 0.17
		trunk_mesh.height = 1.8
		small_tree_trunk.mesh = trunk_mesh
		small_tree_trunk.position = center + Vector3(side * 7.8, 1.35, 9.5)
		small_tree_trunk.material_override = bark_material
		add_child(small_tree_trunk)
		var small_tree_crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 0.92
		crown_mesh.height = 1.8
		small_tree_crown.mesh = crown_mesh
		small_tree_crown.position = center + Vector3(side * 7.8, 2.45, 9.5)
		small_tree_crown.material_override = _leaf_material(Color(0.12, 0.34, 0.18), side * 2.0, 0.055)
		add_child(small_tree_crown)

	# Exterior path lights and low garden bollards.
	for x_pos in [-5.6, 5.6]:
		var bollard := MeshInstance3D.new()
		var bollard_mesh := CylinderMesh.new()
		bollard_mesh.top_radius = 0.10
		bollard_mesh.bottom_radius = 0.14
		bollard_mesh.height = 1.05
		bollard.mesh = bollard_mesh
		bollard.position = center + Vector3(x_pos, 0.55, 11.0)
		bollard.material_override = dark_stone
		add_child(bollard)
		var bollard_cap := MeshInstance3D.new()
		var cap_mesh := SphereMesh.new()
		cap_mesh.radius = 0.18
		cap_mesh.height = 0.24
		bollard_cap.mesh = cap_mesh
		bollard_cap.position = center + Vector3(x_pos, 1.12, 11.0)
		bollard_cap.material_override = warm_light
		add_child(bollard_cap)


func _create_home_interior_finish(center: Vector3) -> void:
	var rug_red := _mat(Color(0.42, 0.12, 0.10), 0.96)
	var rug_blue := _mat(Color(0.08, 0.19, 0.29), 0.94)
	var brass := _mat(Color(0.70, 0.49, 0.22), 0.25)
	var warm := _glow_material(Color(1.0, 0.72, 0.40))
	var wall_art := _mat(Color(0.62, 0.43, 0.26), 0.78)

	# Rugs and skirting make the large rooms feel furnished rather than like a greybox.
	_add_room_box("LivingRoomFeatureRug", center + Vector3(-3.3, 0.085, 3.0), Vector3(6.2, 0.045, 4.8), rug_blue)
	_add_room_box("DiningAreaRug", center + Vector3(1.1, 0.09, -1.5), Vector3(4.8, 0.05, 3.2), rug_red)
	_add_room_box("MainBedroomRug", center + Vector3(-5.3, 3.98, -5.8), Vector3(4.8, 0.045, 5.2), rug_red)
	_add_room_box("SecondBedroomRug", center + Vector3(5.1, 3.98, -5.7), Vector3(4.2, 0.045, 4.8), rug_blue)
	# Wall art and decorative wall panels.
	for x_pos in [-7.8, -3.0, 3.2, 7.6]:
		_add_room_box("InteriorWallArtFrame", center + Vector3(x_pos, 2.35, -8.50), Vector3(1.45, 1.10, 0.12), brass)
		_add_room_box("InteriorWallArtCanvas", center + Vector3(x_pos, 2.35, -8.42), Vector3(1.22, 0.88, 0.04), wall_art)
	# Pendant chandelier over dining table.
	var chandelier := MeshInstance3D.new()
	var chandelier_mesh := SphereMesh.new()
	chandelier_mesh.radius = 0.30
	chandelier_mesh.height = 0.58
	chandelier.mesh = chandelier_mesh
	chandelier.position = center + Vector3(1.1, 2.9, -1.5)
	chandelier.material_override = warm
	add_child(chandelier)
	for x_offset in [-0.72, 0.72]:
		var pendant := MeshInstance3D.new()
		var pendant_mesh := CylinderMesh.new()
		pendant_mesh.top_radius = 0.035
		pendant_mesh.bottom_radius = 0.035
		pendant_mesh.height = 1.05
		pendant.mesh = pendant_mesh
		pendant.position = center + Vector3(1.1 + x_offset, 3.28, -1.5)
		pendant.material_override = brass
		add_child(pendant)
	# Kitchen details: cabinet fronts, handles and warm under-cabinet lighting.
	for cabinet_x in [-8.0, -6.2, -4.4, -2.6]:
		_add_room_box("KitchenUpperCabinetDoor", center + Vector3(cabinet_x, 2.0, -7.79), Vector3(1.55, 1.35, 0.045), _mat(Color(0.30, 0.35, 0.38), 0.52))
		_add_room_box("KitchenCabinetHandle", center + Vector3(cabinet_x + 0.58, 2.0, -7.73), Vector3(0.055, 0.48, 0.055), brass)
	_add_room_box("KitchenUnderCabinetGlow", center + Vector3(-5.1, 1.20, -7.70), Vector3(7.6, 0.045, 0.08), warm)
	# Soft accent strips on the upper stair landing and bedroom wall.
	_add_room_box("StairLandingAccent", center + Vector3(6.55, 4.0, -1.9), Vector3(5.2, 0.055, 0.16), brass)
	_add_room_box("BedroomHeadboardTrim", center + Vector3(-5.4, 5.25, -7.65), Vector3(3.35, 0.10, 0.16), brass)
	_add_room_box("SecondBedroomHeadboardTrim", center + Vector3(5.2, 5.25, -7.55), Vector3(3.0, 0.10, 0.16), brass)

func _create_home_door(center: Vector3) -> void:
	var pivot := StaticBody3D.new()
	pivot.name = "InteractivePlayerHomeDoor"
	pivot.set_script(load("res://scripts/hinged_door.gd"))
	pivot.set("display_name", "Player Home Front Door")
	pivot.position = center + Vector3(-1.02, 0.0, 8.63)
	add_child(pivot)
	var door_material := _mat(Color(0.16, 0.24, 0.28), 0.3)
	door_material.metallic = 0.28
	var panel := MeshInstance3D.new()
	panel.name = "FrontDoorPanel"
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(2.0, 2.85, 0.16)
	panel.mesh = panel_mesh
	panel.position = Vector3(1.0, 1.43, 0)
	panel.material_override = door_material
	pivot.add_child(panel)
	var inset := MeshInstance3D.new()
	var inset_mesh := BoxMesh.new()
	inset_mesh.size = Vector3(1.48, 2.28, 0.035)
	inset.mesh = inset_mesh
	inset.position = Vector3(1.0, 1.43, -0.10)
	inset.material_override = _mat(Color(0.075, 0.13, 0.17), 0.42)
	pivot.add_child(inset)
	var handle := MeshInstance3D.new()
	var handle_mesh := SphereMesh.new()
	handle_mesh.radius = 0.075
	handle_mesh.height = 0.15
	handle.mesh = handle_mesh
	handle.position = Vector3(1.73, 1.35, -0.13)
	handle.material_override = _mat(Color(0.86, 0.69, 0.33), 0.18)
	pivot.add_child(handle)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 2.85, 0.18)
	collision.shape = shape
	collision.position = Vector3(1.0, 1.43, 0)
	pivot.add_child(collision)


func _create_home_marker(center: Vector3) -> void:
	var marker := Node3D.new()
	marker.name = "GreenPlayerHomeMarker"
	marker.position = center + Vector3(2.6, 0.0, 9.55)
	add_child(marker)
	var green := _glow_material(Color(0.08, 1.0, 0.32))
	var post := MeshInstance3D.new()
	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.045
	post_mesh.bottom_radius = 0.065
	post_mesh.height = 2.0
	post.mesh = post_mesh
	post.position.y = 1.0
	post.material_override = _mat(Color(0.10, 0.15, 0.13), 0.42)
	marker.add_child(post)
	var sign_board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(1.25, 0.76, 0.12)
	sign_board.mesh = board_mesh
	sign_board.position = Vector3(0, 1.85, 0)
	sign_board.material_override = green
	marker.add_child(sign_board)
	var home_label := Label3D.new()
	home_label.text = "YOUR HOME"
	home_label.font_size = 40
	home_label.pixel_size = 0.012
	home_label.position = Vector3(0, 1.86, -0.075)
	home_label.modulate = Color(0.035, 0.10, 0.045)
	marker.add_child(home_label)


func _create_park() -> void:
	var park := Node3D.new()
	park.name = "NorthWestCityPark"
	park.position = Vector3(-40.0, 0.0, -40.0)
	add_child(park)
	var grass_material := _noise_material(Color(0.16, 0.34, 0.18), 0.98, 0.20, 4, 512)
	var path_material := _noise_material(Color(0.53, 0.50, 0.44), 0.90, 0.13, 4, 512)
	var curb_material := _mat(Color(0.40, 0.42, 0.40), 0.86)
	var trim_material := _mat(Color(0.12, 0.15, 0.16), 0.48)
	var walnut := _mat(Color(0.28, 0.15, 0.085), 0.68)
	_add_parent_box(park, "ParkLawn", Vector3(0, 0.035, 0), Vector3(29.6, 0.08, 29.6), grass_material)
	_add_parent_box(park, "ParkMainWalk", Vector3(0, 0.095, 0), Vector3(2.2, 0.07, 27.4), path_material)
	_add_parent_box(park, "ParkCrossWalk", Vector3(0, 0.10, -0.2), Vector3(27.4, 0.07, 2.0), path_material)
	_add_parent_box(park, "ParkNorthWalk", Vector3(0, 0.105, -10.0), Vector3(23.0, 0.07, 1.2), path_material)
	_add_parent_box(park, "ParkSouthWalk", Vector3(0, 0.105, 10.0), Vector3(23.0, 0.07, 1.2), path_material)
	_add_parent_box(park, "ParkEastWalk", Vector3(10.0, 0.105, 0), Vector3(1.2, 0.07, 23.0), path_material)
	_add_parent_box(park, "ParkWestWalk", Vector3(-10.0, 0.105, 0), Vector3(1.2, 0.07, 23.0), path_material)
	for side in [-1.0, 1.0]:
		_add_parent_box(park, "ParkSideCurb", Vector3(side * 14.78, 0.13, 0), Vector3(0.18, 0.24, 29.6), curb_material)
		_add_parent_box(park, "ParkEndCurb", Vector3(0, 0.13, side * 14.78), Vector3(29.6, 0.24, 0.18), curb_material)

	# Central water feature and a paved gathering circle.
	var fountain_base := MeshInstance3D.new()
	var fountain_mesh := CylinderMesh.new()
	fountain_mesh.top_radius = 1.35
	fountain_mesh.bottom_radius = 1.55
	fountain_mesh.height = 0.36
	fountain_mesh.radial_segments = 56
	fountain_base.mesh = fountain_mesh
	fountain_base.position = Vector3(0, 0.24, -4.1)
	fountain_base.material_override = _mat(Color(0.50, 0.55, 0.56), 0.34)
	park.add_child(fountain_base)
	var water := MeshInstance3D.new()
	var water_mesh := CylinderMesh.new()
	water_mesh.top_radius = 1.08
	water_mesh.bottom_radius = 1.08
	water_mesh.height = 0.06
	water_mesh.radial_segments = 56
	water.mesh = water_mesh
	water.position = Vector3(0, 0.46, -4.1)
	water.material_override = _glow_material(Color(0.035, 0.40, 0.58))
	park.add_child(water)
	var spire := MeshInstance3D.new()
	var spire_mesh := CylinderMesh.new()
	spire_mesh.top_radius = 0.10
	spire_mesh.bottom_radius = 0.22
	spire_mesh.height = 0.88
	spire.mesh = spire_mesh
	spire.position = Vector3(0, 1.0, -4.1)
	spire.material_override = curb_material
	park.add_child(spire)

	# Varied trees are placed around the edges and between paths to keep walkways open.
	var tree_positions := [
		Vector3(-12.2, 0, -12.0), Vector3(-6.0, 0, -12.3), Vector3(6.1, 0, -12.0), Vector3(12.2, 0, -12.0),
		Vector3(-12.3, 0, -6.0), Vector3(12.3, 0, -6.0),
		Vector3(-12.3, 0, 5.8), Vector3(12.3, 0, 5.8),
		Vector3(-12.0, 0, 12.1), Vector3(-6.0, 0, 12.2), Vector3(6.0, 0, 12.2), Vector3(12.0, 0, 12.0),
		Vector3(-7.2, 0, -2.8), Vector3(7.2, 0, -2.8), Vector3(-7.2, 0, 7.0), Vector3(7.2, 0, 7.0),
		Vector3(-3.8, 0, -7.2), Vector3(3.8, 0, -7.2), Vector3(-3.8, 0, 7.2), Vector3(3.8, 0, 7.2)
	]
	for tree_index in range(tree_positions.size()):
		_create_park_tree(park, tree_positions[tree_index], 0.88 + float(tree_index % 5) * 0.075, tree_index)

	# Timber benches and planted beds at quieter corners.
	for bench_pos in [Vector3(-5.8, 0, 3.4), Vector3(5.8, 0, 3.4), Vector3(-5.8, 0, -8.2), Vector3(5.8, 0, -8.2)]:
		_add_parent_box(park, "ParkBenchSeat", bench_pos + Vector3(0, 0.48, 0), Vector3(2.0, 0.16, 0.62), walnut)
		_add_parent_box(park, "ParkBenchBack", bench_pos + Vector3(0, 0.92, 0.26), Vector3(2.0, 0.72, 0.14), walnut)
		for leg_x in [-0.72, 0.72]:
			_add_parent_box(park, "ParkBenchLeg", bench_pos + Vector3(leg_x, 0.24, 0), Vector3(0.11, 0.48, 0.14), trim_material)
	for planter_pos in [Vector3(-13.0, 0, 0), Vector3(13.0, 0, 0), Vector3(0, 0, 13.0), Vector3(0, 0, -13.0)]:
		_add_parent_box(park, "LowPlanter", planter_pos + Vector3(0, 0.22, 0), Vector3(2.2, 0.42, 1.0), curb_material)
	for lamp_pos in [Vector3(-12.5, 0, -3.5), Vector3(12.5, 0, -3.5), Vector3(-12.5, 0, 9.0), Vector3(12.5, 0, 9.0), Vector3(-3.5, 0, 12.5), Vector3(3.5, 0, -12.5)]:
		var park_lamp := MeshInstance3D.new()
		var lamp_mesh := CylinderMesh.new()
		lamp_mesh.top_radius = 0.045
		lamp_mesh.bottom_radius = 0.075
		lamp_mesh.height = 3.0
		park_lamp.mesh = lamp_mesh
		park_lamp.position = lamp_pos + Vector3(0, 1.5, 0)
		park_lamp.material_override = trim_material
		park.add_child(park_lamp)
		var lamp_globe := MeshInstance3D.new()
		var globe_mesh := SphereMesh.new()
		globe_mesh.radius = 0.18
		globe_mesh.height = 0.36
		lamp_globe.mesh = globe_mesh
		lamp_globe.position = lamp_pos + Vector3(0, 3.0, 0)
		lamp_globe.material_override = _glow_material(Color(1.0, 0.78, 0.44))
		park.add_child(lamp_globe)

	# Small play structure with a slide beside the eastern walking loop.
	_add_parent_box(park, "PlaygroundPlatform", Vector3(10.8, 0.82, -8.2), Vector3(2.6, 0.22, 2.6), walnut)
	_add_parent_box(park, "PlaygroundPostA", Vector3(9.7, 0.39, -9.2), Vector3(0.16, 0.78, 0.16), trim_material)
	_add_parent_box(park, "PlaygroundPostB", Vector3(11.9, 0.39, -9.2), Vector3(0.16, 0.78, 0.16), trim_material)
	_add_parent_box(park, "PlaygroundPostC", Vector3(9.7, 0.39, -7.2), Vector3(0.16, 0.78, 0.16), trim_material)
	_add_parent_box(park, "PlaygroundPostD", Vector3(11.9, 0.39, -7.2), Vector3(0.16, 0.78, 0.16), trim_material)
	var slide := MeshInstance3D.new()
	var slide_mesh := BoxMesh.new()
	slide_mesh.size = Vector3(1.2, 0.10, 3.2)
	slide.mesh = slide_mesh
	slide.position = Vector3(10.8, 0.46, -5.8)
	slide.rotation.x = -0.28
	slide.material_override = _mat(Color(0.15, 0.52, 0.82), 0.36)
	park.add_child(slide)

	var park_sign := Label3D.new()
	park_sign.text = "CITY PARK"
	park_sign.font_size = 66
	park_sign.pixel_size = 0.012
	park_sign.position = Vector3(0, 2.0, 14.1)
	park_sign.modulate = Color(0.88, 0.96, 0.88)
	park.add_child(park_sign)

func trim_material_for_park() -> StandardMaterial3D:
	return _mat(Color(0.12, 0.15, 0.16), 0.48)


func _create_giant_forest() -> void:
	var forest := Node3D.new()
	forest.name = "GreatNorthEastForest"
	forest.position = Vector3(76.0, 0.0, -76.0)
	add_child(forest)

	var ground_mat := _noise_material(Color(0.105, 0.235, 0.105), 0.99, 0.24, 5, 512)
	var trail_mat := _noise_material(Color(0.39, 0.32, 0.22), 0.98, 0.18, 4, 256)
	var dark_trail := _mat(Color(0.23, 0.25, 0.19), 0.96)
	var bark := _mat(Color(0.19, 0.105, 0.055), 0.96)
	var leaf_a := _mat(Color(0.055, 0.22, 0.095), 0.98)
	var leaf_b := _mat(Color(0.09, 0.30, 0.12), 0.98)
	var leaf_c := _mat(Color(0.16, 0.36, 0.14), 0.98)
	var stone := _mat(Color(0.31, 0.34, 0.31), 0.94)
	var water_mat := _mat(Color(0.025, 0.24, 0.32), 0.18)
	water_mat.metallic = 0.28

	# A 58 x 58 metre forest reserve, placed outside the dense city blocks.
	_add_parent_box(forest, "ForestFloor", Vector3(0, 0.025, 0), Vector3(58, 0.08, 58), ground_mat)
	for side in [-1.0, 1.0]:
		_add_parent_box(forest, "ForestBoundaryTrail", Vector3(side * 28.5, 0.09, 0), Vector3(1.15, 0.07, 57), trail_mat)
		_add_parent_box(forest, "ForestBoundaryTrail", Vector3(0, 0.09, side * 28.5), Vector3(57, 0.07, 1.15), trail_mat)

	# Winding main paths, a loop trail and a broad entrance from the west.
	_add_parent_box(forest, "ForestEntranceTrail", Vector3(-31.0, 0.105, 0), Vector3(8.0, 0.08, 4.8), trail_mat)
	_add_parent_box(forest, "ForestMainTrailNorth", Vector3(-12.0, 0.105, -12.0), Vector3(31.0, 0.08, 2.5), trail_mat)
	_add_parent_box(forest, "ForestMainTrailSouth", Vector3(10.0, 0.105, 12.0), Vector3(34.0, 0.08, 2.5), trail_mat)
	_add_parent_box(forest, "ForestCrossTrail", Vector3(0, 0.11, 0), Vector3(2.4, 0.08, 42.0), trail_mat)
	_add_parent_box(forest, "ForestMeadowTrail", Vector3(15.0, 0.11, -5.0), Vector3(19.0, 0.08, 2.0), dark_trail)

	# A shallow woodland pond with a stone edge and a tiny timber footbridge.
	var pond := MeshInstance3D.new()
	var pond_mesh := CylinderMesh.new()
	pond_mesh.top_radius = 5.4
	pond_mesh.bottom_radius = 5.4
	pond_mesh.height = 0.12
	pond_mesh.radial_segments = 64
	pond.mesh = pond_mesh
	pond.position = Vector3(15.0, 0.12, -15.0)
	pond.material_override = water_mat
	forest.add_child(pond)
	var pond_rim := MeshInstance3D.new()
	var rim_mesh := TorusMesh.new()
	rim_mesh.inner_radius = 5.25
	rim_mesh.outer_radius = 5.65
	rim_mesh.rings = 12
	rim_mesh.ring_segments = 64
	pond_rim.mesh = rim_mesh
	pond_rim.position = Vector3(15.0, 0.20, -15.0)
	pond_rim.material_override = stone
	forest.add_child(pond_rim)
	for plank in range(7):
		_add_parent_box(forest, "PondFootbridgePlank", Vector3(15.0, 0.34, -8.5 + float(plank) * 0.48), Vector3(2.3, 0.12, 0.40), bark)
	for rail_x in [-1.0, 1.0]:
		_add_parent_box(forest, "PondBridgeRail", Vector3(15.0 + rail_x * 1.05, 0.72, -7.0), Vector3(0.12, 0.75, 3.4), bark)

	# Central clearing for resting and gathering.
	var clearing := MeshInstance3D.new()
	var clearing_mesh := CylinderMesh.new()
	clearing_mesh.top_radius = 7.2
	clearing_mesh.bottom_radius = 7.2
	clearing_mesh.height = 0.10
	clearing_mesh.radial_segments = 64
	clearing.mesh = clearing_mesh
	clearing.position = Vector3(-10.0, 0.12, 11.0)
	clearing.material_override = _noise_material(Color(0.25, 0.32, 0.17), 0.99, 0.14, 3, 128)
	forest.add_child(clearing)
	for bench_x in [-4.0, 4.0]:
		_add_parent_box(forest, "ForestBenchSeat", Vector3(-10.0 + bench_x, 0.62, 11.0), Vector3(2.1, 0.16, 0.62), bark)
		_add_parent_box(forest, "ForestBenchBack", Vector3(-10.0 + bench_x, 1.02, 11.28), Vector3(2.1, 0.72, 0.14), bark)

	# Dense but bounded tree population: shared meshes keep the mobile scene lighter.
	var rng := RandomNumberGenerator.new()
	rng.seed = 726041
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.25
	trunk_mesh.height = 4.6
	trunk_mesh.radial_segments = 7
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.55
	crown_mesh.height = 3.8
	crown_mesh.radial_segments = 8
	crown_mesh.rings = 5
	var trunk_batch := MultiMesh.new()
	trunk_batch.transform_format = MultiMesh.TRANSFORM_3D
	trunk_batch.mesh = trunk_mesh
	var crown_batches: Array[MultiMesh] = []
	for i in range(3):
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = crown_mesh
		crown_batches.append(batch)
	var tree_transforms: Array[Transform3D] = []
	var crown_transforms: Array = [[], [], []]
	for i in range(190):
		var px := rng.randf_range(-26.0, 26.0)
		var pz := rng.randf_range(-26.0, 26.0)
		# Keep the entrance, trails, pond and central clearing navigable.
		var on_path: bool = absf(px) < 1.9 or (absf(pz + 12.0) < 1.9 and px < 5.0) or (absf(pz - 12.0) < 1.9 and px > -5.0) or (absf(px + 12.0) < 1.8 and absf(pz + 12.0) < 17.0) or (absf(px - 10.0) < 1.7 and absf(pz - 12.0) < 18.0)
		var near_pond := Vector2(px - 15.0, pz + 15.0).length() < 7.5
		var in_clearing := Vector2(px + 10.0, pz - 11.0).length() < 8.2
		if on_path or near_pond or in_clearing:
			continue
		var scale := rng.randf_range(0.78, 1.42)
		var tree_pos := Vector3(px, 2.3 * scale, pz)
		var tree_basis := Basis().scaled(Vector3(scale, scale, scale))
		tree_transforms.append(Transform3D(tree_basis, tree_pos))
		var crown_count := 2 if i % 3 == 0 else 1
		for crown_i in range(crown_count):
			var offset := Vector3(rng.randf_range(-0.55, 0.55), rng.randf_range(3.1, 4.0), rng.randf_range(-0.55, 0.55)) * scale
			var crown_basis := Basis().scaled(Vector3(scale * rng.randf_range(0.8, 1.15), scale * rng.randf_range(0.85, 1.25), scale * rng.randf_range(0.8, 1.15)))
			crown_transforms[i % 3].append(Transform3D(crown_basis, Vector3(px, 0, pz) + offset))
	trunk_batch.instance_count = tree_transforms.size()
	for i in range(tree_transforms.size()):
		trunk_batch.set_instance_transform(i, tree_transforms[i])
	var trunks := MultiMeshInstance3D.new()
	trunks.name = "ForestTreeTrunks"
	trunks.multimesh = trunk_batch
	trunks.material_override = bark
	forest.add_child(trunks)
	for batch_index in range(3):
		var batch := crown_batches[batch_index]
		batch.instance_count = crown_transforms[batch_index].size()
		for j in range(crown_transforms[batch_index].size()):
			batch.set_instance_transform(j, crown_transforms[batch_index][j])
		var crowns := MultiMeshInstance3D.new()
		crowns.name = "ForestCanopyBatch_%d" % batch_index
		crowns.multimesh = batch
		crowns.material_override = [leaf_a, leaf_b, leaf_c][batch_index]
		forest.add_child(crowns)

	# Understory shrubs and scattered boulders add depth along the trail edges.
	for i in range(48):
		var shrub := MeshInstance3D.new()
		var shrub_mesh := SphereMesh.new()
		var shrub_scale := rng.randf_range(0.35, 0.72)
		shrub_mesh.radius = shrub_scale
		shrub_mesh.height = shrub_scale * 1.2
		shrub.mesh = shrub_mesh
		shrub.position = Vector3(rng.randf_range(-26.0, 26.0), shrub_scale * 0.55, rng.randf_range(-26.0, 26.0))
		shrub.material_override = leaf_b if i % 2 == 0 else leaf_c
		forest.add_child(shrub)
	for i in range(24):
		var rock := MeshInstance3D.new()
		var rock_mesh := SphereMesh.new()
		var rock_scale := rng.randf_range(0.35, 1.0)
		rock_mesh.radius = rock_scale
		rock_mesh.height = rock_scale * 0.7
		rock.mesh = rock_mesh
		rock.position = Vector3(rng.randf_range(-26.0, 26.0), rock_scale * 0.35, rng.randf_range(-26.0, 26.0))
		rock.material_override = stone
		forest.add_child(rock)

	# Forest entrance gate, sign and warm lanterns.
	for gate_x in [-2.6, 2.6]:
		_add_parent_box(forest, "ForestGatePost", Vector3(-28.0, 1.7, gate_x), Vector3(0.38, 3.4, 0.38), bark)
		_add_parent_box(forest, "ForestGateStoneBase", Vector3(-28.0, 0.28, gate_x), Vector3(0.85, 0.56, 0.85), stone)
	_add_parent_box(forest, "ForestGateHeader", Vector3(-28.0, 3.35, 0), Vector3(0.48, 0.42, 5.8), bark)
	var sign := Label3D.new()
	sign.text = "GREAT FOREST"
	sign.font_size = 76
	sign.pixel_size = 0.012
	sign.position = Vector3(-27.45, 2.25, 0)
	sign.rotation.y = PI / 2.0
	sign.modulate = Color(0.88, 0.96, 0.82)
	forest.add_child(sign)
	for lamp_z in [-4.2, 4.2]:
		var lamp := MeshInstance3D.new()
		var lamp_mesh := CylinderMesh.new()
		lamp_mesh.top_radius = 0.06
		lamp_mesh.bottom_radius = 0.10
		lamp_mesh.height = 4.2
		lamp.mesh = lamp_mesh
		lamp.position = Vector3(-25.0, 2.1, lamp_z)
		lamp.material_override = bark
		forest.add_child(lamp)
		var globe := MeshInstance3D.new()
		var globe_mesh := SphereMesh.new()
		globe_mesh.radius = 0.24
		globe_mesh.height = 0.48
		globe.mesh = globe_mesh
		globe.position = Vector3(-25.0, 4.2, lamp_z)
		globe.material_override = _glow_material(Color(0.95, 0.75, 0.40))
		forest.add_child(globe)

func _create_park_tree(parent: Node3D, local_position: Vector3, size_scale: float, tree_index: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8831 + tree_index * 37
	var tree := Node3D.new()
	tree.name = "ParkTree_%02d" % tree_index
	tree.position = local_position
	tree.set_meta("wind_phase", rng.randf_range(0.0, TAU))
	tree.set_meta("wind_strength", rng.randf_range(0.75, 1.25))
	tree.add_to_group("wind_trees")
	parent.add_child(tree)
	wind_trees.append(tree)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.15 * size_scale
	trunk_mesh.bottom_radius = 0.24 * size_scale
	trunk_mesh.height = 2.8 * size_scale
	trunk_mesh.radial_segments = 12
	trunk.mesh = trunk_mesh
	trunk.position.y = 1.4 * size_scale
	trunk.material_override = bark_material
	tree.add_child(trunk)
	for branch_side in [-1.0, 1.0]:
		var branch := MeshInstance3D.new()
		var branch_mesh := CylinderMesh.new()
		branch_mesh.top_radius = 0.045 * size_scale
		branch_mesh.bottom_radius = 0.10 * size_scale
		branch_mesh.height = 1.15 * size_scale
		branch.mesh = branch_mesh
		branch.position = Vector3(branch_side * 0.36 * size_scale, 2.0 * size_scale, 0)
		branch.rotation.z = -branch_side * 0.72
		branch.material_override = bark_material
		tree.add_child(branch)
	var leaf_tints := [Color(0.13, 0.34, 0.17), Color(0.17, 0.40, 0.21), Color(0.20, 0.39, 0.18), Color(0.12, 0.29, 0.16)]
	for cluster_index in range(5):
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = rng.randf_range(0.72, 1.0) * size_scale
		crown_mesh.height = rng.randf_range(1.35, 1.75) * size_scale
		crown_mesh.radial_segments = 14
		crown_mesh.rings = 9
		crown.mesh = crown_mesh
		crown.position = Vector3(rng.randf_range(-0.65, 0.65) * size_scale, rng.randf_range(2.75, 3.75) * size_scale, rng.randf_range(-0.6, 0.6) * size_scale)
		crown.material_override = _leaf_material(leaf_tints[rng.randi_range(0, leaf_tints.size() - 1)], rng.randf_range(0.0, TAU), rng.randf_range(0.05, 0.10))
		tree.add_child(crown)


func _create_parking_lot() -> void:
	var parking := Node3D.new()
	parking.name = "SouthEastCarPark"
	parking.position = Vector3(40.0, 0.0, 40.0)
	add_child(parking)
	var asphalt := _noise_material(Color(0.105, 0.12, 0.135), 0.94, 0.10, 3, 512)
	var markings := _mat(Color(0.94, 0.91, 0.77), 0.68)
	var curb := _mat(Color(0.48, 0.49, 0.47), 0.86)
	var metal := _mat(Color(0.12, 0.15, 0.17), 0.42)
	_add_parent_box(parking, "ParkingAsphalt", Vector3(0, 0.04, 0), Vector3(29.6, 0.08, 29.6), asphalt)
	for side in [-1.0, 1.0]:
		_add_parent_box(parking, "ParkingSideCurb", Vector3(side * 14.78, 0.13, 0), Vector3(0.20, 0.24, 29.5), curb)
		_add_parent_box(parking, "ParkingEndCurb", Vector3(0, 0.13, side * 14.78), Vector3(29.5, 0.24, 0.20), curb)
	# Two clear rows of bays with a wide two-way driving aisle between them.
	for row_sign in [-1.0, 1.0]:
		for divider_x in [-12.5, -7.5, -2.5, 2.5, 7.5, 12.5]:
			_add_parent_box(parking, "ParkingBayDivider", Vector3(divider_x, 0.10, row_sign * 8.35), Vector3(0.075, 0.025, 8.45), markings)
		_add_parent_box(parking, "ParkingBayBackLine", Vector3(0, 0.10, row_sign * 12.55), Vector3(26.0, 0.025, 0.075), markings)
	_add_parent_box(parking, "ParkingDriveAisle", Vector3(0, 0.085, 0), Vector3(27.0, 0.045, 6.8), _mat(Color(0.13, 0.145, 0.16), 0.92))
	var parked_colors := [Color(0.62, 0.10, 0.075), Color(0.08, 0.30, 0.56), Color(0.68, 0.66, 0.58), Color(0.12, 0.15, 0.18), Color(0.48, 0.22, 0.12)]
	var car_index := 0
	for row_sign in [-1.0, 1.0]:
		for x_pos in [-10.0, -5.0, 0.0, 5.0, 10.0]:
			_create_parked_car(parking, Vector3(x_pos, 0, row_sign * 8.8), parked_colors[car_index % parked_colors.size()], PI if row_sign < 0 else 0.0, car_index)
			car_index += 1
	var parking_lamp := MeshInstance3D.new()
	var pole := CylinderMesh.new()
	pole.top_radius = 0.055
	pole.bottom_radius = 0.10
	pole.height = 5.0
	parking_lamp.mesh = pole
	parking_lamp.position = Vector3(13.0, 2.5, 13.0)
	parking_lamp.material_override = metal
	parking.add_child(parking_lamp)
	var lamp_head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.46
	lamp_head.mesh = head_mesh
	lamp_head.position = Vector3(13.0, 5.05, 13.0)
	lamp_head.material_override = _glow_material(Color(1.0, 0.78, 0.46))
	parking.add_child(lamp_head)
	var sign := Label3D.new()
	sign.text = "CITY PARKING"
	sign.font_size = 58
	sign.pixel_size = 0.013
	sign.position = Vector3(0, 1.65, 14.2)
	sign.modulate = Color(0.9, 0.95, 1.0)
	parking.add_child(sign)

func _create_parked_car(parent: Node3D, local_position: Vector3, paint_color: Color, yaw: float, car_index: int) -> void:
	var car := StaticBody3D.new()
	car.name = "ParkedCar_%02d" % car_index
	car.position = local_position
	car.rotation.y = yaw
	parent.add_child(car)
	var paint := _mat(paint_color, 0.20)
	paint.metallic = 0.72
	var glass := _mat(Color(0.018, 0.07, 0.10), 0.12)
	glass.metallic = 0.2
	var rubber := _mat(Color(0.018, 0.02, 0.023), 0.96)
	var chrome := _mat(Color(0.58, 0.62, 0.65), 0.22)
	chrome.metallic = 0.8
	_add_car_box(car, "ParkedCarBody", Vector3(2.0, 0.64, 3.65), Vector3(0, 0.93, 0), paint)
	_add_car_box(car, "ParkedCarCabin", Vector3(1.58, 0.72, 1.78), Vector3(0, 1.48, 0.02), glass)
	_add_car_box(car, "ParkedCarRoof", Vector3(1.45, 0.13, 1.58), Vector3(0, 1.88, 0.02), paint)
	_add_car_box(car, "ParkedCarFrontGlass", Vector3(1.38, 0.45, 0.08), Vector3(0, 1.52, -0.88), glass)
	_add_car_box(car, "ParkedCarRearGlass", Vector3(1.34, 0.42, 0.08), Vector3(0, 1.52, 0.98), glass)
	_add_car_box(car, "ParkedCarFrontBumper", Vector3(2.0, 0.18, 0.14), Vector3(0, 0.64, -1.88), chrome)
	_add_car_box(car, "ParkedCarRearBumper", Vector3(2.0, 0.17, 0.14), Vector3(0, 0.64, 1.88), chrome)
	_add_car_box(car, "ParkedCarGrille", Vector3(0.62, 0.20, 0.045), Vector3(0, 0.99, -1.84), rubber)
	_add_car_box(car, "ParkedCarFrontLampLeft", Vector3(0.38, 0.14, 0.055), Vector3(-0.67, 1.02, -1.84), _glow_material(Color(1.0, 0.83, 0.56)))
	_add_car_box(car, "ParkedCarFrontLampRight", Vector3(0.38, 0.14, 0.055), Vector3(0.67, 1.02, -1.84), _glow_material(Color(1.0, 0.83, 0.56)))
	_add_car_box(car, "ParkedCarTailLampLeft", Vector3(0.32, 0.16, 0.055), Vector3(-0.70, 1.02, 1.84), _glow_material(Color(0.82, 0.025, 0.02)))
	_add_car_box(car, "ParkedCarTailLampRight", Vector3(0.32, 0.16, 0.055), Vector3(0.70, 1.02, 1.84), _glow_material(Color(0.82, 0.025, 0.02)))
	for side in [-1.0, 1.0]:
		_add_car_box(car, "ParkedCarSideGlassFront", Vector3(0.055, 0.40, 0.72), Vector3(side * 0.80, 1.50, -0.43), glass)
		_add_car_box(car, "ParkedCarSideGlassRear", Vector3(0.055, 0.39, 0.62), Vector3(side * 0.80, 1.50, 0.52), glass)
		_add_car_box(car, "ParkedCarMirror", Vector3(0.17, 0.14, 0.22), Vector3(side * 1.02, 1.42, -0.67), chrome)
		_add_car_box(car, "ParkedCarDoorHandleFront", Vector3(0.045, 0.055, 0.25), Vector3(side * 1.01, 1.04, -0.40), chrome)
		_add_car_box(car, "ParkedCarDoorHandleRear", Vector3(0.045, 0.055, 0.23), Vector3(side * 1.01, 1.04, 0.52), chrome)
	for side in [-1.0, 1.0]:
		for axle in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.36
			wheel_mesh.bottom_radius = 0.36
			wheel_mesh.height = 0.20
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(side, 0.47, axle * 1.18)
			wheel.rotation.z = PI * 0.5
			wheel.material_override = rubber
			car.add_child(wheel)
			var rim := MeshInstance3D.new()
			var rim_mesh := CylinderMesh.new()
			rim_mesh.top_radius = 0.16
			rim_mesh.bottom_radius = 0.16
			rim_mesh.height = 0.22
			rim.mesh = rim_mesh
			rim.position = wheel.position
			rim.rotation.z = PI * 0.5
			rim.material_override = chrome
			car.add_child(rim)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.05, 1.55, 3.8)
	collision.shape = shape
	collision.position.y = 1.0
	car.add_child(collision)


