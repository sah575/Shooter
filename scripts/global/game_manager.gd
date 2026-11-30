extends Node

var players_ready := []
var expected_peers := []


var target_scene := "res://scenes/roots/t_level.tscn"

var game_started:bool = false

signal players_loaded


func _ready() -> void:
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)


## A player who leaves while others are loading must not block the start.
func _on_peer_disconnected(id: int) -> void:
	expected_peers.erase(id)
	players_ready.erase(id)
	if multiplayer.is_server() and game_started:
		_check_all_ready()


## Back to a clean state (after leaving or losing the server).
func reset() -> void:
	players_ready.clear()
	expected_peers.clear()
	game_started = false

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

## Only the server may tell everyone to change scene, and the message must arrive.
@rpc("authority", "call_remote", "reliable")
func load_level():
	get_tree().change_scene_to_file(target_scene)

@rpc("any_peer", "reliable")
func peer_ready(peer_id: int):
	var sender := multiplayer.get_remote_sender_id()
	if sender != 0:
		peer_id = sender # a client can only report itself
	if peer_id not in players_ready:
		players_ready.append(peer_id)
		print("Peer ready:", peer_id)

	if multiplayer.is_server():
		_check_all_ready()
