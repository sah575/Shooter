extends RangedWeapon

class_name Sniper

@export var max_distance: float = 2000.0
@export var hit_impulse: float = 120.0
@export var tracer_width: float = 1.0
@export var tracer_duration: float = 0.08
@export var tracer_color: Color = Color(1,0,0,0.9)
@export var tracer_tail_length: float = 10.0
@export var tracer_bullet_speed: float = 6000.0

func _ready() -> void:
	super._ready()
	gun_type = Enums.GunType.SNIPER

func _shoot_once() -> void:
	if !multiplayer.is_server(): return
	var origin := (muzzle.global_position if is_instance_valid(muzzle) else global_position)
	var dir := Vector2.RIGHT.rotated(global_rotation)
	var end := origin + dir * max_distance

	var space := get_world_2d().direct_space_state
	var exclude: Array[RID] = []
	if is_instance_valid(gun_controller) and is_instance_valid(gun_controller.player):
		exclude.append(gun_controller.player.get_rid())
	var passed := []
	var hit := Ballistics.cast(space, origin, end, exclude, passed)
	Ballistics.push_pickups(passed, dir, 300.0)
	var hit_pos: Vector2 = hit["position"] if hit else end
	# show tracer on all peers
	rpc("rpc_show_tracer", origin, hit_pos)
	if hit:
		Ballistics.apply_hit(hit["collider"], bullet_damage, dir, hit_impulse)

@rpc("authority", "call_local")
func rpc_show_tracer(start: Vector2, end: Vector2) -> void:
	var line := Line2D.new()
	line.width = tracer_width
	line.default_color = tracer_color
	line.clear_points()
	line.add_point(Vector2.ZERO) # tail
	line.add_point(Vector2.ZERO) # head
	var root := get_tree().current_scene
	if root:
		root.add_child(line)
		line.global_position = start
		var delta_vec := end - start
		var dist := delta_vec.length()
		if dist <= 0.1:
			line.queue_free()
			return
		var dir := delta_vec / dist
		var travel_time :float= max(0.01, dist / tracer_bullet_speed)
		var t := get_tree().create_tween()
		# Animate head position 0..dist and keep a short tail behind it
		t.tween_method(func(p):
			var head :Vector2= dir * (p * dist)
			var tail :Vector2= head - dir * min(tracer_tail_length, p * dist)
			line.set_point_position(0, tail)
			line.set_point_position(1, head)
		, 0.0, 1.0, travel_time)
		# Then fade out quickly
		t.tween_property(line, "modulate:a", 0.0, tracer_duration)
		t.finished.connect(line.queue_free)
