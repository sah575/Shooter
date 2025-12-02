extends RangedWeapon
class_name Turret
@onready var detection_area: Area2D = $DetectionArea
 

var current_target: Player
@export var debug_turret: bool = false
@export var health: int = 20
@export var rotate_speed: float = 7.0
@export var fire_angle_tolerance_deg: float = 1.0

var detected_players: Array[Player] = []

func _ready() -> void:
	super._ready()
	if detection_area:
		detection_area.body_entered.connect(_on_detection_body_entered)
		detection_area.body_exited.connect(_on_detection_body_exited)
		if debug_turret:
			print("[Turret] ", name, " ready and listening for targets")

func _on_detection_body_entered(body: Node) -> void:
	if !multiplayer.is_server(): return
	if body is Player:
		if body not in detected_players:
			detected_players.append(body)
		if current_target == null:
			_select_target()
		if debug_turret:
			print("[Turret] ", name, " target acquired ", body.name)

func _on_detection_body_exited(body: Node) -> void:
	if !multiplayer.is_server(): return
	if body == current_target:
		detected_players.erase(body)
		current_target = null
		_select_target()
	elif body is Player:
		detected_players.erase(body)
	if debug_turret:
		print("[Turret] ", name, " target lost")

func direct_gun() -> void:
	if current_target:
		if !is_instance_valid(current_target) or current_target.health <= 0 or current_target not in detected_players:
			current_target = null
			_select_target()
			if current_target == null:
				return
		
		var to_target := current_target.global_position - global_position
		var target_angle := to_target.angle()
		var delta := get_process_delta_time()
		var t :float= clamp(rotate_speed * delta, 0.0, 1.0)
		rotation = lerp_angle(rotation, target_angle, t)
		var angle_err :float= abs(wrapf(target_angle - rotation, -PI, PI))
		if angle_err <= deg_to_rad(fire_angle_tolerance_deg):
			try_fire()
		if debug_turret:
			print("[Turret] ", name, " aim ", round(rad_to_deg(rotation)), "deg at ", current_target.name)

func _select_target() -> void:
	var nearest: Player = null
	var best_dist := INF
	for p in detected_players:
		if is_instance_valid(p) and p.health > 0:
			var d := global_position.distance_to(p.global_position)
			if d < best_dist:
				best_dist = d
				nearest = p
	current_target = nearest

func get_damage() -> void:
	if !multiplayer.is_server(): return
	health -= 1
	if health <= 0:
		rpc("destroy")

@rpc("authority","reliable","call_local")
func destroy() -> void:
	queue_free()
