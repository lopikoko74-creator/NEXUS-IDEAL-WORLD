extends CharacterBody3D

@export var max_health: int = 60
@export var move_speed: float = 2.4
@export var attack_range: float = 1.7
@export var attack_damage: int = 12
@export var attack_interval: float = 1.35

var health: int
var attack_timer := 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var target: Node3D

func _ready() -> void:
    health = max_health
    add_to_group("enemy")

func _physics_process(delta: float) -> void:
    if target == null or not is_instance_valid(target):
        target = get_tree().get_first_node_in_group("player") as Node3D
    if target == null:
        return
    if not is_on_floor():
        velocity.y -= gravity * delta
    var offset := target.global_position - global_position
    var distance := offset.length()
    if distance > attack_range:
        var direction := Vector3(offset.x, 0, offset.z).normalized()
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
        if direction.length() > 0.1:
            look_at(global_position + direction, Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
        attack_timer -= delta
        if attack_timer <= 0.0:
            GameState.damage_player(attack_damage)
            attack_timer = attack_interval
            var hud := get_tree().get_first_node_in_group("hud")
            if hud:
                hud.show_toast("Противник атаковал: -%d HP" % attack_damage)
    move_and_slide()

func take_damage(amount: int) -> void:
    health -= maxi(0, amount)
    if health <= 0:
        var hud := get_tree().get_first_node_in_group("hud")
        if hud:
            hud.show_toast("Противник повержен")
        queue_free()
