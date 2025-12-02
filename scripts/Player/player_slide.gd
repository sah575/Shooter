extends State
class_name PlayerSlide

@export var player: Player
var friction: float

func enter():
	player.player_slided.emit()
	if player.velocity.x > 0:
		player.animated_sprite_2d.flip_h = false
	else:
		player.animated_sprite_2d.flip_h = true
	if player.animated_sprite_2d:
		player.animated_sprite_2d.play("slide")
	
	friction = 0
	
	player.collision_shape_2d.position.y = -3
	player.collision_shape_2d.shape = player.PLAYER_DOWN

func exit():
	player.player_slide_ended.emit()
	player.collision_shape_2d.position.y = -7.5
	player.collision_shape_2d.shape = player.PLAYER_DEFAULT
	

func physics_update(_delta: float):
	var space := player.get_world_2d().direct_space_state
	var params := PhysicsRayQueryParameters2D.create(player.global_position, player.global_position + Vector2(0, -8))
	params.collide_with_bodies = true
	params.collision_mask = 1 << 0 # Layer 1 (bit 0)
	params.collide_with_areas = false
	params.exclude = [player]
	params.hit_from_inside = true
	
	var hit := space.intersect_ray(params)
	
	player.velocity += player.get_gravity() * _delta
	if player.velocity.x < 0:
		player.velocity.x += _delta * friction
	if player.velocity.x > 0:
		player.velocity.x -= _delta * friction
	
	if abs(player.velocity.x - 0) <= 20:
		player.velocity.x = 0;
	friction += _delta * player.slide_fricton
	
	# transitions
	if player.velocity.x == 0 && hit:
		if player.animated_sprite_2d.flip_h:
			player.position.x -= 4
		else:
			player.position.x += 4
	if player.velocity.x == 0 && !hit:
		_transitioned.emit(self, "crouch")
	if player.move_direction != 0 && sign(player.velocity.x) != sign(player.move_direction) && abs(player.velocity.x) < 85 && !hit:
		_transitioned.emit(self, "idle")
	if player.should_jump:
		_transitioned.emit(self, "onair")
