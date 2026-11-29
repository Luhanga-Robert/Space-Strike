class_name GroundVisual
extends MeshInstance3D
##Draws the planet's ground
##Solid collision comes from the Ground body


@export var size: float = 8000.0
@export var ground_color: Color = Color(0.55, 0.42, 0.27)


func _ready() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(size, size)
	var material := StandardMaterial3D.new()
	material.albedo_color = ground_color
	material.roughness = 1.0
	plane.material = material
	mesh = plane
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
