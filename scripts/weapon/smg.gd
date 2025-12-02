extends RangedWeapon
class_name SMG

func _ready() -> void:
	is_automated_weapon=true
	fire_rate=0.1
	magazine_capacity=30
	reload_time=1.5
	ammo=150
	bullet=preload("res://scenes/test/bullet.tscn")
	spread_max_deg=5
	bullet_speed=800
	bullet_lifetime=1.6
	bullet_damage=8.0
	super._ready()
