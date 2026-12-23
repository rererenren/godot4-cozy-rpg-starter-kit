class_name CozyItemData
extends Resource
## Item metadata definition for CozyInventory.

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export_range(1, 999, 1) var max_stack: int = 99
@export_range(0, 999999, 1) var sell_price: int = 10
