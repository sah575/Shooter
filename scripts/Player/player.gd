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

## Actions that happen once per key press. If several input packets arrive in
## the same physics frame, a press in any of them must not be lost.
const EDGE_ACTIONS := ["jump", "down", "dive", "interact", "shoot", "throw", "throw_bomb", "reload"]
const MAX_QUEUED_INPUTS := 16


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
		_seq += 1
		apply_local_input(inp)
		rpc_id(1,"recv_input", inp)

	if multiplayer.is_server():
		if velocity.x < 0: facing_right = false
		if velocity.x > 0: facing_right = true
		
		if !is_instance_valid(holder):
			holder = null # the holder left the game
		if !input_queue.is_empty():
			apply_server_input(_merge_inputs(input_queue))
			input_queue.clear()
		
		move_and_slide()
			
@rpc("any_peer", "reliable", "call_local")
func recv_input(inp: Dictionary) -> void:
	if multiplayer.get_remote_sender_id() != controller_peer_id: return
	input_queue.append(_sanitize_input(inp))
	if input_queue.size() > MAX_QUEUED_INPUTS:
		input_queue.pop_front()


## Never trust values from the network: clamp movement, normalize aim,
## and accept only real booleans for buttons.
static func _sanitize_input(inp: Dictionary) -> Dictionary:
	var out := {}
	var move = inp.get("move", 0.0)
	out["move"] = clampf(move, -1.0, 1.0) if (move is float or move is int) else 0.0
	var aim = inp.get("mouse", Vector2.ZERO)
	out["mouse"] = aim.normalized() if (aim is Vector2 and aim.is_finite() and aim.length_squared() > 0.0001) else Vector2.ZERO
	out["crouch"] = _as_bool(inp.get("crouch"))
	for k in EDGE_ACTIONS:
		out[k] = _as_bool(inp.get(k))
	return out


static func _as_bool(v: Variant) -> bool:
	return typeof(v) == TYPE_BOOL and v


## Latest held state (move, aim, crouch) plus every press since last frame.
static func _merge_inputs(queue: Array[Dictionary]) -> Dictionary:
	var merged: Dictionary = queue[-1].duplicate()
	for k in EDGE_ACTIONS:
		merged[k] = queue.any(func(i): return i[k])
	return merged

func apply_local_input(inp):
	if multiplayer.is_server(): return
	if inp["shoot"]:
		print("local shoot")

func apply_server_input(imp):
	move_direction = imp["move"]
	if imp["mouse"] != Vector2.ZERO:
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

	if imp["reload"]:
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
