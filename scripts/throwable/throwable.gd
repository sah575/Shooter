extends RigidBody2D
class_name  Throwable

var is_usable: bool = true
var held_by: int = -1
@export var pickup_layer_bit: int = 1 # which collision layer marks this as pickable
@export var knockback_horizontal: float = 220.0
@export var knockback_vertical: float = -260.0
@export var explosion_push_impulse: float = 180.0
@onready var explosion_area: Area2D = $ExplosionArea
var explosion_sfx_stream = preload("res://sounds/bomb_explotion.mp3")

@rpc("authority","reliable","call_local")
func rpc_show_at_position(pos: Vector2) -> void:
	freeze = true
	global_position = pos
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	freeze = false
	sleeping = false
	show()
	visible = true
	for child in get_children():
		if child is CanvasItem:
			child.visible = true

@rpc("authority","reliable","call_local")
func rpc_throw_from(pos: Vector2, impulse: Vector2, torque: float) -> void:
	global_position = pos
	freeze = false
	sleeping = false
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	gravity_scale = 0.3
	show()
	visible = true
	for child in get_children():
		if child is CanvasItem:
			child.visible = true
	apply_impulse(impulse)
	apply_torque_impulse(torque)
	# Schedule auto-destroy on server to avoid repeated throws triggering multiple timers
	if multiplayer.is_server():
		call_deferred("_schedule_auto_destroy")

func _schedule_auto_destroy() -> void:
	await get_tree().create_timer(2.0).timeout
	if is_instance_valid(self):
		rpc("rpc_destroy")

@rpc("authority","reliable","call_local")
func rpc_hide() -> void:
	freeze = true
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	visible = false
	hide()
	for child in get_children():
		if child is CanvasItem:
			child.visible = false

@rpc("authority","reliable","call_local")
func rpc_destroy() -> void:
	_play_explosion_sfx()
	_spawn_explosion_particles()
	if multiplayer.is_server():
		_do_explosion_damage()
	queue_free()

@rpc("authority","reliable","call_local")
func rpc_mark_used() -> void:
	is_usable = false
	set_pickup_enabled(false)
	held_by = -1

func set_pickup_enabled(enabled: bool) -> void:
	# Disable the collision layer bit used by pickup detection
	if pickup_layer_bit > 0:
		set_collision_layer_value(pickup_layer_bit, enabled)

@rpc("authority","reliable","call_local")
func rpc_reserve_for(holder_id: int) -> void:
	held_by = holder_id
	is_usable = false
	set_pickup_enabled(false)

func _do_explosion_damage() -> void:
	if !explosion_area: return
	var bodies := explosion_area.get_overlapping_bodies()
	for b in bodies:
		if b is Player:
			# Apply lighter knockback than mine, plus damage
			_apply_knockback(b as Player)
			b.get_damage(20) # Player reduces 1 per call; apply 20 times
			
		elif b is Covered:
			# Push covered outward and apply damage (covered applies damage itself)
			var dir := (b.global_position - global_position).normalized()
			if b.has_method("apply_bullet_impact"):
				b.apply_bullet_impact(dir, explosion_push_impulse)
			else:
				if b is RigidBody2D:
					(b as RigidBody2D).apply_impulse(dir * explosion_push_impulse)
				if b.has_method("get_damage"):
					b.get_damage()

func _apply_knockback(player: Player) -> void:
	var approach_sign := 0.0
	if abs(player.velocity.x) > 10.0:
		approach_sign = -signf(player.velocity.x)
	else:
		approach_sign = (-1.0 if player.facing_right else 1.0)
	var impulse := Vector2(knockback_horizontal * approach_sign, knockback_vertical)
	player.velocity += impulse

func _play_explosion_sfx() -> void:
	if explosion_sfx_stream == null: return
	var p := AudioStreamPlayer2D.new()
	p.stream = explosion_sfx_stream
	p.global_position = global_position
	var root := get_tree().current_scene
	if root:
		root.add_child(p)
		p.play()
		if p.has_signal("finished"):
			p.finished.connect(p.queue_free)

func _spawn_explosion_particles() -> void:
	var particles := GPUParticles2D.new()
	particles.one_shot = true
	particles.amount = 64
	particles.lifetime = 0.6
	particles.explosiveness = 1.0
	particles.global_position = global_position
	var mat := ParticleProcessMaterial.new()
	mat.direction = Vector3(1, 0, 0)
	mat.spread = 180.0
	mat.initial_velocity_min = 150.0
	mat.initial_velocity_max = 300.0
	mat.damping_min = 50.0
	mat.damping_max = 120.0
	mat.gravity = Vector3(0, 800, 0)
	particles.process_material = mat
	var tex := preload("res://assets/guns/bullet.png")
	if tex:
		particles.texture = tex
	var root := get_tree().current_scene
	if root:
		root.add_child(particles)
		particles.emitting = true
		await get_tree().create_timer(particles.lifetime + 0.3).timeout
		if is_instance_valid(particles):
			particles.queue_free()
