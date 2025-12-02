extends Node2D

@onready var area: Area2D = $Area2D

@export var horizontal_knockback: float = 320.0
@export var vertical_knockback: float = -360.0
@export var kill_instantly: bool = true
@export var damage: int = 10
@export var debug_mine: bool = false

const MINE_SFX_PATH := "res://sounds/mine_exp.mp3"
const FALLBACK_SFX_PATH := "res://sounds/bomb_explotion.mp3"

var _triggered: bool = false

func _ready() -> void:
	if area:
		area.monitoring = true
		area.collision_mask = -1
		area.body_entered.connect(_on_area_body_entered)
		if debug_mine:
			print("[Mine] ready. mask=", area.collision_mask, " monitoring=", area.monitoring)

func _on_area_body_entered(body: Node) -> void:
	if _triggered: return
	if !multiplayer.is_server(): return
	if body is Player:
		_triggered = true
		_apply_knockback(body as Player)
		body.get_damage(10)
		rpc("explode")

func _apply_knockback(player: Player) -> void:
	var approach_sign := 0.0
	if abs(player.velocity.x) > 10.0:
		approach_sign = -signf(player.velocity.x)
	else:
		approach_sign = (-1.0 if player.facing_right else 1.0)
	var impulse := Vector2(horizontal_knockback * approach_sign, vertical_knockback)
	player.velocity += impulse

func _apply_damage(player: Player) -> void:
	if kill_instantly:
		player.health = 0
	else:
		player.health = max(0, player.health - damage)

@rpc("authority", "reliable", "call_local")
func explode() -> void:
	_play_explosion_sfx()
	_spawn_explosion_particles()
	queue_free()

func _play_explosion_sfx() -> void:
	var stream: AudioStream = null
	if ResourceLoader.exists(MINE_SFX_PATH):
		stream = load(MINE_SFX_PATH)
	elif ResourceLoader.exists(FALLBACK_SFX_PATH):
		stream = load(FALLBACK_SFX_PATH)
	if stream == null: return
	var p := AudioStreamPlayer2D.new()
	p.stream = stream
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
	particles.amount = 48
	particles.lifetime = 0.5
	particles.explosiveness = 1.0
	particles.global_position = global_position
	var mat := ParticleProcessMaterial.new()
	mat.direction = Vector3(1, 0, 0)
	mat.spread = 180.0
	mat.initial_velocity_min = 140.0
	mat.initial_velocity_max = 260.0
	mat.damping_min = 45.0
	mat.damping_max = 110.0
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
