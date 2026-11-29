class_name Effects
extends RefCounted
##particle effects
##https://docs.godotengine.org/en/stable/tutorials/3d/particles/creating_a_3d_particle_system.html

static var _glow_mesh: QuadMesh
static var _fade_gradient: Gradient


##A tiny flash where a weapon fires.
static func muzzle_flash(parent: Node, world_position: Vector3, color: Color) -> void:
	_spawn(parent, world_position, _make_burst(5, 0.1, 18.0, 2.2, color))


##Sparks where a laser hits something.
static func hit_sparks(parent: Node, world_position: Vector3, color: Color) -> void:
	_spawn(parent, world_position, _make_burst(14, 0.35, 45.0, 1.8, color))


static func explosion(parent: Node, world_position: Vector3, size: float) -> void:
	var fireball: CPUParticles3D = _make_burst(24, 0.8, 35.0 * size, 9.0 * size, Color(1.0, 0.55, 0.15))
	_spawn(parent, world_position, fireball)
	var sparks: CPUParticles3D = _make_burst(30, 1.1, 90.0 * size, 2.0 * size, Color(1.0, 0.9, 0.6))
	_spawn(parent, world_position, sparks)

	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.6, 0.25)
	light.light_energy = 4.0
	light.omni_range = 90.0 * size
	parent.add_child(light)
	light.global_position = world_position
	var tween: Tween = light.create_tween()
	tween.tween_property(light, "light_energy", 0.0, 0.4)
	tween.tween_callback(light.queue_free)


##A continuous exhaust trail that streams backwards
static func make_engine_trail(color: Color, size: float) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.amount = 22
	particles.lifetime = 0.45
	particles.local_coords = false
	particles.direction = Vector3(0.0, 0.0, 1.0)
	particles.spread = 6.0
	particles.gravity = Vector3.ZERO
	particles.initial_velocity_min = 8.0
	particles.initial_velocity_max = 16.0
	particles.scale_amount_min = size * 0.6
	particles.scale_amount_max = size
	particles.color = color
	particles.color_ramp = _get_fade_gradient()
	particles.mesh = _get_glow_mesh()
	particles.emitting = true
	return particles


static func _spawn(parent: Node, world_position: Vector3, particles: CPUParticles3D) -> void:
	parent.add_child(particles)
	particles.global_position = world_position
	particles.emitting = true


static func _make_burst(
	amount: int, lifetime: float, speed: float, size: float, color: Color
) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.emitting = false
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = amount
	particles.lifetime = lifetime
	particles.direction = Vector3.UP
	particles.spread = 180.0
	particles.gravity = Vector3.ZERO
	particles.initial_velocity_min = speed * 0.4
	particles.initial_velocity_max = speed
	particles.scale_amount_min = size * 0.6
	particles.scale_amount_max = size
	particles.color = color
	particles.color_ramp = _get_fade_gradient()
	particles.mesh = _get_glow_mesh()
	particles.finished.connect(particles.queue_free)
	return particles


static func _get_fade_gradient() -> Gradient:
	if _fade_gradient == null:
		_fade_gradient = Gradient.new()
		_fade_gradient.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
		_fade_gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	return _fade_gradient


static func _get_glow_mesh() -> QuadMesh:
	if _glow_mesh == null:
		var edge := Gradient.new()
		edge.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
		edge.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
		var texture := GradientTexture2D.new()
		texture.gradient = edge
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(1.0, 0.5)
		texture.width = 64
		texture.height = 64

		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.vertex_color_use_as_albedo = true
		material.albedo_texture = texture
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		material.billboard_keep_scale = true

		_glow_mesh = QuadMesh.new()
		_glow_mesh.size = Vector2(1.0, 1.0)
		_glow_mesh.material = material
	return _glow_mesh
