extends Node3D

enum Faction { VELO, BRASA, FORJA }

var current_faction = Faction.VELO
var placeholder_mesh: MeshInstance3D
var particles: GPUParticles3D
var unshaded_material: StandardMaterial3D

func _ready():
    # Find the PlayerModel node
    var player_model = get_parent().get_node("PlayerModel")
    if not player_model:
        return

    # Create the unshaded material
    unshaded_material = StandardMaterial3D.new()
    unshaded_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    unshaded_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    unshaded_material.albedo_color = Color(0, 1, 1, 0.7) # Default to Cyan

    # Hide the original skeleton completely by adding a simpler placeholder
    # Alternatively, we could replace the material of the existing mesh,
    # but the instructions say "sustituye (o envuelve) el modelo actual por un MeshInstance3D"

    placeholder_mesh = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    capsule.radius = 0.5
    capsule.height = 1.8
    placeholder_mesh.mesh = capsule
    placeholder_mesh.material_override = unshaded_material

    # Position it nicely
    placeholder_mesh.position = Vector3(0, 0.9, 0)

    get_parent().add_child(placeholder_mesh)

    # Now create GPUParticles3D
    particles = GPUParticles3D.new()
    particles.position = Vector3(0, 1.0, 0)

    var particle_material = ParticleProcessMaterial.new()
    particle_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
    particle_material.emission_sphere_radius = 0.6
    particle_material.gravity = Vector3(0, 2.0, 0)
    particle_material.direction = Vector3(0, 1, 0)

    particles.process_material = particle_material

    var draw_pass = QuadMesh.new()
    draw_pass.size = Vector2(0.1, 0.1)

    var draw_mat = StandardMaterial3D.new()
    draw_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    draw_mat.albedo_color = Color(0, 1, 1, 1)
    draw_pass.material = draw_mat

    particles.draw_pass_1 = draw_pass
    particles.amount = 30
    particles.lifetime = 1.0

    get_parent().add_child(particles)

    _update_visuals()

func _process(delta):
    if Input.is_key_pressed(KEY_1):
        set_faction(Faction.VELO)
    elif Input.is_key_pressed(KEY_2):
        set_faction(Faction.BRASA)
    elif Input.is_key_pressed(KEY_3):
        set_faction(Faction.FORJA)

func set_faction(faction: int):
    if current_faction == faction:
        return
    current_faction = faction
    _update_visuals()

func _update_visuals():
    if not unshaded_material or not particles:
        return

    var target_color: Color

    match current_faction:
        Faction.VELO:
            target_color = Color(0, 1, 1, 0.7) # Cyan luminoso
        Faction.BRASA:
            target_color = Color(1, 0.5, 0, 0.7) # Naranja/rojo
        Faction.FORJA:
            target_color = Color(1, 0.75, 0, 0.7) # Dorado/ámbar

    unshaded_material.albedo_color = target_color

    var particle_mat = particles.draw_pass_1.material as StandardMaterial3D
    if particle_mat:
        particle_mat.albedo_color = Color(target_color.r, target_color.g, target_color.b, 1.0)
