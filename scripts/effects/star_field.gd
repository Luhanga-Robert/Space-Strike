class_name StarField
extends MultiMeshInstance3D
##Using MultiMesh
##https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html

@export var star_count: int = 700
@export var radius: float = 3500.0
@export var min_size: float = 6.0
@export var max_size: float = 16.0
@export var random_seed: int = 11


func _ready() -> void:
	var star_mesh := SphereMesh.new()
	star_mesh.radius = 1.0
	star_mesh.height = 2.0
	star_mesh.radial_segments = 4
	star_mesh.rings = 2
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 1.0, 1.0)
	star_mesh.material = material

	var stars := MultiMesh.new()
	stars.transform_format = MultiMesh.TRANSFORM_3D
	stars.mesh = star_mesh
	stars.instance_count = star_count

	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed
	for i in star_count:
		var direction := Vector3(
			rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)
		).normalized()
		var star_scale: float = rng.randf_range(min_size, max_size)
		var star_basis: Basis = Basis.from_scale(Vector3.ONE * star_scale)
		stars.set_instance_transform(i, Transform3D(star_basis, direction * radius))

	multimesh = stars
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _process(_delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null:
		global_position = camera.global_position
