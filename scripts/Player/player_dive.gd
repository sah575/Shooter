extends State
class_name PlayerDive

@export var player: Player
var start_y: float
var diff_y: float
var holdedPlayer: Player

func enter():
	player.player_dived.emit()
	
	player.holdcollison.disabled = false
	start_y = player.global_position.y
	if player.animated_sprite_2d:
		player.animated_sprite_2d.play("dive")
		
	player.animated_sprite_2d.flip_h = player.velocity.x < 0
	
	player.hold_pos.position.x = abs(player.hold_pos.position.x) * sign(player.velocity.x)
	player.holdcollison.position.x = abs(player.holdcollison.position.x) * sign(player.velocity.x)
	player.collision_shape_2d.position.y = -3
	player.collision_shape_2d.shape = player.PLAYER_DOWN
	
	player.velocity = Vector2(player.player_dive_force.x * sign(player.velocity.x), player.player_dive_force.y)

func exit():
	player.player_dive_ended.emit()
	
	player.collision_shape_2d.position.y = -7.5
	player.collision_shape_2d.shape = player.PLAYER_DEFAULT
	
	player.holdcollison.disabled = true
	if is_instance_valid(holdedPlayer):
		holdedPlayer.get_relased()
	holdedPlayer = null

func update(_delta: float):
	diff_y = abs(player.global_position.y - start_y)
	
func physics_update(_delta: float):
	if abs(player.velocity.y) > 10:
		player.velocity += player.get_gravity() * _delta
	else:
		player.velocity += player.get_gravity()/8 * _delta
	if !player.is_on_floor(): return
	if player.velocity.x < 0:
		player.velocity.x += _delta * 50
	if player.velocity.x > 0:
		player.velocity.x -= _delta * 50
	
	# transitions
	if player.is_on_floor() && diff_y > 80:
		_transitioned.emit(self, "liedown")	
	if player.velocity.y > 0 && !player.should_dive && player.is_on_floor():
		_transitioned.emit(self, "slide")
	if player.velocity.x == 0:
		_transitioned.emit(self, "onair")

func _on_dive_hold_area_body_entered(body: Node2D) -> void:
	if is_instance_valid(holdedPlayer): return
	if body == player or body is not Player: return
	holdedPlayer = body
	body.get_hold(player)
