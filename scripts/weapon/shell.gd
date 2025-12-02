extends RigidBody2D

func queue_free_timer():
	if multiplayer.is_server():
		await get_tree().create_timer(5).timeout
		rpc("rpc_destroy")

@rpc("authority", "reliable", "call_local")
func rpc_destroy() -> void:
	queue_free()

