extends Node2D

@export var speed: float = 500.0
@export var lifetime: float = 2.0
@export var collision_mask: int = -1
@export var hit_impulse: float = 20.0 

var direction: Vector2 = Vector2.RIGHT
var _prev: Vector2
var shooter: Player
var shooter_id : int
var damage: int = 10

func setup(dir: Vector2, spd: float, life: float, s_id: int, dmg: int) -> void:
	damage = dmg
	direction = dir.normalized()
	speed = spd
	lifetime = life
	rotation = dir.angle()
	shooter_id = s_id
	
func _ready() -> void:
	collision_mask &= ~(1 << 4)
	_prev = global_position
	
	shooter = get_tree().current_scene.get_node("SpawnManager").get_node_or_null(str(shooter_id))

func _process(delta: float) -> void:
	if !multiplayer.is_server(): return
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _physics_process(delta: float) -> void:
	var space := get_world_2d().direct_space_state
	var start := _prev
	var end := start + direction * speed * delta

	var params := PhysicsRayQueryParameters2D.create(start, end)
	params.collision_mask = collision_mask
	params.collide_with_bodies = true
	params.collide_with_areas = true
	if shooter:
		params.exclude = [self, shooter]
	else:
		params.exclude = [self]
	params.hit_from_inside = true

	var hit := space.intersect_ray(params)
	if hit:
		global_position = hit.position
		if multiplayer.is_server():
			var collider = hit["collider"]
			if collider is Player:
				collider.get_damage(damage)
			if collider is Covered:
				collider.apply_bullet_impact(direction, hit_impulse)
			if collider is Turret:
				collider.get_damage()
			if collider is PickableGun:
				collider.apply_impulse(direction * 50)
			elif collider is Area2D and collider.get_parent() is Turret:
				(collider.get_parent() as Turret).get_damage()
			queue_free()
		visible = false
	global_position = end
	_prev = global_position
