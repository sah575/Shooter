class_name Ballistics
## Shared ray logic for bullets and hitscan weapons.

const MAX_PASS_THROUGH := 8


## Casts a shot ray. Guns and bombs lying on the ground are nudged but do not
## stop the shot: they are collected in `passed` and the ray continues.
static func cast(
	space: PhysicsDirectSpaceState2D,
	from: Vector2,
	to: Vector2,
	exclude: Array[RID],
	passed: Array
) -> Dictionary:
	var ex: Array[RID] = exclude.duplicate()
	for i in MAX_PASS_THROUGH:
		var q := PhysicsRayQueryParameters2D.create(from, to, Layers.SHOT_MASK, ex)
		q.collide_with_areas = true
		q.hit_from_inside = true
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			return {}
		var collider: Object = hit["collider"]
		if collider is PickableGun or collider is Throwable:
			passed.append(collider)
			ex.append(hit["rid"])
			continue
		return hit
	return {}


## Applies a shot's effect to whatever it hit. Server only.
static func apply_hit(collider: Object, damage: int, dir: Vector2, impulse: float) -> void:
	if collider is Player:
		(collider as Player).get_damage(damage)
	elif collider is Covered:
		(collider as Covered).apply_bullet_impact(dir, impulse)
	elif collider is Area2D and (collider as Area2D).get_parent() is Turret:
		((collider as Area2D).get_parent() as Turret).get_damage()


## Pushes the ground pickups a shot passed through. Server only.
static func push_pickups(passed: Array, dir: Vector2, impulse: float) -> void:
	for p in passed:
		if p is PickableGun and is_instance_valid(p):
			(p as PickableGun).apply_impulse(dir * impulse)
