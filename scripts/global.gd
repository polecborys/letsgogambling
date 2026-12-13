extends Node

const bounding_box : Vector4i = Vector4i(2,98,2,78)
const map_size : Vector4i = Vector4i(5,95,20,60)

var player
var camera

var stage : int = 1

var game_ended : bool = false
var npc_count : int = 0

var player_position : Vector2
