extends Node3D

const PLAYER = preload("res://scenes/player.tscn")
const ZOMBIE = preload("res://scenes/zombie.tscn")

var player
var health_label: Label

func _ready():
    randomize()
    create_environment()
    create_ground()
    create_buildings()
    spawn_player()
    spawn_zombies()
    create_hud()

func create_environment():
    var env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC

    var world = WorldEnvironment.new()
    world.environment = env
    add_child(world)

    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-45, -30, 0)
    sun.shadow_enabled = true
    sun.light_energy = 1.2
    add_child(sun)

func create_ground():
    var ground = StaticBody3D.new()
    ground.name = "Ground"
    add_child(ground)

    var mesh = MeshInstance3D.new()
    var plane = PlaneMesh.new()
    plane.size = Vector2(100, 100)
    mesh.mesh = plane

    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.16, 0.20, 0.14)
    mat.roughness = 1.0
    mesh.material_override = mat
    ground.add_child(mesh)

    var collision = CollisionShape3D.new()
    var shape = BoxShape3D.new()
    shape.size = Vector3(100, 1, 100)
    collision.shape = shape
    collision.position.y = -0.5
    ground.add_child(collision)

func create_buildings():
    for i in range(18):
        var body = StaticBody3D.new()
        var mesh = MeshInstance3D.new()
        var box = BoxMesh.new()
        box.size = Vector3(randf_range(5, 9), randf_range(4, 8), randf_range(5, 9))
        mesh.mesh = box

        var mat = StandardMaterial3D.new()
        mat.albedo_color = Color(0.20, 0.21, 0.19)
        mat.roughness = 1.0
        mesh.material_override = mat
        mesh.position.y = box.size.y / 2
        body.add_child(mesh)

        var collision = CollisionShape3D.new()
        var shape = BoxShape3D.new()
        shape.size = box.size
        collision.shape = shape
        collision.position.y = box.size.y / 2
        body.add_child(collision)

        body.position = Vector3(randf_range(-40, 40), 0, randf_range(-40, 40))
        add_child(body)

func spawn_player():
    player = PLAYER.instantiate()
    player.position = Vector3(0, 1, 0)
    add_child(player)

func spawn_zombies():
    for i in range(8):
        var zombie = ZOMBIE.instantiate()
        zombie.position = Vector3(randf_range(-30, 30), 1, randf_range(-30, 30))
        add_child(zombie)

func create_hud():
    var canvas = CanvasLayer.new()
    add_child(canvas)

    health_label = Label.new()
    health_label.position = Vector2(25, 25)
    health_label.add_theme_font_size_override("font_size", 26)
    canvas.add_child(health_label)
    update_hud()

func update_hud():
    if is_instance_valid(player) and is_instance_valid(health_label):
        health_label.text = "DEADZONE  |  HEALTH: " + str(player.health)
