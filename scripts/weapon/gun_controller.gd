extends Node2D
class_name GunController

signal gun_picked_up
signal gun_dropped
signal throwable_picked_up
signal throwable_dropped

var player: Player
var current_weapon : RangedWeapon
var current_pickable : PickableGun
var current_throwable : Throwable
var held_throwable_old_parent: Node
var weapon_list : Dictionary
var hiding_weapon : bool = false
var on_low_pose: bool = false

var overlapping_guns : Array = []

@onready var high_gun_pos: Marker2D = $"../GunPoses/HighGunPos"
@onready var mid_gun_pos: Marker2D = $"../GunPoses/MidGunPos"
@onready var low_gun_pos: Marker2D = $"../GunPoses/LowGunPos"


func _net_hide_grenade() -> void:
	if !current_throwable: return
	if current_throwable.has_method("rpc_hide"):
		current_throwable.rpc("rpc_hide")
	else:
		current_throwable.hide()

func _enter_tree() -> void:
	player = get_parent()

func _ready() -> void:
	for child in get_node("WeaponPool").get_children():
		weapon_list[child.name.to_lower()] = child 
		
	if !multiplayer.is_server(): return
	clear_weapon()
	player.player_shooted.connect(shoot)
	player.player_throwed.connect(throw)
	if player.has_signal("player_throwed_bomb"):
		player.player_throwed_bomb.connect(throw_bomb)
	player.player_reloaded.connect(reload)
	
	player.player_died.connect(hide_weapon)
	player.player_died.connect(drop_gun)
	
	player.player_stunned.connect(hide_weapon)
	player.player_dived.connect(hide_weapon)
	player.player_crouched.connect(hide_weapon)
	
	player.player_crouch_ended.connect(show_weapon)
	player.player_dive_ended.connect(show_weapon)
	player.player_stun_ended.connect(show_weapon)
	
	player.player_slided.connect(gun_to_low_pose)
	player.player_slide_ended.connect(gun_to_stand_pos)

func throw():
	if !multiplayer.is_server():return
	if !current_weapon: return
	if !current_pickable: return
	if hiding_weapon: return
	current_pickable.isPickable = false
	current_pickable.pickable_timer = 1
	current_pickable.ammo = current_weapon.ammo
	current_pickable.mag = current_weapon.mag
	clear_weapon()
	var drop_pos = global_position 
	PhysicsServer2D.body_set_state(current_pickable.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D.IDENTITY.translated(drop_pos))
	if player.mouse_vec.x > 0:
		current_pickable.apply_torque_impulse(300)
		current_pickable.sprite_2d.flip_h = false
	else:
		current_pickable.apply_torque_impulse(-300)
		current_pickable.sprite_2d.flip_h = true
		
	current_pickable.apply_impulse(player.mouse_vec * 300)
	current_pickable.gravity_scale = 0.3
	await get_tree().create_timer(0.05).timeout
	current_pickable.rpc("dropped")
	current_pickable.picked = false
	current_pickable = null
	
	rpc("net_gun_drop")


func drop_gun():
	if !multiplayer.is_server():return
	if !current_weapon: return
	if !current_pickable: return
	
	current_pickable.isPickable = false
	current_pickable.pickable_timer = 1
	current_pickable.ammo = current_weapon.ammo
	current_pickable.mag = current_weapon.mag
	clear_weapon()
	var drop_pos = global_position 
	PhysicsServer2D.body_set_state(current_pickable.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D.IDENTITY.translated(drop_pos))
	if player.mouse_vec.x > 0:
		current_pickable.apply_torque_impulse(100)
		current_pickable.sprite_2d.flip_h = false
	else:
		current_pickable.apply_torque_impulse(-100)
		current_pickable.sprite_2d.flip_h = true
	current_pickable.apply_impulse(Vector2.UP * 100)
	current_pickable.gravity_scale = 0.3
	await get_tree().create_timer(0.05).timeout
	
	current_pickable.rpc("dropped")
	current_pickable.picked = false
	
	current_pickable = null
	
	rpc("net_gun_drop")

@rpc("authority", "call_local", "reliable")
func net_gun_drop():
	clear_weapon()
	gun_dropped.emit()

func throw_bomb():
	if !multiplayer.is_server(): return
	if !current_throwable: return
	var thrown := current_throwable
	current_throwable = null
	held_throwable_old_parent = null
	var drop_pos = global_position
	if thrown.has_method("rpc_mark_used"):
		thrown.rpc("rpc_mark_used")
	var throw_impulse := player.mouse_vec * 220
	if thrown.has_method("rpc_throw_from"):
		thrown.rpc("rpc_throw_from", drop_pos, throw_impulse, 200.0)
	else:
		thrown.global_position = drop_pos
		thrown.freeze = false
		thrown.sleeping = false
		thrown.linear_velocity = Vector2.ZERO
		thrown.angular_velocity = 0.0
		thrown.gravity_scale = 0.3
		thrown.show()
		thrown.apply_impulse(throw_impulse)
		thrown.apply_torque_impulse(300)

