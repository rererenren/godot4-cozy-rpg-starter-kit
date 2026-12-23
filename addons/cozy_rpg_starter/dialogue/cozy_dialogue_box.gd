class_name CozyDialogueBox
extends PanelContainer
## BBCode-safe typewriter dialogue box with skip-to-end, portrait slot, and choice buttons.

signal dialogue_started()
signal line_displayed(index: int, line: CozyDialogueLine)
signal blip_requested(pitch: float)
signal choice_selected(choice_index: int, choice_text: String)
signal dialogue_finished()

@export_range(10.0, 120.0, 5.0) var chars_per_second: float = 45.0
@export_range(1, 6, 1) var blip_every_n_chars: int = 3
@export var advance_action: StringName = &"ui_accept"

var _lines: Array[CozyDialogueLine] = []
var _current_index: int = -1
var _char_accumulator: float = 0.0
var _is_typing: bool = false
var _waiting_for_choice: bool = false

var _speaker_label: Label
var _body_label: RichTextLabel
var _portrait_rect: TextureRect
var _choices_box: VBoxContainer
var _prompt_label: Label


func _ready() -> void:
	_build_default_ui_if_empty()
	visible = false
	set_process(false)


func _build_default_ui_if_empty() -> void:
	if get_child_count() > 0:
		_speaker_label = find_child("SpeakerLabel", true, false) as Label
		_body_label = find_child("BodyLabel", true, false) as RichTextLabel
		_portrait_rect = find_child("PortraitRect", true, false) as TextureRect
		_choices_box = find_child("ChoicesBox", true, false) as VBoxContainer
		_prompt_label = find_child("PromptLabel", true, false) as Label
		return

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.11, 0.10, 0.94)
	style.border_color = Color(0.91, 0.75, 0.48, 1.0)
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(16)
	add_theme_stylebox_override("panel", style)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	add_child(hbox)

	_portrait_rect = TextureRect.new()
	_portrait_rect.name = "PortraitRect"
	_portrait_rect.custom_minimum_size = Vector2(96, 96)
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_rect.visible = false
	hbox.add_child(_portrait_rect)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	hbox.add_child(vbox)

	_speaker_label = Label.new()
	_speaker_label.name = "SpeakerLabel"
	_speaker_label.add_theme_color_override("font_color", Color(0.98, 0.84, 0.47, 1.0))
	_speaker_label.add_theme_font_size_override("font_size", 18)
	vbox.add_child(_speaker_label)

	_body_label = RichTextLabel.new()
	_body_label.name = "BodyLabel"
	_body_label.bbcode_enabled = true
	_body_label.fit_content = true
	_body_label.scroll_active = false
	_body_label.custom_minimum_size = Vector2(0, 64)
	_body_label.add_theme_color_override("default_color", Color(0.96, 0.94, 0.89, 1.0))
	_body_label.add_theme_font_size_override("normal_font_size", 16)
	vbox.add_child(_body_label)

	_choices_box = VBoxContainer.new()
	_choices_box.name = "ChoicesBox"
	_choices_box.add_theme_constant_override("separation", 6)
	vbox.add_child(_choices_box)

	_prompt_label = Label.new()
	_prompt_label.name = "PromptLabel"
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_prompt_label.add_theme_color_override("font_color", Color(0.84, 0.75, 0.60, 0.85))
	_prompt_label.add_theme_font_size_override("font_size", 13)
	_prompt_label.text = "[Enter / Click] Continue"
	vbox.add_child(_prompt_label)


func start_dialogue(lines: Array[CozyDialogueLine]) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_current_index = -1
	_waiting_for_choice = false
	visible = true
	set_process(true)
	dialogue_started.emit()
	_show_next_line()


func advance() -> void:
	if not visible or _waiting_for_choice:
		return
	if _is_typing:
		_finish_current_line()
	else:
		_show_next_line()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(advance_action):
		advance()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not _is_typing or _body_label == null:
		return
	var total_chars: int = _body_label.get_total_character_count()
	var prev_visible: int = _body_label.visible_characters
	_char_accumulator += chars_per_second * delta
	var next_visible: int = mini(int(_char_accumulator), total_chars)
	if next_visible > prev_visible:
		_body_label.visible_characters = next_visible
		if next_visible % blip_every_n_chars == 0:
			var line := _lines[_current_index]
			blip_requested.emit(line.voice_pitch)
	if next_visible >= total_chars:
		_finish_current_line()


func _show_next_line() -> void:
	_clear_choices()
	_current_index += 1
	if _current_index >= _lines.size():
		visible = false
		set_process(false)
		dialogue_finished.emit()
		return

	var line := _lines[_current_index]
	_speaker_label.text = line.speaker_name
	_body_label.text = line.text
	_body_label.visible_characters = 0
	_char_accumulator = 0.0
	_is_typing = true
	_waiting_for_choice = false
	_prompt_label.visible = false

	if _portrait_rect != null:
		_portrait_rect.texture = line.portrait
		_portrait_rect.visible = line.portrait != null

	line_displayed.emit(_current_index, line)


func _finish_current_line() -> void:
	_is_typing = false
	_body_label.visible_characters = -1
	var line := _lines[_current_index]
	if not line.choices.is_empty():
		_waiting_for_choice = true
		_prompt_label.visible = false
		for i in range(line.choices.size()):
			var choice_text: String = line.choices[i]
			var btn := Button.new()
			btn.text = choice_text
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.pressed.connect(_on_choice_pressed.bind(i, choice_text))
			_choices_box.add_child(btn)
			if i == 0:
				btn.grab_focus()
	else:
		_prompt_label.visible = true


func _on_choice_pressed(index: int, text: String) -> void:
	_waiting_for_choice = false
	choice_selected.emit(index, text)
	_show_next_line()


func _clear_choices() -> void:
	if _choices_box == null:
		return
	for child in _choices_box.get_children():
		child.queue_free()
