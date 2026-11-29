class_name ExitGate
extends Area3D
##Thelevel's destination. Locked (gray) until the kill target is reached,
##then active (green)

signal player_entered

@export var ring_radius: float = 40.0
@export var trigger_radius: float = 45.0
@export var beam_height: float = 900.0
@export var locked_color: Color = Color(1.0, 0.25, 0.2)
@export var active_color: Color = Color(0.2, 1.0, 0.4)
@export var show_visuals: bool = false

var is_active: bool = false

var _ring_material := StandardMaterial3D.new()
var _beam_material := StandardMaterial3D.new()


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2  # the player's physics layer
	monitorable = false
	_build_trigger()
	if show_visuals:
		_build_visuals()
	body_entered.connect(_on_body_entered)
	set_active(false)


func set_active(value: bool) -> void:
	is_active = value
	var color: Color = active_color if value else locked_color
	_ring_material.albedo_color = Color(color, 0.9)
	_beam_material.albedo_color = Color(color, 0.25)
	if value:
		for body in get_overlapping_bodies():
			_on_body_entered(body)


func _build_trigger() -> void:
	var collider := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = trigger_radius
	collider.shape = sphere
	add_child(collider)


func _build_visuals() -> void:
	_setup_material(_ring_material)
	_setup_material(_beam_material)

	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = ring_radius - 3.0
	torus.outer_radius = ring_radius + 3.0
	ring.mesh = torus
	ring.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	ring.material_override = _ring_material
	add_child(ring)

	var beam := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 5.0
	cylinder.bottom_radius = 5.0
	cylinder.height = beam_height
	beam.mesh = cylinder
	beam.position = Vector3(0.0, beam_height * 0.5, 0.0)
	beam.material_override = _beam_material
	add_child(beam)


func _setup_material(material: StandardMaterial3D) -> void:
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED


func _on_body_entered(body: Node3D) -> void:
	if is_active and body is PlayerShip:
		player_entered.emit()
