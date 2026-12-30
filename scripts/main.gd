extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const GUIDE_SCRIPT = preload("res://scripts/guide_npc.gd")
const FRAGMENT_SCRIPT = preload("res://scripts/memory_fragment.gd")
const DIALOGUE_SCRIPT = preload("res://scripts/dialogue_ui.gd")
const HUD_SCRIPT = preload("res://scripts/hud.gd")
var player: CharacterBody3D

func _ready() -> void:
    _setup_input()
    _build_world()
    _spawn_player()
    _spawn_interface()
    GameState.state_changed.connect(_on_game_state_changed)

func _setup_input() -> void:
    _bind_key("move_forward", KEY_W)
    _bind_key("move_back", KEY_S)
    _bind_key("move_left", KEY_A)
    _bind_key("move_right", KEY_D)
    _bind_key("jump", KEY_SPACE)
    _bind_key("sprint", KEY_SHIFT)
    _bind_key("interact", KEY_E)
    _bind_key("save_game", KEY_F5)
    _bind_key("attack", KEY_F)

func _bind_key(action: StringName, key: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventKey.new()
    event.physical_keycode = key
    InputMap.action_add_event(action, event)

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.10, 0.20, 0.34)
    sky_material.sky_horizon_color = Color(0.68, 0.76, 0.82)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.ambient_light_energy = 0.65
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = environment
    add_child(world_env)
    var sun := DirectionalLight3D.new()
    sun.name = "Sun"
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    add_child(sun)
    _add_box("Ground", Vector3(0, -0.5, -12), Vector3(100, 1, 100), Color(0.18, 0.29, 0.20))
    _add_box("CentralPath", Vector3(0, 0.015, -13), Vector3(5, 0.05, 54), Color(0.43, 0.37, 0.28))
    _add_box("TownSquare", Vector3(0, 0.02, -8), Vector3(18, 0.06, 14), Color(0.48, 0.45, 0.38))
    _add_building("NorthHouse", Vector3(-10, 0, -14), Vector3(7, 5, 7), Color(0.65, 0.57, 0.43))
    _add_building("EastHouse", Vector3(10, 0, -18), Vector3(7, 5, 8), Color(0.53, 0.60, 0.64))
    _add_building("OldArchive", Vector3(0, 0, -34), Vector3(11, 7, 9), Color(0.36, 0.43, 0.48))
    for i in range(18):
        var side := -1.0 if i % 2 == 0 else 1.0
        var row := float(i / 2)
        _add_tree(Vector3(side * (15.0 + fmod(row, 2.0) * 2.0), 0, -25.0 + row * 5.0))
    _add_lamp(Vector3(-5, 0, -7))
    _add_lamp(Vector3(5, 0, -7))
    _add_lamp(Vector3(-4, 0, -19))
    _add_lamp(Vector3(4, 0, -19))
    _add_guide(Vector3(0, 0, -9))
    _add_fragment(Vector3(6, 0.8, -15), 0)
    _add_fragment(Vector3(-7, 0.8, -25), 1)
    _add_fragment(Vector3(3, 0.8, -38), 2)
    _add_enemy(Vector3(0, 0, -29))

