extends MultiplayerSpawner
class_name Spawner

@onready var player_spawn_poses: Node2D = $"../player_spawn_poses"
@onready var gun_spawn_poses: Node2D = $"../gun_spawn_poses"

@export var Player_Scence: Array[PackedScene]
@export var Camera_Scence: PackedScene
@export var Gun_Scence: Array[PackedScene]
@export var Bullet_Scence: PackedScene
@export var Shell_Scence: PackedScene

var match_manager: MatchManager


var spawn_poses: Array[Vector2]
var g_spawn_poses: Array[Vector2]
var players: Array[Player]
var cams: Array[PlayerCam]
var guns: Array[PickableGun]
signal player_spawned(id: int)

func _ready() -> void:
	spawn_function = Callable(self, "spawn_router")
	if !multiplayer.is_server(): return
	match_manager = get_parent()
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	match_manager.round_begin.connect(spawn_all)
	for i in player_spawn_poses.get_children():
		spawn_poses.push_back(i.global_position)
	for i in gun_spawn_poses.get_children():
		g_spawn_poses.push_back(i.global_position)
	
func spawn_all() -> void:
	var c_spawn: Array = spawn_poses.duplicate()
	c_spawn.shuffle()
	destroy_all()
	await get_tree().create_timer(1).timeout
	var p = spawn_player(multiplayer.get_unique_id(), 0)
	p.position = c_spawn.pop_back()
	player_spawned.emit(multiplayer.get_unique_id())
	spawn_cam(multiplayer.get_unique_id())
	
	for i in g_spawn_poses:
		spawn_gun(i)
	
	var c:= 1
	for i in multiplayer.get_peers():
		p = spawn_player(i, c)
		p.position = c_spawn.pop_back()
		spawn_cam(i)
		c += 1

func spawn_player(id: int, index: int) -> Player:
	var player: Player = Player_Scence[index].instantiate()
	player.name = str(id)
	player.controller_peer_id = id
	get_node(spawn_path).add_child(player)
	players.push_back(player)
	return player
	
func spawn_cam(id: int) -> PlayerCam:
	var cam: Camera2D = Camera_Scence.instantiate()
	cam.name = str(id) + "_c"
	get_node(spawn_path).add_child(cam)
	cams.push_back(cam)
	return cam

func spawn_gun(pos: Vector2) -> PickableGun:
	var gun : PickableGun = Gun_Scence[randi() % Gun_Scence.size()].instantiate()
	gun.position = pos
	gun.freeze = false
	gun.sleeping = false
	gun.lock_rotation = false
	get_node(spawn_path).add_child(gun, true)
	guns.push_back(gun)
	return gun

func spawn_bullet(data) -> Node:
	var b = Bullet_Scence.instantiate()
	b.global_position=data["global_position"]
	
	var base_angel:float =data["global_rotation"]
	var spread_rad:float = data["range"]
	var final_angle=base_angel+spread_rad
	var dir = Vector2.RIGHT.rotated(final_angle)

	b.setup(dir, data["bullet_speed"], data["bullet_lifetime"], data["shooter_id"], data.get("damage", 10))
	return b

func spawn_router(data) -> Node:
	if data.has("kind") and str(data["kind"]).to_lower() == "shell":
		if Shell_Scence == null:
			return null
		var rb := Shell_Scence.instantiate()
		if rb == null:
			return null
		if data.has("global_transform"):
			rb.global_transform = data["global_transform"]
		elif data.has("global_position"):
			rb.global_position = data["global_position"]
		rb.sleeping = false
		rb.freeze = false
		if data.has("linear_velocity"):
			rb.linear_velocity = data["linear_velocity"]
		if data.has("angular_velocity"):
			rb.angular_velocity = float(data["angular_velocity"])
		if rb.has_method("queue_free_timer"):
			rb.call_deferred("queue_free_timer")
		return rb
	# Default: bullet
	return spawn_bullet(data)

func spawn_shell(data) -> void:
	if Shell_Scence == null:
		return
	var rb := Shell_Scence.instantiate()
	if rb == null:
		return
	get_node(spawn_path).add_child(rb)
	if data.has("global_transform"):
		rb.global_transform = data["global_transform"]
	elif data.has("global_position"):
		rb.global_position = data["global_position"]
	rb.sleeping = false
	rb.freeze = false
	if data.has("linear_velocity"):
		rb.linear_velocity = data["linear_velocity"]
	if data.has("angular_velocity"):
		rb.angular_velocity = float(data["angular_velocity"])
	if rb.has_method("queue_free_timer"):
		rb.call_deferred("queue_free_timer")

func destroy_all():
	if !multiplayer.is_server(): return
	for i in cams:
		i.queue_free()
	for i in players:
		i.queue_free()
	for i in guns:
		i.queue_free()

	players.clear()
	cams.clear()
	guns.clear()


## A player left: drop their gun where they stood and remove their nodes.
## Freeing on the server despawns them on every client.
func _on_peer_disconnected(id: int) -> void:
	for p in players.duplicate():
		if is_instance_valid(p) and p.controller_peer_id == id:
			p.gun_controller.drop_gun()
			players.erase(p)
			p.queue_free()
	for c in cams.duplicate():
		if is_instance_valid(c) and c.name == "%d_c" % id:
			cams.erase(c)
			c.queue_free()
