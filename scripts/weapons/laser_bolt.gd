class_name LaserBolt
extends Area3D

##Projectile approach adapted from the KidsCanCode 3D shooting recipe
##https://kidscancode.org/godot_recipes/3.x/3d/3d_shooting/index.html


const HIT_SOUND: AudioStream = preload("res://assets/audio/sfx_hit.ogg")

@export var speed: float = 250.0
@export var lifetime: float = 2.5

var _damage: int = 10
var _color: Color = Color.WHITE
var _age: float = 0.0
var _spent: bool = false

@onready var _mesh: MeshInstance3D = $Mesh


##Call before adding the bolt to the scene tree
func setup(damage: int, color: Color, layer: int, mask: int) -> void:
	_damage = damage
	_color = color
	collision_layer = layer
	collision_mask = mask


func _ready() -> void:
	monitorable = false
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = _color
	_mesh.material_override = material
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	global_position -= global_transform.basis.z * speed * delta
	_age += delta
	if _age >= lifetime:
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if _spent:
		return
	_spent = true
	var health: HealthComponent = body.get_node_or_null("HealthComponent") as HealthComponent
	if health != null:
		health.take_damage(_damage)
	Effects.hit_sparks(get_tree().current_scene, global_position, _color)
	AudioManager.play_sfx_3d(HIT_SOUND, global_position, -4.0)
	queue_free()
