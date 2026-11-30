extends Camera2D
class_name PlayerCam

## Each peer moves its own camera locally (no network sync), following only the
## player it controls. The smoothed position is kept as a float and the camera is
## placed on whole pixels so the 320x180 world never lands between pixels.

@export var follow_speed: float = 10.0
## The camera stops following the player downward past this y (falling off the map).
@export var max_follow_y: float = 100.0

var player: Player
var _pos: Vector2
var _active := false


func _ready() -> void:
	_find_player()


func _find_player() -> void:
	var id := name.trim_suffix("_c")
	player = get_parent().get_node_or_null(id) as Player
	if player == null:
		return
	_pos = player.global_position
	_pos.y = minf(_pos.y, max_follow_y)
	global_position = _pos.round()
	_active = player.controller_peer_id == multiplayer.get_unique_id()
	if _active:
		make_current()


func _process(delta: float) -> void:
	if player == null or !is_instance_valid(player):
		_find_player()
		return
	if !_active:
		return
	var target := player.global_position
	var t := clampf(follow_speed * delta, 0.0, 1.0)
	_pos.x = lerpf(_pos.x, target.x, t)
	if target.y <= max_follow_y:
		_pos.y = lerpf(_pos.y, target.y, t)
	global_position = _pos.round()
