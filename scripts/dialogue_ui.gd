extends CanvasLayer

signal dialogue_finished(context: String, choice_index: int)

var active_context := ""
var lines: Array = []
var choices: Array = []
var line_index := 0
var panel: PanelContainer
var speaker_label: Label
var body_label: Label
var choices_box: VBoxContainer

func _ready() -> void:
    add_to_group("dialogue_ui")
    _build_ui()
    visible = false

func _build_ui() -> void:
    panel = PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
    panel.position = Vector2(32, -250)
    panel.size = Vector2(-64, 218)
    panel.add_theme_stylebox_override("panel", _panel_style())
    add_child(panel)

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 22)
    margin.add_theme_constant_override("margin_right", 22)
    margin.add_theme_constant_override("margin_top", 16)
    margin.add_theme_constant_override("margin_bottom", 16)
    panel.add_child(margin)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 10)
    margin.add_child(layout)

    speaker_label = Label.new()
    speaker_label.add_theme_font_size_override("font_size", 20)
    speaker_label.add_theme_color_override("font_color", Color(0.95, 0.78, 0.35))
    layout.add_child(speaker_label)

    body_label = Label.new()
    body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    body_label.custom_minimum_size.y = 66
    body_label.add_theme_font_size_override("font_size", 17)
    layout.add_child(body_label)

    choices_box = VBoxContainer.new()
    choices_box.add_theme_constant_override("separation", 6)
    layout.add_child(choices_box)

func _panel_style() -> StyleBox:
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.035, 0.055, 0.085, 0.96)
    style.border_color = Color(0.35, 0.55, 0.68, 0.9)
    style.set_border_width_all(2)
    style.set_corner_radius_all(10)
    style.content_margin_left = 12
    style.content_margin_right = 12
    return style

func start_dialogue(speaker: String, new_lines: Array, new_choices: Array, context: String) -> void:
    if visible:
        return
    active_context = context
    lines = new_lines
    choices = new_choices
    line_index = 0
    speaker_label.text = speaker
    visible = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    _render_line()

func _render_line() -> void:
    body_label.text = str(lines[line_index]) if line_index < lines.size() else ""
    for child in choices_box.get_children():
        child.queue_free()
    if line_index < lines.size() - 1:
        var next_button := Button.new()
        next_button.text = "Продолжить  ›"
        next_button.pressed.connect(_advance)
        choices_box.add_child(next_button)
    elif choices.is_empty():
        var close_button := Button.new()
        close_button.text = "Закрыть"
        close_button.pressed.connect(func(): _finish(-1))
        choices_box.add_child(close_button)
    else:
        for index in range(choices.size()):
            var choice_button := Button.new()
            choice_button.text = str(choices[index])
            choice_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            choice_button.pressed.connect(_finish.bind(index))
            choices_box.add_child(choice_button)

func _advance() -> void:
    line_index += 1
    _render_line()

func _finish(choice_index: int) -> void:
    var finished_context := active_context
    visible = false
    dialogue_finished.emit(finished_context, choice_index)
    if get_viewport().get_window().has_focus():
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
