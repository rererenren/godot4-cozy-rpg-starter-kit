class_name CozyAudioPool
extends Node
## Lightweight polyphonic AudioStreamPlayer pool with pitch jitter for juicy UI & RPG SFX.

@export_range(2, 32, 1) var pool_size: int = 8
@export var bus_name: StringName = &"Master"

var _players: Array[AudioStreamPlayer] = []
var _next_index: int = 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	for i in range(pool_size):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer_%d" % i
		player.bus = bus_name
		add_child(player)
		_players.append(player)


func play_sfx(stream: AudioStream, volume_db: float = 0.0, pitch_base: float = 1.0, pitch_jitter: float = 0.06) -> void:
	if stream == null or _players.is_empty():
		return
	var player := _players[_next_index]
	_next_index = (_next_index + 1) % _players.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = maxf(0.1, pitch_base + _rng.randf_range(-pitch_jitter, pitch_jitter))
	player.play()
