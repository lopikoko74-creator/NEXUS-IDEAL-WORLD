extends StaticBody3D

func interact(_player: Node) -> void:
    var dialogue_ui := get_tree().get_first_node_in_group("dialogue_ui")
    if dialogue_ui == null:
        return
    if GameState.quest_stage == 0:
        dialogue_ui.start_dialogue(
            "Проводник",
            [
                "Ты наконец проснулся. Добро пожаловать в город, где всё выглядит слишком правильным.",
                "За старой дорогой разбросаны три осколка памяти. Говорят, они хранят то, что этот мир пытается стереть.",
                "Принеси их мне. И не верь первому впечатлению об этом месте."
            ],
            ["Я найду осколки", "Сначала осмотрюсь"],
            "guide"
        )
    elif GameState.quest_stage == 1:
        dialogue_ui.start_dialogue(
            "Проводник",
            ["Осколки всё ещё где-то вокруг. Собери три штуки и возвращайся. Сейчас у тебя: %d из 3." % GameState.fragments_collected],
            ["Понятно"],
            "guide"
        )
    else:
        dialogue_ui.start_dialogue(
            "Проводник",
            ["Ты собрал все три осколка. Теперь у нас есть первая зацепка. Но то, что скрывается за идеальным фасадом города, гораздо опаснее."],
            [],
            "guide"
        )
