@tool
extends Area2D

enum directions { LEFT, RIGHT, UP, DOWN }
enum types { STAR, MOON }

@onready var sprite = $Sprite

@export var initial_coords : Vector2i
@export var initial_facing = directions.RIGHT:
	set(value):
		initial_facing = value
		update_bee_sprite_direction(value)
@export var type = types.STAR:
	set(value):
		type = value
		update_bee_sprite_texture(value)

var coords : Vector2i
var facing : int
var rebounded : bool

var textures = [
	preload("res://assets/tile_white.png"),
	preload("res://assets/tile_black.png"),
	load("res://assets/tile_start.png"),
	load("res://assets/spikes.png"),
	load("res://assets/starby_button_uncovered.png"),
	load("res://assets/tile_finish.png")
]

func update_bee_sprite_texture(value : types) -> void:
	sprite = get_node_or_null("Sprite")
	if !sprite:
		return
	if value < textures.size():
		sprite.texture = textures[value]

func update_bee_sprite_direction(value : directions) -> void:
	if value == directions.LEFT:
		sprite.flip_h = true
	else:
		sprite.flip_h = false
