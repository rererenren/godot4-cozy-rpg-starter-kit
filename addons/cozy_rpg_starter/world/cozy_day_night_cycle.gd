class_name CozyDayNightCycle
extends CanvasModulate
## Smooth 24-hour Dawn / Day / Sunset / Night tint controller for 2D Cozy RPGs.

signal hour_changed(hour: int)
signal phase_changed(phase_name: StringName)

@export_range(0.0, 24.0, 0.25) var current_hour: float = 9.0
@export_range(10.0, 3600.0, 10.0) var real_seconds_per_game_day: float = 360.0
@export var paused: bool = false

@export_group("Palette Tints")
@export var color_night: Color = Color(0.28, 0.34, 0.56, 1.0)
@export var color_dawn: Color = Color(0.96, 0.78, 0.68, 1.0)
@export var color_day: Color = Color(1.0, 0.99, 0.96, 1.0)
@export var color_sunset: Color = Color(0.95, 0.64, 0.48, 1.0)

var _last_whole_hour: int = -1
var _last_phase: StringName = &""


func _ready() -> void:
	_apply_tint()


func _process(delta: float) -> void:
	if paused or real_seconds_per_game_day <= 0.0:
		return
	current_hour = fposmod(current_hour + (24.0 / real_seconds_per_game_day) * delta, 24.0)
	_apply_tint()


func set_hour(hour_value: float) -> void:
	current_hour = fposmod(hour_value, 24.0)
	_apply_tint()


func get_phase_name() -> StringName:
	if current_hour >= 5.0 and current_hour < 8.0:
		return &"dawn"
	if current_hour >= 8.0 and current_hour < 17.0:
		return &"day"
	if current_hour >= 17.0 and current_hour < 20.0:
		return &"sunset"
	return &"night"


func format_clock_24h() -> String:
	var h: int = int(floor(current_hour)) % 24
	var m: int = int(floor((current_hour - floor(current_hour)) * 60.0)) % 60
	return "%02d:%02d" % [h, m]


func _apply_tint() -> void:
	color = _sample_color(current_hour)
	var whole_hour: int = int(floor(current_hour)) % 24
	if whole_hour != _last_whole_hour:
		_last_whole_hour = whole_hour
		hour_changed.emit(whole_hour)
	var phase: StringName = get_phase_name()
	if phase != _last_phase:
		_last_phase = phase
		phase_changed.emit(phase)


func _sample_color(hour: float) -> Color:
	if hour < 5.0:
		return color_night
	if hour < 7.0:
		return color_night.lerp(color_dawn, (hour - 5.0) / 2.0)
	if hour < 9.0:
		return color_dawn.lerp(color_day, (hour - 7.0) / 2.0)
	if hour < 17.0:
		return color_day
	if hour < 19.0:
		return color_day.lerp(color_sunset, (hour - 17.0) / 2.0)
	if hour < 21.0:
		return color_sunset.lerp(color_night, (hour - 19.0) / 2.0)
	return color_night
