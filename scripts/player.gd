extends CharacterBody3D

@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var interaction_distance: float = 4.5
@export var attack_distance: float = 3.2
@export var attack_damage: int = 25
@export var attack_cooldown_time: float = 0.55
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pitch: float = deg_to_rad(-8.0)
var attack_cooldown := 0.0
@onready var camera: Camera3D = $CameraPivot/Camera3D

func _ready() -> void:
    add_to_group("player")
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        camera_pitch = clamp(camera_pitch - event.relative.y * mouse_sensitivity, deg_to_rad(-70), deg_to_rad(35))
        camera.rotation.x = camera_pitch

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    if GameState.knockout_pending:
        global_position = GameState.saved_position
        velocity = Vector3.ZERO
        GameState.knockout_pending = false
        var hud := get_tree().get_first_node_in_group("hud")
        if hud:
            hud.show_toast("Вы потеряли сознание и вернулись в безопасное место")
    var dialogue_ui := get_tree().get_first_node_in_group("dialogue_ui")
    if dialogue_ui and dialogue_ui.visible:
        velocity = Vector3.ZERO
        return

    if not is_on_floor():
        velocity.y -= gravity * delta
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity
    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
    var acceleration := 24.0 if is_on_floor() else 9.0
    if direction.length() > 0.0:
        velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
    move_and_slide()

    if Input.is_action_just_pressed("interact"):
        _try_interact()
    if Input.is_action_just_pressed("attack"):
        _try_attack()
    if Input.is_action_just_pressed("save_game"):
        GameState.save_game(global_position)

func _try_interact() -> void:
    var origin := camera.global_position
    var target := origin + (-camera.global_transform.basis.z * interaction_distance)
    var query := PhysicsRayQueryParameters3D.create(origin, target)
    query.exclude = [get_rid()]
    var result := get_world_3d().direct_space_state.intersect_ray(query)
    if result.is_empty():
        return
    var collider := result.get("collider") as Node
    if collider and collider.is_in_group("interactable") and collider.has_method("interact"):
        collider.interact(self)

func _try_attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = attack_cooldown_time
    var result := _raycast(attack_distance)
    if result.is_empty():
        return
    var collider := result.get("collider") as Node
    if collider and collider.is_in_group("enemy") and collider.has_method("take_damage"):
        collider.take_damage(attack_damage)
        var hud := get_tree().get_first_node_in_group("hud")
        if hud:
            hud.show_toast("Удар нанесён: %d урона" % attack_damage)

func _raycast(distance: float) -> Dictionary:
    var origin := camera.global_position
    var target := origin + (-camera.global_transform.basis.z * distance)
    var query := PhysicsRayQueryParameters3D.create(origin, target)
    query.exclude = [get_rid()]
    return get_world_3d().direct_space_state.intersect_ray(query)
