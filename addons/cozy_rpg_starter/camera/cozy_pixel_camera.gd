class_name CozyPixelCamera
extends Camera2D
## Pixel-snapped smooth 2D camera with trauma-based screen shake for Cozy RPGs.

@export var follow_target: Node2D
@export_range(1.0, 30.0, 0.5) var follow_smoothing: float = 8.0
@export var snap_to_whole_pixels: bool = true
@export_group("Trauma Shake")
@export_range(0.5, 5.0, 0.1) var trauma_decay: float = 2.4
@export var max_shake_offset: Vector2 = Vector2(8.0, 6.0)
@export_range(0.0, 0.2, 0.005) var max_shake_rotation: float = 0.015

var _trauma: float = 0.0
var _exact_position: Vector2 = Vector2.ZERO
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_exact_position = global_position


func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func _process(delta: float) -> void:
	if is_instance_valid(follow_target):
		var weight: float = 1.0 - exp(-follow_smoothing * delta)
		_exact_position = _exact_position.lerp(follow_target.global_position, weight)

	var shake_offset := Vector2.ZERO
	if _trauma > 0.0:
		var shake: float = _trauma * _trauma
		shake_offset.x = max_shake_offset.x * shake * _rng.randf_range(-1.0, 1.0)
		shake_offset.y = max_shake_offset.y * shake * _rng.randf_range(-1.0, 1.0)
		rotation = max_shake_rotation * shake * _rng.randf_range(-1.0, 1.0)
		_trauma = maxf(_trauma - trauma_decay * delta, 0.0)
	else:
		rotation = 0.0

	var target_pos: Vector2 = _exact_position + shake_offset
	global_position = target_pos.round() if snap_to_whole_pixels else target_pos
