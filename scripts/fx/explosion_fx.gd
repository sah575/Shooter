class_name ExplosionFx
## Explosion sound + particles. Everything it creates frees itself, so nothing
## depends on the exploding node still existing (it is usually freed right away).

const PARTICLE_TEXTURE := preload("res://assets/guns/bullet.png")


static func spawn(
	parent: Node,
	pos: Vector2,
	stream: AudioStream,
	amount: int = 48,
	lifetime: float = 0.5,
	speed_min: float = 140.0,
	speed_max: float = 260.0
) -> void:
	if parent == null:
		return
	if stream:
		var sfx := AudioStreamPlayer2D.new()
		sfx.stream = stream
		sfx.global_position = pos
		sfx.finished.connect(sfx.queue_free)
		parent.add_child(sfx)
		sfx.play()

	var particles := GPUParticles2D.new()
	particles.one_shot = true
	particles.amount = amount
	particles.lifetime = lifetime
	particles.explosiveness = 1.0
	particles.global_position = pos
	particles.texture = PARTICLE_TEXTURE
	var mat := ParticleProcessMaterial.new()
	mat.direction = Vector3(1, 0, 0)
	mat.spread = 180.0
	mat.initial_velocity_min = speed_min
	mat.initial_velocity_max = speed_max
	mat.damping_min = 45.0
	mat.damping_max = 120.0
	mat.gravity = Vector3(0, 800, 0)
	particles.process_material = mat
	parent.add_child(particles)
	particles.emitting = true
	# The timer's callback belongs to the particles node, not the exploding one,
	# so it still fires after the bomb/mine has been freed.
	parent.get_tree().create_timer(lifetime + 0.3).timeout.connect(particles.queue_free)