func reload():
	if !multiplayer.is_server(): return
	if !current_weapon: return
	if hiding_weapon: return
	current_weapon.try_reload()

func shoot():
	if !current_weapon: return
	if hiding_weapon: return
	
	if multiplayer.is_server():
		current_weapon.try_fire()

func _process(_delta: float) -> void:
	if !multiplayer.is_server(): return
	if current_pickable: return
	if current_weapon: return
	if overlapping_guns.size() <= 0: return
	var g : PickableGun = overlapping_guns[0]
	current_pickable = g
	current_pickable.picked = true
	current_pickable.rpc("taken")
	pick_gun(g.gun_type, g.mag, g.ammo)
	if hiding_weapon:
		hide_weapon()
	overlapping_guns.erase(g)
	
	if on_low_pose:
		gun_to_low_pose()
	else:
		gun_to_stand_pos()

func _on_area_2d_body_entered(body: Node) -> void:
	if !multiplayer.is_server(): return
	if body is PickableGun :
		if !body.isPickable || body.picked: return
		overlapping_guns.append(body)
	
	if body is Throwable :
		# Do not pick if unusable or reserved by someone else
		if !body.is_usable: return
		if body.held_by != -1 and body.held_by != player.controller_peer_id: return
		# Defer pickup to avoid physics changes during query flush
		call_deferred("_hold_throwable_deferred", body)


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is PickableGun:
		overlapping_guns.erase(body)
	

func _hold_throwable_deferred(b: Throwable) -> void:
	if !multiplayer.is_server(): return
	if current_throwable: return
	if !is_instance_valid(b): return
	if !b.is_usable: return
	current_throwable = b
	held_throwable_old_parent = b.get_parent()
	# Freeze while hidden; do not reparent to keep stable path across peers
	current_throwable.freeze = true
	# Reserve this grenade for this player and disable pickup collisions
	if current_throwable.has_method("rpc_reserve_for"):
		current_throwable.rpc("rpc_reserve_for", player.controller_peer_id)
	# Hide over network so clients also hide it while held
	_net_hide_grenade()

func pick_gun(gun_type : Enums.GunType, mag: int, ammo: int):
	if !multiplayer.is_server():return
	clear_weapon()
	match gun_type:
		Enums.GunType.PISTOL:
			weapon_list["pistol"].visible = true
			weapon_list["pistol"].set_process(true)
			weapon_list["pistol"].set_physics_process(true)
			rpc("set_current_weapon", "pistol", mag, ammo)
		Enums.GunType.SHOTGUN:
			weapon_list["shotgun"].visible = true
			weapon_list["shotgun"].set_process(true)
			weapon_list["shotgun"].set_physics_process(true)
			rpc("set_current_weapon", "shotgun", mag, ammo)
		Enums.GunType.AUTO:
			weapon_list["autogun"].visible = true
			weapon_list["autogun"].set_process(true)
			weapon_list["autogun"].set_physics_process(true)
			rpc("set_current_weapon", "autogun", mag, ammo)
		Enums.GunType.SNIPER:
			weapon_list["sniper"].visible = true
			weapon_list["sniper"].set_process(true)
			weapon_list["sniper"].set_physics_process(true)
			rpc("set_current_weapon", "sniper", mag, ammo)


@rpc("authority","call_local","reliable")
func set_current_weapon(n: String, mag, ammo):
	current_weapon = weapon_list[n]
	current_weapon.mag = mag
	current_weapon.ammo = ammo
	gun_picked_up.emit()

func clear_weapon():
	current_weapon = null
	for i:RangedWeapon in weapon_list.values():
		i._reloading = false
		i.visible = false
		i.set_process(false)
		i.set_physics_process(false)


func hide_weapon():
	hiding_weapon = true
	if !current_weapon: return
	current_weapon.visible = false
	#current_weapon.set_process(false)
	#current_weapon.set_physics_process(false)
	

func show_weapon():
	hiding_weapon = false
	if !current_weapon: return
	current_weapon.visible = true
	#current_weapon.set_process(true)
	#current_weapon.set_physics_process(true)
	

func gun_to_stand_pos():
	on_low_pose = false
	if !current_weapon:return
	match current_weapon.gun_type:
		Enums.GunType.PISTOL:
			global_position = high_gun_pos.global_position
		Enums.GunType.SHOTGUN:
			global_position = mid_gun_pos.global_position
		Enums.GunType.AUTO:
			global_position=mid_gun_pos.global_position
		Enums.GunType.SNIPER:
			global_position=mid_gun_pos.global_position

func gun_to_low_pose():
	on_low_pose = true
	global_position = low_gun_pos.global_position
