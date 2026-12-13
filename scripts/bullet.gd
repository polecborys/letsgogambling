extends Area2D

var dir : Vector2
var speed : float = 0.5


func _ready() -> void:
	$shoot.pitch_scale = randf_range(0.8,1.2)
	$shoot.play()

func _physics_process(delta: float) -> void:
	global_position += dir*speed
	rotation_degrees += 2*speed

func _on_timer_timeout() -> void:
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.type != 1:
		body.kill()
		queue_free()
