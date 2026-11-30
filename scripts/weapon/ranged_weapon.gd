extends Node2D
class_name RangedWeapon

signal gun_shooted
signal gun_reloaded
signal gun_reload_started

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var muzzle: Marker2D = $Muzzle
@onready var shell_eject : Marker2D = (get_node_or_null("ShellEject") as Marker2D)
@onready var gun_controller: GunController = ($"../.." as GunController)
@onready var sfx_fire = get_node_or_null("SFX_Fire")
@onready var sfx_reload = get_node_or_null("SFX_Reload")
var spawn_manager: Spawner 

@onready var bullet: PackedScene = preload("res://scenes/test/bullet.tscn")
@onready var shell: PackedScene = preload("res://scenes/test/shell.tscn")

@export var how_many_bullet: int=1
@export var fire_rate: float =.1
@export var ammo :int =30
@export var magazine_capacity : int =7
@export var reload_time: float= 1.2
@export var is_automated_weapon : bool = false
@export var spread_max_deg: float = 5.0
@export var bullets_per_shot: int = 1
@export var bullet_speed: float = 500.0
@export var bullet_lifetime: float = 2.0
@export var bullet_damage: int = 10
@export var recoil_angle:int =40
@export var gun_type: Enums.GunType
@export var auto_input_cooldown: float = 0.2

var mag: int 
var _reloading := false
var _reload_left := 0.0

var _cooldown :=0.0
var _input_cooldown := 0.0
var _rng := RandomNumberGenerator.new()
var _auto_firing := false
func _ready() -> void:
	mag = magazine_capacity
	if !multiplayer.is_server(): return
	_rng.randomize()
	spawn_manager = get_tree().current_scene.get_node("SpawnManager")



func _process(delta: float) -> void:
	if !multiplayer.is_server(): return
	direct_gun()
	
	_cooldown =max(_cooldown-delta, 0.0)
	_input_cooldown = max(_input_cooldown - delta, 0.0)
	
	if _reloading:
		_reload_left-=delta
		if _reload_left <=0:
			_finish_reload()
		return
		
	
func try_fire() ->void:
	if !multiplayer.is_server(): return
	if _reloading: return
	if _cooldown > 0 : return
	if gun_type == Enums.GunType.AUTO:
		if _auto_firing:return
		if _input_cooldown > 0:return
	if mag > 0:
			
		if gun_type == Enums.GunType.AUTO and how_many_bullet > 1:
			_start_auto_burst()
		else:
			_fire_single()
	else:
		if ammo > 0:
			_try_start_reload()


func try_reload() -> void:
	if !multiplayer.is_server(): return
	_try_start_reload()

func _try_start_reload() -> void:
	if _reloading:
		return
	if mag>=magazine_capacity:
		return
	if ammo <=0:
		return
	rpc("net_start_reload")
	rpc("rpc_play_reload_sfx")

@rpc("authority","call_local","reliable")
func net_start_reload():
	_reloading=true
	_reload_left=reload_time
	gun_reload_started.emit()
	

func _finish_reload() -> void:
	_reloading=false
	var need:= magazine_capacity-mag
	var l:int= min(need,ammo)
	rpc("net_reload", l)
	gun_reloaded.emit()

@rpc("authority","call_local","reliable")
func net_reload(i:int):
	mag +=i
	ammo -=i
	gun_reloaded.emit()
	
@rpc("authority","call_local","reliable")
func net_shoot():
	mag -= 1
	gun_shooted.emit()

func direct_gun() -> void: 
	var mouse_vec = gun_controller.player.mouse_vec
	rotation = -mouse_vec.angle_to(Vector2.RIGHT)
	if abs(rotation_degrees) > 90:
		sprite_2d.flip_v = true
	else:
		sprite_2d.flip_v = false


