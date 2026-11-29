class_name LevelController
extends Node
## Pathfinding uses the Godot Flight Navigation 3D plugin (RevolNoom)
## https://github.com/RevolNoom/godot_flight_navigation_3d


signal player_spawned(ship: PlayerShip)
signal kills_changed(kills: int, required: int)
signal objective_completed
signal level_completed(time_seconds: float)
signal player_died

@export var required_kills: int = 5
const LEVEL_MUSIC: AudioStream = preload("res://assets/audio/music_level.wav")
@export var player_scene: PackedScene
##Used when no ship was chosen in the menu
@export var fallback_ship_stats: ShipStats

var kills: int = 0
var elapsed_time: float = 0.0
var is_running: bool = false
var is_objective_complete: bool = false
var player: PlayerShip
var exit_gate: ExitGate

var _level: Node
var _camera: FollowCamera
var _navigation: FlightNavigation3D


static func format_time(seconds: float) -> String:
	return "%02d:%02d" % [floori(seconds / 60.0), int(seconds) % 60]


func _ready() -> void:
	_level = get_parent()
	_camera = _level.get_node_or_null("Camera3D") as FollowCamera
	_navigation = _level.get_node_or_null("FlightNavigation3D") as FlightNavigation3D
	exit_gate = _level.get_node_or_null("ExitGate") as ExitGate
	if player_scene == null:
		push_error("LevelController: Player Scene is not assigned.")
		return
	if _camera == null or _navigation == null or exit_gate == null:
		push_error("LevelController: Camera3D, FlightNavigation3D or ExitGate sibling is missing.")
		return
	_start.call_deferred()


func _process(delta: float) -> void:
	if is_running:
		elapsed_time += delta


func _start() -> void:
	var player_spawn := _level.get_node_or_null("PlayerSpawn") as Marker3D
	var enemy_spawns: Node = _level.get_node_or_null("EnemySpawns")
	if player_spawn == null or enemy_spawns == null:
		push_error("LevelController: PlayerSpawn or EnemySpawns sibling is missing.")
		return

	var hud := LevelHud.new()
	hud.setup(self)
	_level.add_child(hud)

	var touch_controls := TouchControls.new()
	touch_controls.setup(self)
	_level.add_child(touch_controls)
	AudioManager.play_music(LEVEL_MUSIC)

	_spawn_player(player_spawn)
	var enemy_count: int = _spawn_enemies(enemy_spawns)
	if enemy_count < required_kills:
		push_warning("LevelController: only %d enemies for %d required kills." % [enemy_count, required_kills])

	exit_gate.player_entered.connect(_on_gate_entered)
	exit_gate.set_active(false)
	kills_changed.emit(kills, required_kills)
	is_running = true
	print("Level started: destroy %d enemies, then fly through the gate." % required_kills)


func _spawn_player(spawn: Marker3D) -> void:
	var ship: PlayerShip = player_scene.instantiate() as PlayerShip
	ship.stats = _choose_ship_stats()
	ship.transform = spawn.global_transform
	_level.add_child(ship)
	ship.destroyed.connect(_on_player_destroyed)
	player = ship
	_camera.target = ship
	_camera.snap_to_target()
	player_spawned.emit(ship)


func _spawn_enemies(spawns_parent: Node) -> int:
	var spawned: int = 0
	for child in spawns_parent.get_children():
		var spawn := child as EnemySpawnPoint
		if spawn == null or spawn.enemy_scene == null:
			continue
		var enemy: EnemyShip = spawn.enemy_scene.instantiate() as EnemyShip
		enemy.setup(player, _navigation)
		enemy.position = spawn.global_position
		enemy.destroyed.connect(_on_enemy_destroyed)
		_level.add_child(enemy)
		spawned += 1
	return spawned


func _choose_ship_stats() -> ShipStats:
	if GameState.selected_ship_stats != null:
		return GameState.selected_ship_stats
	return fallback_ship_stats


func _on_enemy_destroyed(_enemy: EnemyShip) -> void:
	kills += 1
	kills_changed.emit(kills, required_kills)
	print("Enemies destroyed: %d / %d" % [kills, required_kills])
	if kills >= required_kills and not is_objective_complete:
		is_objective_complete = true
		exit_gate.set_active(true)
		objective_completed.emit()
		print("Objective complete: the gate is open. Fly through it!")


func _on_gate_entered() -> void:
	if not is_running:
		return
	is_running = false
	print("Level complete! Time: %s" % format_time(elapsed_time))
	level_completed.emit(elapsed_time)


func _on_player_destroyed() -> void:
	is_running = false
	print("Player destroyed.")
	player_died.emit()
