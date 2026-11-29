extends Node
##Music by Florian Stracker from assignment resources
##Sound effects: Kenney (CC0) - Sci-Fi Sounds, Impact Sounds and UI Pack

const SFX_CLICK: AudioStream = preload("res://assets/audio/sfx_click.ogg")
const POOL_SIZE: int = 8
const MUSIC_VOLUME_DB: float = -10.0

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _next_sfx_player: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = MUSIC_VOLUME_DB
	_music_player.finished.connect(_music_player.play)
	add_child(_music_player)
	for _i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_sfx_players.append(player)
	get_tree().node_added.connect(_on_node_added)


##looping music track
func play_music(stream: AudioStream) -> void:
	if stream == null:
		return
	if _music_player.stream == stream and _music_player.playing:
		return
	_music_player.stream = stream
	_music_player.play()


func play_sfx(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	var player: AudioStreamPlayer = _sfx_players[_next_sfx_player]
	_next_sfx_player = (_next_sfx_player + 1) % POOL_SIZE
	player.stream = stream
	player.volume_db = volume_db
	player.play()


##Plays sound in the 3D game world
func play_sfx_3d(stream: AudioStream, world_position: Vector3, volume_db: float = 0.0) -> void:
	var scene: Node = get_tree().current_scene
	if stream == null or scene == null:
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.volume_db = volume_db
	player.unit_size = 40.0
	player.max_distance = 900.0
	player.finished.connect(player.queue_free)
	scene.add_child(player)
	player.global_position = world_position
	player.play()


func _on_node_added(node: Node) -> void:
	var button := node as Button
	if button != null:
		button.pressed.connect(_play_click)


func _play_click() -> void:
	play_sfx(SFX_CLICK, -4.0)
