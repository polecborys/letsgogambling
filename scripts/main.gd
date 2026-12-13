extends Node2D

var npcpath = preload("res://scenes/npc.tscn")


func _on_spawn_timeout() -> void:
	if global.npc_count < 30:
		for n in [-10,110]:
			global.npc_count += 1
			$spawn.wait_time = randf_range(1,4)
			var npc = npcpath.instantiate()
			add_child(npc)
			npc.global_position = Vector2(n,20)

func end_game():
	global.game_ended = true
	$player.explode()
	$endscreen/points.text = str("points: ", global.stage)
	$endscreen.visible = true


func _on_button_pressed() -> void:
	global.npc_count = 0
	global.game_ended = false
	global.stage = 1
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
