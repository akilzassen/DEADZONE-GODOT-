extends CharacterBody3D

var health = 100
var speed = 2.0
var damage = 10
var attack_timer = 0.0
var gravity = 9.8
var player: Node3D

func _ready():
    add_to_group("zombies")
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.28, 0.38, 0.25)
    mat.roughness = 1.0
    $Body.material_override = mat

func _physics_process(delta):
    if health <= 0:
        queue_free()
        return

    if not is_on_floor():
        velocity.y -= gravity * delta

    if not is_instance_valid(player):
        player = get_tree().get_first_node_in_group("player")
        return

    var distance = global_position.distance_to(player.global_position)

    if distance > 1.5:
        var direction = global_position.direction_to(player.global_position)
        direction.y = 0
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        if direction.length() > 0.01:
            look_at(global_position + direction, Vector3.UP)
    else:
        velocity.x = 0
        velocity.z = 0
        attack_timer -= delta
        if attack_timer <= 0:
            player.take_damage(damage)
            attack_timer = 1.5

    move_and_slide()

func take_damage(amount):
    health -= amount
