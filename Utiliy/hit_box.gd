extends Area2D

@export var damage = 1

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var disable_timer: Timer = $DisableHitBoxTimer

func tempdisabled():
	collision_shape.call_deferred("set","disabled",true)
	disable_timer.start()

func _on_disable_hit_box_timer_timeout() -> void:
	collision_shape.call_deferred("set","disabled",false)
