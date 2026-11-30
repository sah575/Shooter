extends CharacterBody2D
class_name Player

signal player_shooted
signal player_throwed
signal player_throwed_bomb
signal player_reloaded
signal player_got_shot
@warning_ignore("unused_signal")
signal player_died
@warning_ignore("unused_signal")
signal player_stunned
@warning_ignore("unused_signal")
signal player_stun_ended
@warning_ignore("unused_signal")
signal player_dived
@warning_ignore("unused_signal")
signal player_dive_ended
@warning_ignore("unused_signal")
signal player_crouched
@warning_ignore("unused_signal")
signal player_crouch_ended
@warning_ignore("unused_signal")
signal player_slided
@warning_ignore("unused_signal")
signal player_slide_ended

var controller_peer_id
var _seq := 0
var input_queue: Array[Dictionary] = []


@onready var hold_pos := $HoldPos
@onready var state_machine := $StateMachine
@onready var animated_sprite_2d : AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d := $CollisionShape2D
@onready var holdcollison := $DiveHoldArea/holdcollison
@onready var gun_controller: GunController = $GunController 
@onready var player_panel: PlayerPanel = $playerPanel


const PLAYER_DOWN = preload("res://shapes/player/player_down.tres")
const PLAYER_CROUCH = preload("res://shapes/player/player_crouch.tres")
const PLAYER_DEFAULT = preload("res://shapes/player/player_default.tres")

@export var player_sp_list: Array[SpriteFrames]

@export_category("physics parameters")
@export var player_speed: float = 100.0
@export var jump_velocity: float = -200.0
@export var slide_fricton: float = 800
@export var player_dive_force: Vector2 = Vector2(120,-150)

var local_inp

var max_health := 100
var health := max_health

var holder: Player

var jump_buffer: float = 0.0
var coyote_buffer: float = 0.0
var platform_down_buffer: float = 0.0
var move_direction: float

var mouse_vec : Vector2

var should_dive: bool = false
var should_jump: bool = false
var facing_right: bool = true
var should_crouch: bool = false
var is_dead: bool = false


func _ready() -> void:
	# Set controller_peer_id from node name (set by spawn_manager)
	controller_peer_id = int(name)
	

func _process(delta: float) -> void:
	if !multiplayer.is_server(): return
	## any transitions
	if health <= 0 && !is_dead:
		state_machine.current_state._transitioned.emit(state_machine.current_state, "dead")
	
	if !is_on_floor():
		coyote_buffer -= delta
	else:
		coyote_buffer = 0.1
	
	if jump_buffer > 0 && coyote_buffer > 0:
		should_jump = true
	else:
		should_jump = false
	
	jump_buffer -= delta 
	platform_down_buffer -= delta

func _physics_process(_delta: float) -> void:
	if controller_peer_id == multiplayer.get_unique_id():
		var inp := {
			"seq": _seq,
			"dt": _delta,
			"move": Input.get_axis("move_left", "move_right"),
			"jump": Input.is_action_just_pressed("jump"),
			"crouch": Input.is_action_pressed("crouch"),
			"down": Input.is_action_just_pressed("crouch"),
			"dive": Input.is_action_just_pressed("dive"),
			"mouse": (get_global_mouse_position() - gun_controller.global_position).normalized(),
			"interact": Input.is_action_just_pressed("interact"),
			"shoot": Input.is_action_just_pressed("shoot"),
			"throw": Input.is_action_just_pressed("throw"),
			"throw_bomb": Input.is_action_just_pressed("throw_bomb"),
			"reload": Input.is_action_just_pressed("reload"),
		}
		apply_local_input(inp)
		rpc_id(1,"recv_input", inp)

	if multiplayer.is_server():
		if velocity.x < 0: facing_right = false
		if velocity.x > 0: facing_right = true
		
		while input_queue.size() > 0:
			var inp = input_queue.pop_front()
			apply_server_input(inp)
		
		move_and_slide()
			
@rpc("any_peer", "reliable", "call_local")
func recv_input(inp: Dictionary) -> void:
	if multiplayer.get_remote_sender_id() != controller_peer_id: return
	input_queue.append(inp)

func apply_local_input(inp):
	if multiplayer.is_server(): return
	if inp["shoot"]:
		print("local shoot")

func apply_server_input(imp):
	move_direction = imp["move"]
	mouse_vec = imp["mouse"]
	
	if imp["shoot"]:
		player_shooted.emit()
		
	if imp["jump"]:
		jump_buffer = 0.05
	
	if imp["dive"]:
		should_dive = true
	else:
		should_dive = false

	if imp["throw"]:
		player_throwed.emit()
		
	if imp["throw_bomb"]:
		player_throwed_bomb.emit()

	if imp.get("reload", false):
		player_reloaded.emit()
	
	if imp["interact"]:
		pass
		
	if imp["down"] && platform_down_buffer> 0:
		position.y += 1
		
	if imp["crouch"]:
		should_crouch = true
		platform_down_buffer = 0.2
	else:
		should_crouch = false

func get_damage(damage: int):
	if !multiplayer.is_server():return
	if is_dead: return
	rpc("net_set_health", max(0, health - damage))

@rpc("authority", "call_local", "reliable")
func net_set_health(h: int):
	health = h
	player_got_shot.emit()
func get_hold(h: Player):
	holder = h

func get_relased():
	holder = null
