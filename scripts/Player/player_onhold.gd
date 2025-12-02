extends State
class_name PlayerOnHold

@export var player: Player

func enter():
	if player.animated_sprite_2d:
		player.animated_sprite_2d.play("move")

func update(_delta: float):
	pass

func physics_update(_delta: float):
	var space := player.get_world_2d().direct_space_state
	var params := PhysicsRayQueryParameters2D.create(player.global_position + Vector2(4, 0) , player.global_position + Vector2(-4, 0))
	params.collide_with_bodies = true
	params.collision_mask = 1 << 0 # Layer 1 (bit 0)
	params.collide_with_areas = false
	params.exclude = [player]
	params.hit_from_inside = true
	
	
	var hit := space.intersect_ray(params)
	if hit:
		print(hit["collider"].name)
		_transitioned.emit(self, "liedown")
	
	if player.holder:
		player.global_position = player.holder.hold_pos.global_position
	
	if !player.holder:
		_transitioned.emit(self, "liedown")
