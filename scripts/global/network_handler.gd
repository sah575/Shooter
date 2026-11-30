extends Node

signal server_started
signal client_started

var IP_ADDRESS: String = "192.168.2.132"
const PORT: int = 12345

var peer: ENetMultiplayerPeer

func _ready() -> void:
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_disconnected_from_server)

func start_server():
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_server(PORT)
	if err != OK:
		push_error("Could not start server on port %d (error %d)" % [PORT, err])
		return
	multiplayer.multiplayer_peer = peer
	server_started.emit()
	
	#upnp_setup()

func start_client():
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer = null
	peer = ENetMultiplayerPeer.new()
	var err = peer.create_client(IP_ADDRESS, PORT) 
	if err != OK:
		return
	multiplayer.multiplayer_peer = peer
	_check_connect_timeout()

func _check_connect_timeout() -> void:
	await get_tree().create_timer(3.0).timeout
	if peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTING:
		multiplayer.multiplayer_peer = null
		_on_connection_failed()

func _on_connected():
	print("Host is running and accepted connection.")
	client_started.emit()

func _on_connection_failed():
	print("No host found or connection blocked.")
	
const MAIN_MENU := "res://scenes/roots/main_menu.tscn"

func _on_disconnected_from_server():
	print("Disconnected from server")
	multiplayer.multiplayer_peer = null
	GameManager.reset()
	get_tree().change_scene_to_file(MAIN_MENU)

func upnp_setup():
	var upnp = UPNP.new()
	
	var discover_result = upnp.discover()
	assert(discover_result == UPNP.UPNP_RESULT_SUCCESS, \
		"UPNP Discover Failed! Error %s" % discover_result)

	assert(upnp.get_gateway() and upnp.get_gateway().is_valid_gateway(), \
		"UPNP Invalid Gateway!")

	var map_result = upnp.add_port_mapping(PORT)
	assert(map_result == UPNP.UPNP_RESULT_SUCCESS, \
		"UPNP Port Mapping Failed! Error %s" % map_result)
	
	print("Success! Join Address: %s" % upnp.query_external_address())
