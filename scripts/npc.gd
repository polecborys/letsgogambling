extends CharacterBody2D

var sees : bool = false
var attack : bool = false
var type : int = 0

var target : Vector2
var dir : Vector2
var speed : float = 10
var max_vel : float = 10

var seek : bool = true
var moving : bool = false
var turnangle : int
var turnval : int = 3

var picked : bool = false
var hasmoney : bool = true
var machine : bool = false







func _ready() -> void:
	
	create_path()
	
	if randi_range(0,4):
		type = 0
		$sprite.frame = randi_range(1,4)
		$sprite/vision.queue_free()
		$aim.queue_free()
		
	else:
		type = 1
		$sprite.frame = 0
		hasmoney = false
	
	
	
func _physics_process(delta: float) -> void:
	
	if type == 1:
		if sees and global.player.robbing and !attack:
			if global_position.x > global.map_size.x and global_position.x < global.map_size.y:
				$agro.pitch_scale = randf_range(0.8,1.2)
				$agro.play()
				$aim.visible = true
				$shoot.start()
				attack = true
				seek = false
				$despawn_timer.stop()
				$deagro_timer.start()
			
	if global_position.y > 100:
		
		global.npc_count -= 1
		queue_free()
	
	
	if seek:
		dir = (target - global_position).normalized()
	else:
		if randi_range(0,400) > 399:
			create_path()
		dir = Vector2(0,0)
	if (target - global_position).length() < 5:
		seek = false
	
	if !attack:
		velocity += dir*speed
	if !dir or attack:
		velocity *= 0.6
	
	if velocity and !attack:
		moving = true
	else:
		moving = false
		
	if velocity.length() < 0.5:
		velocity = Vector2(0,0)
	if velocity.length() >= max_vel:
		velocity = velocity.normalized() * max_vel
		
		
		

	
	
	move_and_slide()
	if attack:
		$aim.look_at(global.player_position)
		
		
		dir = Vector2(0,0)
		if global.player_position.x > global_position.x:
			$sprite.scale.x = 1
			$aim/gun.flip_v = false
		else:
			$sprite.scale.x = -1
			$aim/gun.flip_v = true
			
	move_anim()
	
func create_path():
	seek = true
	target = Vector2i(randi_range(global.map_size.x,global.map_size.y),randi_range(global.map_size.z,global.map_size.w))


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

func interact():
	if hasmoney:
		global.player.addmoney(randi_range(1,39)+global.stage*10)
		global.player.interactable = null
		hasmoney = false
		unpick()

func pick():
	picked = true
	if type == 0 and hasmoney:
		$pickpocket.visible = true
		
		
	
func unpick():
	picked = false
	$pickpocket.visible = false


func _on_vision_body_entered(body: Node2D) -> void:
	sees = true


func _on_vision_body_exited(body: Node2D) -> void:
	sees = false


func _on_despawn_timer_timeout() -> void:
	seek = true
	target = Vector2(50,200)


func _on_deagro_timer_timeout() -> void:
	attack = false
	$aim.visible = false
	$despawn_timer.start()


func _on_shoot_timeout() -> void:
	if !global.game_ended:
		$shoot.wait_time = randf_range(0.4,0.8)
		if attack:
			$shoot.start()
		var smoke = load("res://scenes/smoke.tscn").instantiate()
		var bullet = load("res://scenes/bullet.tscn").instantiate()
		get_parent().add_child(bullet)
		get_parent().add_child(smoke)
		bullet.global_position = $aim/barrel.global_position
		smoke.global_position = $aim/barrel.global_position
		var time = (global.player_position - $aim/barrel.global_position).length()/30
		bullet.dir = (global.player_position - $aim/barrel.global_position + time*global.player.velocity*0.2).normalized()
		smoke.direction = bullet.dir
		bullet.dir = rotate_vector(bullet.dir,randf_range(-0.2,0.2))
		
		
		velocity = -bullet.dir*speed
		global.camera.shake(10,0.2)
	
	
	
	
func rotate_vector(v, a):
	return Vector2(cos(a)*v.x-sin(a)*v.y,sin(a)*v.x+cos(a)*v.y)
	
func kill():
	global.npc_count -= 1
	var smoke = load("res://scenes/smoke.tscn").instantiate()
	get_parent().add_child(smoke)
	smoke.global_position = global_position
	smoke.direction = Vector2(0,-1)
	smoke.play()
	queue_free()
