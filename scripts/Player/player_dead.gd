extends State
class_name PlayerDead

@export var player: Player

func enter():
	player.is_dead = true
	player.player_died.emit()
	if player.animated_sprite_2d:
		player.animated_sprite_2d.play("slide")
	
	player.collision_shape_2d.position.y = -3
	player.collision_shape_2d.shape = player.PLAYER_DOWN

func physics_update(_delta: float):
	player.velocity += player.get_gravity() * _delta
	if player.is_on_floor():
		player.velocity.x = 0
