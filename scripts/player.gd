extends CharacterBody2D

var robbing : bool = false
var moving : bool = false

var interactable

const type : int = 2
const speed : float = 10
const max_vel : float = 25

var dir : Vector2
var money : int = 0

var turnangle : int
var turnval : int = 3



func _ready() -> void:
	global.player = self
	
func _physics_process(delta: float) -> void:
	global.player_position = global_position
	
	dir = Input.get_vector("left","right","up","down")
	velocity += dir*speed
	
	if !dir:
		velocity *= 0.6
		
	if velocity:
		moving = true
	else:
		moving = false
		
	if velocity.length() < 0.5:
		velocity = Vector2(0,0)
		
	if velocity.length() >= max_vel:
		velocity = velocity.normalized() * max_vel
		
	if Input.is_action_just_pressed("interact"):
		if interactable:
			interactable.interact()
		
	move_anim()
	move_and_slide()

func move_anim():
	
	if dir.x:
		$sprite.scale.x = sign(dir.x)
	if moving or turnangle != 0:
		turnangle += turnval
		
		if abs(turnangle) >= 30:
			turnval = -turnval
	else:
		turnangle = 0
		
	$sprite.rotation = asin(turnangle*0.01)/2	


func addmoney(x):
	
	robbing = true
	$pickpocket.pitch_scale = randf_range(0.8,1.2)
	$pickpocket.play()
	await get_tree().create_timer(0.5).timeout
	robbing = false
	update_money(x)
	
	
func update_money(x):
	money += x
	if x > 0:
		$UI/money.modulate = Color.GREEN
	else:
		$UI/money.modulate = Color.RED
	$UI/money.text = str(abs(x))
	await get_tree().create_timer(0.7).timeout
	$UI/money.modulate = Color.WHITE
	if money > 2137:
		money = 2137
		
	$UI/money.text = str(money)


func _on_range_body_entered(body: Node2D) -> void:
	
	if !interactable:
		if body.hasmoney:
			body.pick()
			interactable = body
	if body.machine:
		body.pick()
		if interactable:
			interactable.unpick()
		interactable = body


func _on_range_body_exited(body: Node2D) -> void:
	
	body.unpick()
	if body == interactable:
		interactable = null


func _on_hitbox_body_entered(body: Node2D) -> void:
	var temp_vel = body.velocity
	body.velocity = velocity*0.3
	velocity = body.velocity*0.3
	move_and_slide()
	body.move_and_slide()
	
func kill():
	get_parent().end_game()

func explode():
	
	var smoke = load("res://scenes/smoke.tscn").instantiate()
	get_parent().add_child(smoke)
	smoke.global_position = global_position
	smoke.direction = Vector2(0,-1)
	smoke.play()
	queue_free()
