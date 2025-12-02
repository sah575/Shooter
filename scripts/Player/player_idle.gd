extends State
class_name PlayerIdle

@export var player: Player

func enter():
	if player.animated_sprite_2d:
		player.animated_sprite_2d.play("idle")

func update(_delta: float):
	if player.mouse_vec.x > 0:
		player.animated_sprite_2d.flip_h = false
	else:
		player.animated_sprite_2d.flip_h = true
		

func physics_update(_delta: float):
	
	# transition
	if player.holder:
		_transitioned.emit(self, "onhold")
	if player.move_direction != 0:
		_transitioned.emit(self, "move")
	if !player.is_on_floor():
		_transitioned.emit(self, "onair")
	if player.should_jump:
		_transitioned.emit(self, "onair")
	if player.should_crouch:
		_transitioned.emit(self, "crouch")
