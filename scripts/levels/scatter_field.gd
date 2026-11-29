@tool
class_name ScatterField
extends Node3D

##Running code in the editor
##https://docs.godotengine.org/en/stable/tutorials/plugins/running_code_in_the_editor.html

const VOXELIZATION_TARGET: PackedScene = preload("res://src/voxelization_target.tscn")

@export var models: Array[PackedScene] = []
@export var count: int = 40

@export var area_size: Vector3 = Vector3(800.0, 200.0, 800.0)
@export var min_scale: float = 8.0
@export var max_scale: float = 30.0
@export var random_seed: int = 1
##Solid objects get collision
@export var solid: bool = true
##Sit objects on the ground
@export var place_on_ground: bool = false

@export var keep_clear_positions: PackedVector3Array = PackedVector3Array()
@export var keep_clear_radius: float = 100.0
##Collider radius
@export_range(0.3, 1.2) var collider_fit: float = 0.85

@export var generate: bool = false:
	set(value):
		generate = false
		if value:
			_regenerate.call_deferred()


func _regenerate() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	var scene_root: Node = get_tree().edited_scene_root
	if scene_root == null or models.is_empty():
		push_warning("ScatterField: needs an open scene and at least one model.")
		return

	for child in get_children():
		remove_child(child)
		child.queue_free()

	var clear_positions: PackedVector3Array = _collect_clear_positions(scene_root)
	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed
	var placed: int = 0
	var attempts: int = 0
	while placed < count and attempts < count * 20:
		attempts += 1
		var local_position := Vector3(
			rng.randf_range(-0.5, 0.5) * area_size.x,
			0.0 if place_on_ground else rng.randf_range(-0.5, 0.5) * area_size.y,
			rng.randf_range(-0.5, 0.5) * area_size.z
		)
		if _is_in_clear_zone(to_global(local_position), clear_positions):
			continue
		if _place_one(rng, scene_root, local_position, placed):
			placed += 1
	print("ScatterField '%s': placed %d objects." % [name, placed])


func _collect_clear_positions(scene_root: Node) -> PackedVector3Array:
	var positions := PackedVector3Array(keep_clear_positions)
	for marker in scene_root.find_children("*", "Marker3D", true, false):
		positions.append((marker as Marker3D).global_position)
	var gate := scene_root.find_child("ExitGate", true, false) as Node3D
	if gate != null:
		positions.append(gate.global_position)
	return positions


func _is_in_clear_zone(world_position: Vector3, clear_positions: PackedVector3Array) -> bool:
	for zone in clear_positions:
		if world_position.distance_to(zone) < keep_clear_radius:
			return true
	return false


func _place_one(
	rng: RandomNumberGenerator, scene_root: Node, local_position: Vector3, index: int
) -> bool:
	var model_scene: PackedScene = models[rng.randi() % models.size()]
	if model_scene == null:
		return false
	var scale_factor: float = rng.randf_range(min_scale, max_scale)
	var rotation_euler := Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)
	if not place_on_ground:
		rotation_euler = Vector3(
			rng.randf_range(0.0, TAU), rng.randf_range(0.0, TAU), rng.randf_range(0.0, TAU)
		)

	var holder: Node3D
	if solid:
		holder = StaticBody3D.new()
	else:
		holder = Node3D.new()
	holder.name = "Object%d" % index
	holder.position = local_position
	add_child(holder)
	holder.owner = scene_root

	var model: Node3D = model_scene.instantiate() as Node3D
	model.scale = Vector3.ONE * scale_factor
	model.rotation = rotation_euler
	holder.add_child(model)
	model.owner = scene_root

	if not solid:
		return true

	var box: AABB = _get_model_aabb(model)
	var center: Vector3 = Basis.from_euler(rotation_euler) * (box.get_center() * scale_factor)
	var radius: float = maxf(box.size.x, maxf(box.size.y, box.size.z)) * 0.5
	radius = maxf(radius, 0.5) * scale_factor * collider_fit

	var collider := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	collider.shape = sphere
	collider.position = center
	holder.add_child(collider)
	collider.owner = scene_root

	var target: Node = VOXELIZATION_TARGET.instantiate()
	holder.add_child(target)
	target.owner = scene_root
	return true


func _get_model_aabb(model: Node3D) -> AABB:
	var meshes: Array[Node] = model.find_children("*", "MeshInstance3D", true, false)
	if model is MeshInstance3D:
		meshes.append(model)
	var result := AABB()
	var is_first: bool = true
	for node in meshes:
		var mesh_instance := node as MeshInstance3D
		var transform_to_model: Transform3D = Transform3D.IDENTITY
		if mesh_instance != model:
			transform_to_model = mesh_instance.transform
			var parent: Node = mesh_instance.get_parent()
			while parent != null and parent != model:
				transform_to_model = (parent as Node3D).transform * transform_to_model
				parent = parent.get_parent()
		var box: AABB = transform_to_model * mesh_instance.get_aabb()
		if is_first:
			result = box
			is_first = false
		else:
			result = result.merge(box)
	return result
