extends CharacterBody2D


var movement_speed = 40.0
var hp = 80.0
var last_movement = Vector2.UP

var experiance = 0
var experiance_level = 1
var collected_experiance = 0


#Attacks
var iceSpear = preload("res://Scenes/Player/Attack/ice_spear.tscn")
var tornado = preload("res://Scenes/Player/Attack/tornado.tscn")
var javelin = preload("res://Scenes/Player/Attack/javelin.tscn")

#Attack Nodes
@onready var ice_spear_timer: Timer = %IceSpearTimer
@onready var ice_spear_attack_timer: Timer = %IceSpearAttackTimer
@onready var tornado_timer: Timer = %TornadoTimer
@onready var tornado_attack_timer: Timer = %TornadoAttackTimer
@onready var javelin_base: Node2D = %JavelinBase


#Ice Spear
var iceSpear_ammo = 0
var iceSpear_base_ammo = 1
var iceSpear_attack_speed = 1.5
var iceSpear_level = 0

#tornado
var tornado_ammo = 0
var tornado_base_ammo = 1
var tornado_attack_speed = 3
var tornado_level = 0

#Javelin
var javelin_ammo = 1
var javelin_level = 1

#Enemy Related
var enemy_close = []


@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

#GUI
@onready var experiance_bar: TextureProgressBar = %ExperianceBar
@onready var label_level: Label = %LabelLevel


func _ready() -> void:
	attack()
	set_exp_bar(experiance, calculate_exp_cap())

func _process(_delta: float) -> void:
	if get_velocity().x>0:
		animated_sprite_2d.flip_h = true
	elif get_velocity().x < 0:
		animated_sprite_2d.flip_h = false
	if get_velocity() == Vector2(0,0):
		animated_sprite_2d.play("not_moving")
	else:
		animated_sprite_2d.play("moving")

func _physics_process(_delta: float) -> void:
	movement()

func movement():
	var x_mov = Input.get_action_strength("right") - Input.get_action_strength("left")
	var y_mov = Input.get_action_strength("down") - Input.get_action_strength("up")
	var mov = Vector2(x_mov,y_mov)
	if mov != Vector2.ZERO:
		last_movement = mov
	
	velocity = mov.normalized()*movement_speed
	
	move_and_slide()

func attack():
	if iceSpear_level >0:
		ice_spear_timer.wait_time = iceSpear_attack_speed
		if ice_spear_timer.is_stopped():
			ice_spear_timer.start()
	
	if tornado_level >0:
		tornado_timer.wait_time = tornado_attack_speed
		if tornado_timer.is_stopped():
			tornado_timer.start()
	
	if javelin_level >0:
		spawn_javelin()
		

func _on_hurt_box_hurt(damage: Variant, _angle, _knockback) -> void:
	#print("here")
	hp-=damage
	print(hp)


func _on_ice_spear_timer_timeout() -> void:
	iceSpear_ammo+=iceSpear_base_ammo
	ice_spear_attack_timer.start()


func _on_ice_spear_attack_timer_timeout() -> void:
	if iceSpear_ammo>0:
		var iceSpear_attack = iceSpear.instantiate()
		iceSpear_attack.position = position
		iceSpear_attack.target = get_random_target()
		iceSpear_attack.level = iceSpear_level
		add_child(iceSpear_attack)
		iceSpear_ammo-=1
		if iceSpear_ammo>0:
			ice_spear_attack_timer.start()
		else:
			ice_spear_attack_timer.stop()

func _on_tornado_timer_timeout() -> void:
	tornado_ammo+=tornado_base_ammo
	tornado_attack_timer.start()


func _on_tornado_attack_timer_timeout() -> void:
	if tornado_ammo>0:
		var tornado_attack = tornado.instantiate()
		tornado_attack.position = position
		tornado_attack.last_movement = last_movement
		tornado_attack.level = tornado_level
		add_child(tornado_attack)
		tornado_ammo-=1
		if tornado_ammo>0:
			tornado_attack_timer.start()
		else:
			tornado_attack_timer.stop()

func spawn_javelin():
	var get_javelin_total = javelin_base.get_child_count()
	var calc_spawn = javelin_ammo - get_javelin_total
	while calc_spawn>0:
		var javelin_spawn = javelin.instantiate()
		javelin_spawn.global_position = global_position
		javelin_base.add_child(javelin_spawn)
		calc_spawn-=1

func get_random_target():
	if enemy_close.size()>0:
		return enemy_close.pick_random().global_position
	else:
		return Vector2.UP


func _on_enemy_detection_area_body_entered(body: Node2D) -> void:
	if not enemy_close.has(body):
		enemy_close.append(body)


func _on_enemy_detection_area_body_exited(body: Node2D) -> void:
	if enemy_close.has(body):
		enemy_close.erase(body)


func _on_grab_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("loot"):
		area.target = self


func _on_collect_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("loot"):
		var gem_exp = area.collect()
		calculate_experiance(gem_exp)

func calculate_experiance(gem_exp):
	var exp_required = calculate_exp_cap()
	collected_experiance += gem_exp
	if experiance + collected_experiance >= exp_required:
		experiance_level +=1
		label_level.text = str("level: ", experiance_level)
		collected_experiance -= exp_required - experiance
		experiance = 0
		calculate_experiance(0)
	else:
		experiance+=collected_experiance
		collected_experiance = 0
	
	set_exp_bar(experiance, exp_required)


func calculate_exp_cap():
	var exp_cap = experiance_level
	if experiance_level<20:
		exp_cap = experiance_level*5
	elif experiance_level<40:
		exp_cap = 95 + (experiance_level - 19)*8
	else:
		exp_cap = 255 + (experiance_level - 39)*12
	return exp_cap;

func set_exp_bar(set_value = 1, set_max_value = 100):
	experiance_bar.value = set_value
	experiance_bar.max_value = set_max_value
