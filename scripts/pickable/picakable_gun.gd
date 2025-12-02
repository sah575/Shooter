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

@rpc("authority","reliable","call_local")
func taken():
	visible = false
	
	
@rpc("authority","reliable","call_local")
func dropped():
	visible = true
