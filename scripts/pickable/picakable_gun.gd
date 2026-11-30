extends RigidBody2D
class_name PickableGun

@export var gun_type: Enums.GunType
@export var mag: int
@export var ammo: int
var isPickable: bool = true
var pickable_timer: float = 0
var picked: bool = false

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var sprite_2d: Sprite2D = $Sprite2D


func _process(delta: float) -> void:
	if !multiplayer.is_server(): return
	if isPickable: return
	if pickable_timer > 0:
		pickable_timer -= delta
	else:
		isPickable = true

## Picked up: hide AND take the body out of physics, otherwise an invisible
## gun keeps lying where it was picked up, blocking shots and players.
@rpc("authority","reliable","call_local")
func taken():
	visible = false
	_set_in_world(false)


## Back in the world (thrown or dropped). Visibility follows a moment later
## via dropped(), after the server has moved the body to the hand position.
@rpc("authority","reliable","call_local")
func release():
	_set_in_world(true)


@rpc("authority","reliable","call_local")
func dropped():
	visible = true


func _set_in_world(in_world: bool) -> void:
	freeze = !in_world
	collision_layer = Layers.PICKUP if in_world else 0
	collision_mask = Layers.WORLD if in_world else 0
	if in_world:
		sleeping = false


## Server: make the gun visible again shortly after it was released.
## Lives on the gun, so it still runs if the dropping player is freed.
func show_after(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
	if is_instance_valid(self):
		picked = false
		rpc("dropped")