func _add_box(node_name: String, position: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.name = node_name
    body.position = position
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.92
    mesh_instance.material_override = material
    body.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
    return body

func _add_building(node_name: String, position: Vector3, size: Vector3, color: Color) -> void:
    _add_box(node_name, position + Vector3(0, size.y * 0.5, 0), size, color)
    _add_box(node_name + "Roof", position + Vector3(0, size.y + 0.35, 0), Vector3(size.x + 1.0, 0.7, size.z + 1.0), Color(0.25, 0.29, 0.34))
    _add_box(node_name + "Door", position + Vector3(0, 1.1, size.z * 0.5 + 0.04), Vector3(1.3, 2.2, 0.12), Color(0.20, 0.14, 0.10))

func _add_tree(position: Vector3) -> void:
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.22
    trunk_mesh.bottom_radius = 0.32
    trunk_mesh.height = 2.4
    trunk.mesh = trunk_mesh
    trunk.position = position + Vector3(0, 1.2, 0)
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color(0.25, 0.16, 0.10)
    trunk.material_override = bark
    add_child(trunk)
    var crown := MeshInstance3D.new()
    var crown_mesh := SphereMesh.new()
    crown_mesh.radius = 1.35
    crown_mesh.height = 2.7
    crown.mesh = crown_mesh
    crown.position = position + Vector3(0, 3.0, 0)
    var leaves := StandardMaterial3D.new()
    leaves.albedo_color = Color(0.12, 0.29, 0.19)
    crown.material_override = leaves
    add_child(crown)

func _add_lamp(position: Vector3) -> void:
    var pole := MeshInstance3D.new()
    var pole_mesh := CylinderMesh.new()
    pole_mesh.top_radius = 0.07
    pole_mesh.bottom_radius = 0.10
    pole_mesh.height = 3.0
    pole.mesh = pole_mesh
    pole.position = position + Vector3(0, 1.5, 0)
    var metal := StandardMaterial3D.new()
    metal.albedo_color = Color(0.12, 0.16, 0.20)
    pole.material_override = metal
    add_child(pole)
    var glow := MeshInstance3D.new()
    var glow_mesh := SphereMesh.new()
    glow_mesh.radius = 0.25
    glow_mesh.height = 0.5
    glow.mesh = glow_mesh
    glow.position = position + Vector3(0, 3.05, 0)
    var light_material := StandardMaterial3D.new()
    light_material.albedo_color = Color(1.0, 0.78, 0.40)
    light_material.emission_enabled = true
    light_material.emission = Color(1.0, 0.55, 0.20)
    light_material.emission_energy_multiplier = 1.8
    glow.material_override = light_material
    add_child(glow)

func _add_guide(position: Vector3) -> void:
    var guide := StaticBody3D.new()
    guide.name = "FirstGuide"
    guide.position = position
    guide.set_script(GUIDE_SCRIPT)
    guide.add_to_group("interactable")
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    body.mesh = capsule
    body.position.y = 0.9
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.72, 0.78, 0.84)
    body.material_override = material
    guide.add_child(body)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    guide.add_child(collision)
    var marker := MeshInstance3D.new()
    var marker_mesh := SphereMesh.new()
    marker_mesh.radius = 0.13
    marker_mesh.height = 0.26
    marker.mesh = marker_mesh
    marker.position = Vector3(0, 2.15, 0)
    var marker_material := StandardMaterial3D.new()
    marker_material.albedo_color = Color(0.95, 0.78, 0.25)
    marker_material.emission_enabled = true
    marker_material.emission = Color(0.9, 0.55, 0.08)
    marker.material_override = marker_material
    guide.add_child(marker)
    add_child(guide)

func _add_fragment(position: Vector3, fragment_id: int) -> void:
    var fragment := StaticBody3D.new()
    fragment.name = "MemoryFragment_%d" % fragment_id
    fragment.position = position
    fragment.set_script(FRAGMENT_SCRIPT)
    fragment.fragment_id = fragment_id
    fragment.add_to_group("interactable")
    var mesh_instance := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.38
    mesh.height = 0.76
    mesh_instance.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.28, 0.85, 1.0)
    material.emission_enabled = true
    material.emission = Color(0.08, 0.55, 1.0)
    material.emission_energy_multiplier = 2.2
    mesh_instance.material_override = material
    fragment.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 1.0
    collision.shape = shape
    fragment.add_child(collision)
    add_child(fragment)

func _add_enemy(position: Vector3) -> void:
    var enemy := CharacterBody3D.new()
    enemy.name = "ArchiveSentinel"
    enemy.position = position
    enemy.set_script(preload("res://scripts/enemy.gd"))
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.48
    shape.height = 1.9
    collision.shape = shape
    enemy.add_child(collision)
    var visual := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.48
    mesh.height = 1.9
    visual.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.55, 0.16, 0.19)
    material.emission_enabled = true
    material.emission = Color(0.20, 0.015, 0.02)
    visual.material_override = material
    enemy.add_child(visual)
    add_child(enemy)

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = GameState.saved_position
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.8
    collision.shape = capsule
    player.add_child(collision)
    var visual := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.38
    mesh.height = 1.8
    visual.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.20, 0.48, 0.78)
    visual.material_override = material
    player.add_child(visual)
    var camera_pivot := Node3D.new()
    camera_pivot.name = "CameraPivot"
    camera_pivot.position.y = 0.55
    player.add_child(camera_pivot)
    var camera := Camera3D.new()
    camera.name = "Camera3D"
    camera.position = Vector3(0, 1.0, 4.5)
    camera.rotation.x = deg_to_rad(-8)
    camera.current = true
    camera_pivot.add_child(camera)
    add_child(player)

func _spawn_interface() -> void:
    var dialogue := DIALOGUE_SCRIPT.new()
    dialogue.dialogue_finished.connect(_on_dialogue_finished)
    add_child(dialogue)
    var hud := HUD_SCRIPT.new()
    hud.name = "HUD"
    add_child(hud)

func _on_dialogue_finished(context: String, choice_index: int) -> void:
    if context == "guide" and GameState.quest_stage == 0 and choice_index == 0:
        GameState.start_first_quest()
        var hud := get_node_or_null("HUD")
        if hud:
            hud.show_toast("Новое задание: три осколка памяти")
    elif context == "fragment":
        var hud := get_node_or_null("HUD")
        if hud:
            hud.show_toast("Осколок памяти добавлен")

func _on_game_state_changed() -> void:
    if player:
        GameState.saved_position = player.global_position

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and player:
        GameState.save_game(player.global_position)
