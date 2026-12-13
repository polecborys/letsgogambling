extends StaticBody2D



var active = false
var hasmoney : bool = false
var machine : bool = true

func interact():
	pass
	
func pick():
	active = true
	$gambler.visible = true
	
func unpick():
	active = false
	$gambler.visible = false
	
func sound():
	$gambling.pitch_scale = randf_range(0.8,1.2)
	$gambling.play()
		
