extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

func _ready() -> void:
    _setup_input()
    _build_world()
    _spawn_player()
    _build_hud()

func _setup_input() -> void:
    _bind_key("move_forward", KEY_W)
    _bind_key("move_back", KEY_S)
    _bind_key("move_left", KEY_A)
    _bind_key("move_right", KEY_D)
    _bind_key("jump", KEY_SPACE)
    _bind_key("sprint", KEY_SHIFT)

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
    sky_material.sky_top_color = Color(0.12, 0.25, 0.42)
    sky_material.sky_horizon_color = Color(0.65, 0.72, 0.78)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = environment
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    add_child(sun)

    _add_box("Ground", Vector3(0, -0.5, 0), Vector3(80, 1, 80), Color(0.19, 0.31, 0.20))
    _add_box("CentralPath", Vector3(0, 0.015, -8), Vector3(5, 0.05, 42), Color(0.42, 0.37, 0.29))

    for i in range(12):
        var x := -13.0 if i % 2 == 0 else 13.0
        var z := -20.0 + float(i) * 4.0
        _add_tree(Vector3(x, 0, z))

    _add_npc(Vector3(0, 0, -9))

func _add_box(node_name: String, position: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = node_name
    body.position = position
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 1.0
    mesh_instance.material_override = material
    body.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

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

func _add_npc(position: Vector3) -> void:
    var npc := Node3D.new()
    npc.name = "FirstGuide"
    npc.position = position
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    body.mesh = capsule
    body.position.y = 0.9
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.72, 0.78, 0.84)
    body.material_override = material
    npc.add_child(body)

    var marker := MeshInstance3D.new()
    var marker_mesh := SphereMesh.new()
    marker_mesh.radius = 0.12
    marker_mesh.height = 0.24
    marker.mesh = marker_mesh
    marker.position = Vector3(0, 2.1, 0)
    var marker_material := StandardMaterial3D.new()
    marker_material.albedo_color = Color(0.95, 0.78, 0.25)
    marker.material_override = marker_material
    npc.add_child(marker)
    add_child(npc)

func _spawn_player() -> void:
    var player := CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 1.2, 5)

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

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    var label := Label.new()
    label.text = "NEXUS: IDEAL WORLD   |   WASD: движение   SHIFT: бег   SPACE: прыжок   ESC: курсор"
    label.position = Vector2(18, 18)
    label.add_theme_font_size_override("font_size", 16)
    label.add_theme_color_override("font_color", Color(0.92, 0.95, 1.0))
    layer.add_child(label)
    add_child(layer)
