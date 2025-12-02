extends State
class_name PlayerCrouch

@export var player: Player

func enter():
	player.player_crouched.emit()
	if player.animated_sprite_2d:
		player.animated_sprite_2d.play("crouch")
	player.collision_shape_2d.position.y = -5
	player.collision_shape_2d.shape = player.PLAYER_CROUCH

func exit():
	player.player_crouch_ended.emit()
	player.collision_shape_2d.position.y = -7.5
	player.collision_shape_2d.shape = player.PLAYER_DEFAULT

func physics_update(_delta: float):
	# transitions
	if player.holder:
		_transitioned.emit(self, "onhold")
	if !player.is_on_floor():
		_transitioned.emit(self, "onair")
	if player.should_jump:
		_transitioned.emit(self, "onair")
	if !player.should_crouch:
		_transitioned.emit(self, "idle")
	
