extends Node

signal state_changed

const SAVE_PATH := "user://nexus_ideal_world_save.json"
var health: int = MAX_HEALTH
var knockout_pending := false
var quest_stage: int = 0
var fragments_collected: int = 0
var collected_fragment_ids: Array[int] = []
var inventory: Dictionary = {}
var saved_position: Vector3 = Vector3(0, 1.2, 5)

func _ready() -> void:
    load_game()

func start_first_quest() -> void:
    if quest_stage == 0:
        quest_stage = 1
        state_changed.emit()
        save_game(saved_position)

func collect_fragment(fragment_id: int) -> bool:
    if quest_stage != 1 or collected_fragment_ids.has(fragment_id):
        return false
    collected_fragment_ids.append(fragment_id)
    fragments_collected = collected_fragment_ids.size()
    inventory["Осколок памяти"] = fragments_collected
    if fragments_collected >= 3:
        quest_stage = 2
    state_changed.emit()
    save_game(saved_position)
    return true

func damage_player(amount: int) -> void:
    health = maxi(0, health - maxi(0, amount))
    if health <= 0:
        health = MAX_HEALTH
        knockout_pending = true
    state_changed.emit()

func get_quest_text() -> String:
    match quest_stage:
        0:
            return "Задание: поговорите с проводником"
        1:
            return "Задание: найдите осколки памяти (%d/3)" % fragments_collected
        2:
            return "Задание выполнено: осколки собраны"
        _:
            return "Нет активных заданий"

func save_game(player_position: Vector3) -> void:
    saved_position = player_position
    var data := {
        "version": 1,
        "quest_stage": quest_stage,
        "fragments_collected": fragments_collected,
        "collected_fragment_ids": collected_fragment_ids,
        "inventory": inventory,
        "health": health,
        "player_position": [player_position.x, player_position.y, player_position.z]
    }
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_warning("Не удалось открыть файл сохранения: %s" % FileAccess.get_open_error())
        return
    file.store_string(JSON.stringify(data, "\t"))

func load_game() -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        return false
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        push_warning("Не удалось прочитать сохранение.")
        return false
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        push_warning("Файл сохранения повреждён или имеет неверный формат.")
        return false
    var data: Dictionary = parsed
    if int(data.get("version", 0)) != 1:
        push_warning("Версия сохранения не поддерживается.")
        return false
    quest_stage = clampi(int(data.get("quest_stage", 0)), 0, 2)
    var loaded_ids: Array = data.get("collected_fragment_ids", [])
    collected_fragment_ids.clear()
    for fragment_id in loaded_ids:
        collected_fragment_ids.append(int(fragment_id))
    fragments_collected = clampi(collected_fragment_ids.size(), 0, 3)
    inventory = data.get("inventory", {})
    health = clampi(int(data.get("health", MAX_HEALTH)), 1, MAX_HEALTH)
    var position_data: Array = data.get("player_position", [0.0, 1.2, 5.0])
    if position_data.size() == 3:
        saved_position = Vector3(float(position_data[0]), float(position_data[1]), float(position_data[2]))
    state_changed.emit()
    return true

func reset_progress() -> void:
    quest_stage = 0
    fragments_collected = 0
    collected_fragment_ids.clear()
    inventory.clear()
    health = MAX_HEALTH
    knockout_pending = false
    saved_position = Vector3(0, 1.2, 5)
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
    state_changed.emit()
