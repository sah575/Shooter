extends Node

var players_ready := []
var expected_peers := []


var target_scene := "res://scenes/roots/t_level.tscn"

var game_started:bool = false

signal players_loaded

func start_game():
	NetworkHandler.peer.refuse_new_connections = true
	game_started = true
	# Step 1: figure out who's expected to be ready
	expected_peers = multiplayer.get_peers()
	expected_peers.append(multiplayer.get_unique_id()) # add self

	players_ready.clear()

	# Step 2: tell all peers (including self) to load the loading screen
	load_level()
	rpc("load_level")

func _all_peers_ready() -> bool:
	return expected_peers.size() > 0 and expected_peers.size() == players_ready.size()

func _check_all_ready():
	if _all_peers_ready():
		print("all_ready")
		players_loaded.emit()

@rpc("any_peer")
func load_level():
	get_tree().change_scene_to_file(target_scene)

@rpc("any_peer", "reliable")
func peer_ready(peer_id: int):
	if peer_id not in players_ready:
		players_ready.append(peer_id)
		print("Peer ready:", peer_id)

	if multiplayer.is_server():
		_check_all_ready()
