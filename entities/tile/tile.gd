@tool
extends Area2D

enum Types { PATH, WALL, START, SPIKE, BUTTON, END }
enum Events { NONE, GOOD_ENDING, BAD_ENDING, JUMPSCARE, SPAWN_BEES }

@export var coords = Vector2i(0, 0)
@export var initial_type : Types
@export var event : Events = Events.NONE
@export var button_id : int

@onready var sprite = $TileSprite

var textures = [
	load("res://assets/tile_white.png"),
	load("res://assets/tile_black.png"),
	load("res://assets/tile_start.png"),
	load("res://assets/spikes.png"),
	load("res://assets/starby_button_uncovered.png"),
	load("res://assets/tile_finish.png"),
]
var curr_type : int = Types.PATH

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		for index in Types.size():
			if index == initial_type:
				sprite.texture = textures[index]
