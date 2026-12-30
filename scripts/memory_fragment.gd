extends StaticBody3D

@export var fragment_id: int = 0
var collected := false

func _ready() -> void:
    if GameState.collected_fragment_ids.has(fragment_id):
        queue_free()

func interact(_player: Node) -> void:
    if collected:
        return
    if GameState.quest_stage == 0:
        var dialogue_ui := get_tree().get_first_node_in_group("dialogue_ui")
        if dialogue_ui:
            dialogue_ui.start_dialogue("Осколок памяти", ["Кристалл тихо вибрирует. Проводник, возможно, знает, что с ним делать."], [], "fragment_locked")
        return
    if GameState.collect_fragment(fragment_id):
        collected = true
        var dialogue_ui := get_tree().get_first_node_in_group("dialogue_ui")
        if dialogue_ui:
            dialogue_ui.start_dialogue("Осколок памяти", ["Осколок рассыпается на светящиеся частицы и исчезает. Собрано: %d/3." % GameState.fragments_collected], [], "fragment")
        queue_free()
