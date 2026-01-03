extends CharacterBody2D


@export var movement_speed = 20
@export var hp = 10
@export var knockback_recovery = 3.5
@export var experiance = 1
var knockback = Vector2.ZERO

@onready var sound_hit: AudioStreamPlayer2D = $SoundHit
@onready var player = get_tree().get_first_node_in_group("Player")
@onready var loot_base = get_tree().get_first_node_in_group("loot")
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var death_anim = preload("res://Scenes/Enemy/explosion.tscn")
var exp_gem = preload("res://Scenes/Objects/experiance_gem.tscn")

signal remove_from_array(object)

func _physics_process(_delta: float) -> void:
	knockback = knockback.move_toward(Vector2.ZERO,knockback_recovery)
	var direction = global_position.direction_to(player.global_position)
	#print(direction)
	if direction.x > 0:
		animated_sprite_2d.flip_h = true
	else: 
		animated_sprite_2d.flip_h = false
	velocity = direction * movement_speed
	velocity += knockback
	move_and_slide()

func death():
	emit_signal("remove_from_array",self)
	var enemy_death = death_anim.instantiate()
	enemy_death.scale = animated_sprite_2d.scale
	enemy_death.global_position = global_position
	get_parent().call_deferred("add_child", enemy_death)
	var new_gem = exp_gem.instantiate()
	new_gem.global_position = global_position
	new_gem.experiance = experiance
	loot_base.call_deferred("add_child", new_gem)
	queue_free()

func _on_hurt_box_hurt(damage, angle, knockback_amount) -> void:
	hp-=damage
	knockback = angle*knockback_amount
	if hp<=0:
		death()
	else:
		sound_hit.play()
