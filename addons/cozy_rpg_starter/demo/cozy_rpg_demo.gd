extends Node2D
## Self-contained playable demo scene showcasing every module in Cozy RPG Starter Kit.

@onready var _camera: CozyPixelCamera = $CozyPixelCamera
@onready var _day_night: CozyDayNightCycle = $CozyDayNightCycle
@onready var _dialogue_box: CozyDialogueBox = $UILayer/DialogueAnchor/CozyDialogueBox
@onready var _clock_label: Label = $UILayer/HUDPanel/HUDVBox/ClockLabel
@onready var _inventory_label: Label = $UILayer/HUDPanel/HUDVBox/InventoryLabel
@onready var _status_label: Label = $UILayer/HUDPanel/HUDVBox/StatusLabel
@onready var _hour_slider: HSlider = $UILayer/HUDPanel/HUDVBox/HourSlider

var _inventory := CozyInventory.new()


func _ready() -> void:
	_inventory.add_item(&"healing_herb", 3)
	_inventory.add_item(&"apple_pie", 1)
	_inventory.changed.connect(_refresh_inventory_label)
	_dialogue_box.choice_selected.connect(_on_dialogue_choice)
	_dialogue_box.dialogue_finished.connect(func() -> void: _status_label.text = "Dialogue completed!")
	_hour_slider.value = _day_night.current_hour
	_refresh_inventory_label()
	_refresh_clock()


func _process(_delta: float) -> void:
	_refresh_clock()


func _refresh_clock() -> void:
	_clock_label.text = "Time: %s (%s)" % [_day_night.format_clock_24h(), String(_day_night.get_phase_name()).capitalize()]


func _refresh_inventory_label() -> void:
	var parts: PackedStringArray = PackedStringArray()
	for slot in _inventory.get_slots_snapshot():
		parts.append("%s x%d" % [String(slot["id"]), int(slot["count"])])
	_inventory_label.text = "Inventory: " + (", ".join(parts) if not parts.is_empty() else "(empty)")


func _on_talk_button_pressed() -> void:
	var lines: Array[CozyDialogueLine] = [
		CozyDialogueLine.create(
			"Innkeeper Mira",
			"Welcome to [color=#ffd166]Maplebrook Village[/color]! Would you like a warm lantern or a healing herb?",
			PackedStringArray(["Take 1 Healing Herb", "Take 1 Lantern", "Just browsing"])
		),
		CozyDialogueLine.create(
			"Innkeeper Mira",
			"Safe travels out there — press [b]Enter[/b] or click Continue anytime!"
		),
	]
	_dialogue_box.start_dialogue(lines)


func _on_dialogue_choice(choice_index: int, choice_text: String) -> void:
	_status_label.text = "Selected: %s" % choice_text
	if choice_index == 0:
		_inventory.add_item(&"healing_herb", 1)
	elif choice_index == 1:
		_inventory.add_item(&"warm_lantern", 1)


func _on_add_herb_pressed() -> void:
	_inventory.add_item(&"healing_herb", 1)
	_status_label.text = "+1 healing_herb added"


func _on_shake_pressed() -> void:
	_camera.add_trauma(0.55)
	_status_label.text = "Camera trauma shake triggered!"


func _on_hour_slider_changed(value: float) -> void:
	_day_night.paused = true
	_day_night.set_hour(value)
