extends CanvasLayer
class_name PlayerPanel


@onready var ammo_label: Label = $WeaponPanel/AmmoLabel
@onready var mag_label: Label = $WeaponPanel/MagLabel


@onready var gun_controller: GunController = $"../GunController"
@onready var player: Player = $".."

@onready var healthbar: TextureProgressBar = $healthbar
@onready var damagebar: TextureProgressBar = $healthbar/damagebar
@onready var health_timer: Timer = $healthbar/Timer

@onready var gun_ui: Control = $WeaponPanel/GunUi
@onready var reload_bar: TextureProgressBar = $ReloadBar

@onready var autogun: TextureRect = $WeaponPanel/GunUi/autogun
@onready var pistol: TextureRect = $WeaponPanel/GunUi/pistol
@onready var shotgun: TextureRect = $WeaponPanel/GunUi/shotgun
@onready var sniper: TextureRect = $WeaponPanel/GunUi/sniper


var is_reloading: bool = false
var reload_time: float

func _ready() -> void:
	if str(multiplayer.get_unique_id()) != player.name:
		visible = false
	# Player
	player.player_got_shot.connect(update_health_ui)
	
	# GunController
	gun_controller.gun_picked_up.connect(update_gun_ui)
	gun_controller.gun_dropped.connect(update_gun_ui)
	for g:RangedWeapon in gun_controller.weapon_list.values():
		g.gun_shooted.connect(update_gun_ui)
		g.gun_reloaded.connect(update_gun_ui)
		g.gun_reload_started.connect(show_reload)

func _process(delta: float) -> void:
	if !is_reloading: return
	if !gun_controller.current_weapon: return
	reload_bar.value = int(reload_time * 100)
	reload_time -= delta
func show_reload():
	reload_bar.max_value = int(gun_controller.current_weapon.reload_time * 100)
	reload_time = gun_controller.current_weapon._reload_left
	is_reloading = true
	reload_bar.visible = true

func update_gun_ui():
	hide_all_gun_ui()
	if gun_controller.current_weapon:
		ammo_label.visible = true
		mag_label.visible = true
		ammo_label.text = str(gun_controller.current_weapon.ammo)
		mag_label.text = str(gun_controller.current_weapon.mag)
		match gun_controller.current_weapon.gun_type:
			Enums.GunType.PISTOL:
				pistol.visible = true
			Enums.GunType.SHOTGUN:
				shotgun.visible = true
			Enums.GunType.AUTO:
				autogun.visible = true
			Enums.GunType.SNIPER:
				sniper.visible = true
	else:
		ammo_label.visible = false
		mag_label.visible = false
		
func hide_all_gun_ui():
	is_reloading = false
	reload_bar.visible = false
	for i in gun_ui.get_children():
		i.visible = false
	
func update_health_ui():
	healthbar.value = player.health * 100.0 / player.max_health
	health_timer.start()
	
func _on_timer_timeout() -> void:
	damagebar.value = healthbar.value
