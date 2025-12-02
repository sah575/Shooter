extends RigidBody2D
class_name Covered

@export var healt: int = 50


func _ready() -> void:
	if !multiplayer.is_server():return
	sleeping = false
	lock_rotation = false
	freeze = false
	
func get_damage():
	if !multiplayer.is_server(): return
	healt -=1
	if healt<=0:
		rpc("destroy")

func apply_bullet_impact(direction: Vector2, impulse: float) -> void:
	if self is RigidBody2D:
		apply_impulse(direction.normalized()*impulse)
	get_damage()
@rpc("authority","reliable","call_local")
func destroy():
	queue_free()
