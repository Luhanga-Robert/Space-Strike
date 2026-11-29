class_name EngineTrail
extends Node3D
##Particle trails
##https://docs.godotengine.org/en/stable/tutorials/3d/particles/creating_a_3d_particle_system.html

@export var color: Color = Color(0.4, 0.75, 1.0)
@export var size: float = 2.2


func _ready() -> void:
	add_child(Effects.make_engine_trail(color, size))
