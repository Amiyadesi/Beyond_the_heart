extends Npc
class_name BlackPlayer


@onready var gpu_particles_2d: GPUParticles2D = $Body/GPUParticles2D
@onready var gpu_particles_2d_2: GPUParticles2D = $Body/GPUParticles2D2
@onready var point_light_2d: PointLight2D = $Body/PointLight2D


func red_temp() -> void:
	animated_sprite_2d.modulate = Color.WHITE
	gpu_particles_2d.emitting = true
	gpu_particles_2d.emitting = true
	point_light_2d.visible = true

func change_animate(ani_name:String) -> void:
	if ani_name == "change_idle":
		animated_sprite_2d.position.y -= 20
