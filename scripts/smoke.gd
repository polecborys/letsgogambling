extends CPUParticles2D




func _on_timer_timeout() -> void:
	queue_free()

func play():
	$hurt.pitch_scale = randf_range(0.8,1.2)
	$hurt.play()
