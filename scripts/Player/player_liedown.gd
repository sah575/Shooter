extends State
class_name PlayerLieDown

@export var player: Player

var lie_down_timer: float 

func enter():
	player.player_stunned.emit()
	lie_down_timer = 0.75

	if player.animated_sprite_2d:
		player.animated_sprite_2d.play("slide")
	
	player.collision_shape_2d.position.y = -3
	player.collision_shape_2d.shape = player.PLAYER_DOWN

func exit():
	player.player_stun_ended.emit()
	player.collision_shape_2d.position.y = -7.5
	player.collision_shape_2d.shape = player.PLAYER_DEFAULT

func update(_delta: float):
	if lie_down_timer<= 0:
		_transitioned.emit(self, "idle")
	else:
		lie_down_timer -= _delta
func physics_update(_delta: float):
	
	player.velocity += player.get_gravity() * _delta
	if player.is_on_floor():
		player.velocity.x = 0
