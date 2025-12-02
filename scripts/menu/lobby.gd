extends Control

@onready var rich_text_label: RichTextLabel = $Panel/RichTextLabel
var ready_peer_id: Dictionary[int, bool] = {}

const LEVEL_1: String = "res://scenes/level1.tscn"

func _ready() -> void:
	
	if !multiplayer.is_server(): return
	
	multiplayer.peer_connected.connect(lobby_new_player)
	multiplayer.peer_disconnected.connect(lobby_remove_player)
	var host_id := multiplayer.get_unique_id()
	ready_peer_id[host_id] = false
	rich_text_label.text = str(host_id)

func lobby_new_player(id: int) -> void:
	ready_peer_id[id] = false
	rich_text_label.text += "\n" + str(id)

func lobby_remove_player(id: int) -> void:
	ready_peer_id.erase(id)

func _on_button_pressed() -> void:
	if multiplayer.is_server():
		set_ready(true)
	else:
		rpc_id(1, "set_ready", true)

@rpc("any_peer","reliable","call_local")
func set_ready(r: bool) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = multiplayer.get_unique_id()
	if multiplayer.is_server():
		if !ready_peer_id.has(sender):
			ready_peer_id[sender] = false
		ready_peer_id[sender] = r
		if all_ready():
			
			GameManager.start_game()
			

func all_ready() -> bool:
	return ready_peer_id.size() > 0 and ready_peer_id.values().all(func(v): return v)
