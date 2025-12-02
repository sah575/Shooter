extends Control

const LOBBY = preload("res://scenes/roots/lobby.tscn")

@onready var gray_out_bg: ColorRect = $gray_out_bg
@onready var text_edit: TextEdit = $gray_out_bg/TextEdit

func _ready() -> void:
	NetworkHandler.server_started.connect(go_to_lobby)
	NetworkHandler.client_started.connect(go_to_lobby)

func _on_host_button_pressed() -> void:
	NetworkHandler.start_server()
	
func _on_join_button_pressed() -> void:
	gray_out_bg.visible = true

func _on_exit_button_pressed() -> void:
	get_tree().quit()

func _on_connect_button_pressed() -> void:
	NetworkHandler.IP_ADDRESS = text_edit.text
	NetworkHandler.start_client()
	
func go_to_lobby() -> void:
	get_tree().change_scene_to_packed(LOBBY)
