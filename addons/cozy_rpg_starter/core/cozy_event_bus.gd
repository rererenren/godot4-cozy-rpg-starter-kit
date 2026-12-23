class_name CozyEventBus
extends Node
## Decoupled global signal hub for 2D Cozy RPG gameplay systems.

signal dialogue_requested(lines: Array[CozyDialogueLine])
signal dialogue_finished()
signal inventory_changed(item_id: StringName, new_count: int)
signal time_phase_changed(phase_name: StringName, hour: float)
signal camera_shake_requested(trauma: float)
signal toast_requested(message: String)
