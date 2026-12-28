extends CharacterBody3D

const WALK_SPEED = 4.0
const RUN_SPEED = 7.0
const JUMP_SPEED = 4.5

var gravity = 9.8
var health = 100
var attack_range = 3.0

@onready var camera_pivot = $CameraPivot

func _ready():
    add_to_group("player")
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

    InputMap.add_action("run")
    var run_key = InputEventKey.new()
    run_key.physical_keycode = KEY_SHIFT
    InputMap.action_add_event("run", run_key)

    InputMap.add_action("jump")
    var jump_key = InputEventKey.new()
    jump_key.physical_keycode = KEY_SPACE
    InputMap.action_add_event("jump", jump_key)

func _unhandled_input(event):
    if event is InputEventMouseMotion:
        rotate_y(-event.relative.x * 0.003)
        camera_pivot.rotate_x(-event.relative.y * 0.003)
        camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -0.8, 0.4)

    if event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_LEFT:
            attack()

func _physics_process(delta):
    if not is_on_floor():
        velocity.y -= gravity * delta

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_SPEED

    var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    var speed = RUN_SPEED if Input.is_action_pressed("run") else WALK_SPEED

    if direction:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
    else:
        velocity.x = move_toward(velocity.x, 0, WALK_SPEED)
        velocity.z = move_toward(velocity.z, 0, WALK_SPEED)

    move_and_slide()

func attack():
    var closest = null
    var closest_distance = attack_range

    for zombie in get_tree().get_nodes_in_group("zombies"):
        var distance = global_position.distance_to(zombie.global_position)
        if distance < closest_distance:
            closest = zombie
            closest_distance = distance

    if closest:
        closest.take_damage(50)

func take_damage(amount):
    health = max(health - amount, 0)
    if health <= 0:
        print("YOU DIED")
