extends CanvasLayer

var quest_label: Label
var health_label: Label
var hint_label: Label
var inventory_label: Label
var toast_label: Label

func _ready() -> void:
    add_to_group("hud")
    _build()
    GameState.state_changed.connect(refresh)
    refresh()

func _build() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)

    var top := PanelContainer.new()
    top.position = Vector2(18, 18)
    top.custom_minimum_size = Vector2(430, 92)
    top.add_theme_stylebox_override("panel", _style())
    root.add_child(top)

    var stack := VBoxContainer.new()
    stack.add_theme_constant_override("separation", 5)
    top.add_child(stack)

    var title := Label.new()
    title.text = "NEXUS  /  IDEAL WORLD"
    title.add_theme_font_size_override("font_size", 17)
    title.add_theme_color_override("font_color", Color(0.55, 0.82, 0.98))
    stack.add_child(title)

    health_label = Label.new()
    health_label.add_theme_font_size_override("font_size", 15)
    stack.add_child(health_label)
    quest_label = Label.new()
    quest_label.add_theme_font_size_override("font_size", 15)
    stack.add_child(quest_label)

    inventory_label = Label.new()
    inventory_label.add_theme_font_size_override("font_size", 13)
    inventory_label.add_theme_color_override("font_color", Color(0.75, 0.82, 0.88))
    stack.add_child(inventory_label)

    hint_label = Label.new()
    hint_label.text = "WASD движение • SHIFT бег • SPACE прыжок • E взаимодействие • F атака • F5 сохранить"
    hint_label.position = Vector2(18, -42)
    hint_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    hint_label.add_theme_font_size_override("font_size", 13)
    root.add_child(hint_label)

    toast_label = Label.new()
    toast_label.position = Vector2(0, 115)
    toast_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
    toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    toast_label.add_theme_font_size_override("font_size", 18)
    toast_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.42))
    root.add_child(toast_label)

func _style() -> StyleBox:
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.025, 0.045, 0.07, 0.88)
    style.border_color = Color(0.25, 0.45, 0.6, 0.8)
    style.set_border_width_all(1)
    style.set_corner_radius_all(8)
    style.content_margin_left = 14
    style.content_margin_right = 14
    style.content_margin_top = 9
    style.content_margin_bottom = 9
    return style

func refresh() -> void:
    if quest_label == null:
        return
    health_label.text = "Здоровье: %d / %d" % [GameState.health, GameState.MAX_HEALTH]
    quest_label.text = GameState.get_quest_text()
    inventory_label.text = "Инвентарь: осколки памяти %d/3" % GameState.fragments_collected

func show_toast(message: String) -> void:
    toast_label.text = message
    var timer := get_tree().create_timer(2.5)
    timer.timeout.connect(func(): toast_label.text = "")
