extends State
class_name PlayerOnair

@export var player: Player
var start_y: float
var diff_y: float

func enter():
	player.animated_sprite_2d.play("jump")
	start_y = player.global_position.y
	if player.should_jump:
		player.animated_sprite_2d.frame = 0
		player.should_jump = false
		player.jump_buffer = 0
		player.coyote_buffer = 0
		player.velocity.y = player.jump_velocity
		
func update(_delta: float):
	diff_y = abs(player.global_position.y - start_y)
	if player.velocity.y > 0:
		player.animated_sprite_2d.frame = 1
	else:
		player.animated_sprite_2d.frame = 0
		
	if player.mouse_vec.x > 0:
		player.animated_sprite_2d.flip_h = false
	else:
		player.animated_sprite_2d.flip_h = true
		


func physics_update(_delta: float):
	player.velocity += player.get_gravity() * _delta
	player.velocity.x = player.move_direction * player.player_speed
	
	# transitions
	if player.holder:
		_transitioned.emit(self, "onhold")
	if player.is_on_floor() && diff_y > 80:
		_transitioned.emit(self, "liedown")
	if player.is_on_floor() && player.velocity.x == 0:
		_transitioned.emit(self, "idle")
	if player.is_on_floor() && player.velocity.x != 0:
		_transitioned.emit(self, "move")
	if player.should_jump:
		_transitioned.emit(self, "onair")
