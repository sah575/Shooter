extends State
class_name PlayerMove

@export var player: Player

func enter():
	player.animated_sprite_2d.play("move")

func update(_delta: float):
	if player.mouse_vec.x > 0:
		player.animated_sprite_2d.flip_h = false
	else:
		player.animated_sprite_2d.flip_h = true
	


func physics_update(_delta: float):
	if player.move_direction:
		player.velocity.x = player.move_direction * player.player_speed
	else:
		player.velocity.x = move_toward(player.velocity.x, 0, player.player_speed)
	
	var space := player.get_world_2d().direct_space_state
	var params := PhysicsRayQueryParameters2D.create(player.global_position + Vector2(4, 0) , player.global_position + Vector2(-4, 0))
	params.collide_with_bodies = true
	params.collision_mask = 1 << 0 # Layer 1 (bit 0)
	params.collide_with_areas = false
	params.exclude = [player]
	params.hit_from_inside = true
	var hit := space.intersect_ray(params)
	
	if player.should_dive && !hit:
		_transitioned.emit(self, "dive")
	if player.holder:
		_transitioned.emit(self, "onhold")
	if player.velocity.x == 0:
		_transitioned.emit(self, "idle")
	if !player.is_on_floor():
		_transitioned.emit(self, "onair")
	if player.should_jump:
		_transitioned.emit(self, "onair")
	if player.should_crouch:
		if hit:
			_transitioned.emit(self, "crouch")
		else:
			_transitioned.emit(self, "slide")
