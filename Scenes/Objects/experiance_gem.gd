extends Area2D

@export var experiance = 1

var spr_green = preload("res://Textures/Items/Gems/Gem_green.png")
var spr_blue = preload("res://Textures/Items/Gems/Gem_blue.png")
var spr_red = preload("res://Textures/Items/Gems/Gem_red.png")

var target = null
var speed = -1

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var snd_collected: AudioStreamPlayer = $SndCollected

func _ready() -> void:
	if experiance<5:
		return
	elif experiance < 25:
		sprite.texture = spr_blue
	else:
		sprite.texture = spr_red

func _physics_process(delta: float) -> void:
	if target != null:
		global_position = global_position.move_toward(target.global_position, speed)
		speed += 2*delta

func collect():
	snd_collected.play()
	collision_shape.call_deferred("set","disabled",true)
	sprite.visible = false
	return experiance


func _on_snd_collected_finished() -> void:
	queue_free()
