extends Node2D

var npcpath = preload("res://scenes/npc.tscn")
func _ready() -> void:
	var sfx_index= AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(sfx_index, -10)

func _on_spawn_timeout() -> void:
	for n in [-10,110]:
		$spawn.wait_time = randf_range(1,4)
		var npc = npcpath.instantiate()
		add_child(npc)
		npc.global_position = Vector2(n,20)


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
