extends Node2D

@onready var area: Area2D = $Area2D

@export var horizontal_knockback: float = 320.0
@export var vertical_knockback: float = -360.0
@export var damage: int = 60
@export var debug_mine: bool = false

const MINE_SFX_PATH := "res://sounds/mine_exp.mp3"
const FALLBACK_SFX_PATH := "res://sounds/bomb_explotion.mp3"

var _triggered: bool = false

func _ready() -> void:
	if area:
		area.monitoring = true
		area.collision_mask = Layers.PLAYER
		area.body_entered.connect(_on_area_body_entered)
		if debug_mine:
			print("[Mine] ready. mask=", area.collision_mask, " monitoring=", area.monitoring)

func _on_area_body_entered(body: Node) -> void:
	if _triggered: return
	if !multiplayer.is_server(): return
	if body is Player:
		_triggered = true
		_apply_knockback(body as Player)
		body.get_damage(damage)
		rpc("explode")

func _apply_knockback(player: Player) -> void:
	var approach_sign := 0.0
	if abs(player.velocity.x) > 10.0:
		approach_sign = -signf(player.velocity.x)
	else:
		approach_sign = (-1.0 if player.facing_right else 1.0)
	var impulse := Vector2(horizontal_knockback * approach_sign, vertical_knockback)
	player.velocity += impulse

@rpc("authority", "reliable", "call_local")
func explode() -> void:
	var stream: AudioStream = null
	if ResourceLoader.exists(MINE_SFX_PATH):
		stream = load(MINE_SFX_PATH)
	elif ResourceLoader.exists(FALLBACK_SFX_PATH):
		stream = load(FALLBACK_SFX_PATH)
	ExplosionFx.spawn(get_tree().current_scene, global_position, stream, 48, 0.5, 140.0, 260.0)
	queue_free()