func _shoot_once() -> void:
	if bullet == null:
		push_warning("bullet atanmamış")
		return
		
	# Eject shell only for AUTO and SHOTGUN
	if gun_type == Enums.GunType.AUTO or gun_type == Enums.GunType.SHOTGUN:
		eject_shell()
	#recoil()
	
	if gun_controller:
		for i in bullets_per_shot:
			var data ={
				"global_position" = muzzle.global_position,
				"global_rotation" = global_rotation,
				"spread_max_deg" = spread_max_deg,
				"range" = deg_to_rad(_rng.randf_range(-spread_max_deg,spread_max_deg)),
				"bullet_speed" = bullet_speed, 
				"bullet_lifetime" = bullet_lifetime,
				"damage" = bullet_damage,
				"shooter_id" = gun_controller.player.controller_peer_id
			}
			spawn_manager.spawn(data)
	else:
		for i in bullets_per_shot:
			var data ={
				"global_position" = muzzle.global_position,
				"global_rotation" = global_rotation,
				"spread_max_deg" = spread_max_deg,
				"range" = deg_to_rad(_rng.randf_range(-spread_max_deg,spread_max_deg)),
				"bullet_speed" = bullet_speed, 
				"bullet_lifetime" = bullet_lifetime,
				"damage" = bullet_damage,
				"shooter_id" = 0
			}
			spawn_manager.spawn(data)
	



func recoil() -> void:
	var start_rot=rotation_degrees
	var recoil_rot
	if sprite_2d.flip_v:
		recoil_rot=start_rot+recoil_angle
	else:
		recoil_rot=start_rot-recoil_angle
	var t=get_tree().create_tween()
	
	t.tween_property(self,"rotation_degrees",recoil_rot,0.05)
	t.tween_property(self,"rotation_degrees",start_rot,0.1)

@rpc("any_peer", "call_local")
func rpc_play_fire_sfx() -> void:
	if is_instance_valid(sfx_fire):
		sfx_fire.play()

@rpc("any_peer", "call_local")
func rpc_play_reload_sfx() -> void:
	if is_instance_valid(sfx_reload):
		sfx_reload.play()


# ----- Helper firing routines -----
func _fire_single() -> void:
	_shoot_once()
	if gun_type == Enums.GunType.AUTO:
		_input_cooldown = auto_input_cooldown
	rpc("net_shoot")
	_cooldown = fire_rate
	gun_shooted.emit()
	rpc("rpc_play_fire_sfx")

	if mag <= 0 and ammo > 0:
		_try_start_reload()

func _start_auto_burst() -> void:
	_auto_firing = true
	_input_cooldown = auto_input_cooldown
	var to_fire :int = min(how_many_bullet, mag)
	if to_fire <= 0:
		_auto_firing = false
		return
	# Fire sequentially with fire_rate spacing
	_call_burst_step(to_fire)

func _call_burst_step(remaining: int) -> void:
	# Fire one without touching cooldown; set cooldown at the very end
	_shoot_once()
	rpc("net_shoot")
	rpc("rpc_play_fire_sfx")

	if mag <= 0 and ammo > 0:
		_try_start_reload()
	# Schedule next or finish
	if remaining - 1 > 0 and mag > 0:
		var timer := get_tree().create_timer(fire_rate)
		timer.timeout.connect(func(): _call_burst_step(remaining - 1))
	else:
		_cooldown = fire_rate
		_auto_firing = false
		
func eject_shell():
	if spawn_manager == null: return
	if shell_eject == null: return
	var forward := shell_eject.global_transform.x.normalized()
	var back := -forward
	var tangent := Vector2(-forward.y, forward.x)
	var world_up: Vector2 = Vector2.UP
	var data := {
		"kind": "shell",
		"global_transform": shell_eject.global_transform,
		"linear_velocity": (back * 20 + tangent * 0 + world_up * 120)+ get_parent().get_parent().get_parent().velocity,
		"angular_velocity": 0.0
	}
	spawn_manager.spawn(data)
