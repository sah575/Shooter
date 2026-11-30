extends Camera2D
class_name PlayerCam

@onready var player: Player 

var follow_speed: float = 10.0
func _process(_delta: float) -> void:
	var id = name.substr(0, name.length() - 2)
	player = get_node("..").get_node(id)
	if player:
		if player.controller_peer_id == multiplayer.get_unique_id():
			make_current()

func _physics_process(delta: float) -> void:
	if !multiplayer.is_server():return
	if player == null: return
	
	var target_x = player.global_position.x
	var new_x = lerp(global_position.x, target_x, follow_speed * delta)
	global_position.x = new_x
	
	var target_y = player.global_position.y
	if target_y > 100:
		return
	var new_y = lerp(global_position.y, target_y, follow_speed * delta)
	global_position.y = new_y
