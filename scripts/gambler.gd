extends CanvasLayer

var gambling : bool = false

var slots : Array = [[1,2,3],[4,5,6],[7,8,9]]
var time : float

var stop : Array = [33,41,49]
var stage : int = 1

var since_last_l : int = 0
var since_last_w : int = 0


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact") and visible:
		try_to_gamble()
	
func try_to_gamble():
	if global.player.money >= stage * 100 and !gambling:
		global.player.update_money(-stage*100)
		gambling = true
		gamble()
	else:
		$nuhuh.pitch_scale = randf_range(0.8,1.2)
		$nuhuh.play()

func gamble():
	var set_win = randi_range(1,12)
	var no_win = [1,2,3,4,5,6,7,8,9,10,11,12]
	var win : bool = false
	
	if randi_range(1,4) > 1:
		win = true
	if since_last_l > 2:
		win = false
	if since_last_w > 1:
		win = true
	$press.pitch_scale = randf_range(0.8,1.2)
	$press.play()
	
	await get_tree().create_timer((0.2)).timeout
	get_parent().sound()
	await get_tree().create_timer((0.1)).timeout

	time = 1
	
	for a in range(50):
		for n in range(3):
			var collumn = $control/window.get_child(n)
			for m in range(3):
				
				m = 2 - m
				var slot = collumn.get_child(m)
				if (n == 0 and a <=stop[0]) or (n==1 and a<=stop[1]) or (n==2 and a<=stop[2]):
					if m == 0:
						if a == stop[n]-1:
							if win:
								slots[n][m] = set_win
							else:
								var _no_win = no_win.pick_random()
								slots[n][m] = _no_win
								no_win.erase(no_win)
						else:
							slots[n][m] = randi_range(1,12)
					else:
						
						slots[n][m] = slots[n][m-1]
						
							
					slot.texture = load(str("res://sprites/gambler_icons/icon",slots[n][m],".png"))
		get_parent().sound()
		await get_tree().create_timer((2/(53-time))).timeout
		time += 1
		
	if !win:
		since_last_w += 1
		since_last_l = 0
		if stage > 1:
			stage -= 1
			global.stage = stage
			$control/knob.frame -= 1
		$nuhuh.pitch_scale = randf_range(0.8,1.2)
		$nuhuh.play()
	else:
		since_last_l += 1
		since_last_w = 0
		global.player.update_money(stage*130)
		stage += 1
		global.stage = stage
		$control/knob.frame += 1
		$yay.pitch_scale = randf_range(0.8,1.2)
		$yay.play()
	
	if stage >= 11:
		get_parent().get_parent().end_game()
	gambling = false
	print(str("last_win:", since_last_w))
	print(str("last_loss:", since_last_l))
func _on_button_pressed() -> void:
	try_to_gamble()
