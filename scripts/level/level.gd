extends Node2D

class_name MatchManager

var player_count = 1
signal round_begin

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	call_deferred("level_loaded")
	if !multiplayer.is_server():return
	GameManager.players_loaded.connect(start_round)
	player_count += multiplayer.get_peers().size()
	print(player_count)
func level_loaded():
	if multiplayer.is_server():
		GameManager.peer_ready(multiplayer.get_unique_id())
	else:
		GameManager.rpc_id(1, "peer_ready", multiplayer.get_unique_id())

func _process(_delta: float) -> void:
	if !multiplayer.is_server(): return
	if Input.is_action_just_pressed("map"):
		round_begin.emit()
func start_round():
	for i in range(3, 0, -1):
		print(i)
		await get_tree().create_timer(1.0).timeout
	
