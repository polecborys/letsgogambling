extends Camera2D

var time : int
var ammount : float
var iterations : int = 0

func _ready() -> void:
	global.camera = self
	
func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		shake(10,0.2)


func shake(times_,ammount_):
	iterations = 0
	time = times_
	ammount = ammount_
	_shake()
	
func _shake():
	offset = Vector2(randf_range(-ammount,ammount),randi_range(-ammount,ammount))
	$Timer.start()
	
func _on_timer_timeout() -> void:
	if iterations < time:
		iterations += 1
		_shake()
	else:
		offset = Vector2(0,0)
