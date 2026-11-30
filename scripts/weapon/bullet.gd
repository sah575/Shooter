extends Node2D

@export var speed: float = 500.0
@export var lifetime: float = 2.0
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
	_prev = global_position
	
	shooter = get_tree().current_scene.get_node("SpawnManager").get_node_or_null(str(shooter_id))

func _process(delta: float) -> void:
	if !multiplayer.is_server(): return
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _physics_process(delta: float) -> void:
	if !visible: return # already hit; the server frees it
	var space := get_world_2d().direct_space_state
	var start := _prev
	var end := start + direction * speed * delta

	var exclude: Array[RID] = []
	if is_instance_valid(shooter):
		exclude.append(shooter.get_rid())
	var passed := []
	var hit := Ballistics.cast(space, start, end, exclude, passed)
	if multiplayer.is_server():
		Ballistics.push_pickups(passed, direction, 50.0)
	if hit:
		global_position = hit.position
		if multiplayer.is_server():
			Ballistics.apply_hit(hit["collider"], damage, direction, hit_impulse)
			queue_free()
		visible = false
		return
	global_position = end
	_prev = global_position
