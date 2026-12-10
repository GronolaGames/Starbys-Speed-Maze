@tool
class_name Tile
extends Area2D

enum Types { PATH, WALL, START, SPIKE, BUTTON, END, PORTAL, CRACKED }
enum Events { NONE, GOOD_ENDING, BAD_ENDING, JUMPSCARE, SPAWN_BEES }
enum PortalVariant { NONE, GREEN, BLUE, RED, YELLOW }

@export var coords = Vector2i(0, 0)
@export var initial_type : Types
@export var event : Events = Events.NONE
@export var button_id : int
@export var portal_colour : PortalVariant = PortalVariant.NONE
@export var portal_exit : Tile

@onready var sprite = $TileSprite

var textures = {
	Types.PATH: load("res://assets/tile_white.png"),
	Types.WALL: load("res://assets/tile_black.png"),
	Types.START: load("res://assets/tile_start.png"),
	Types.SPIKE: load("res://assets/spikes.png"),
	Types.BUTTON: load("res://assets/starby_button_uncovered.png"),
	Types.END: load("res://assets/tile_finish.png"),
	Types.PORTAL: load("res://assets/tile_portal_green.png"),
	Types.CRACKED: load("res://assets/tile_cracked.png"),
}

var portal_textures = {
	PortalVariant.NONE: textures[curr_type],
	PortalVariant.GREEN: load("res://assets/tile_portal_green.png"),
	PortalVariant.BLUE: load("res://assets/tile_portal_blue.png"),
	PortalVariant.RED: load("res://assets/tile_portal_red.png"),
	PortalVariant.YELLOW: load("res://assets/tile_portal_yellow.png"),
}
var curr_type : Types = Types.PATH

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		for index in Types.size():
			if index == initial_type:
				sprite.texture = textures[index]
			if initial_type == Types.PORTAL:
				sprite.texture = portal_textures[portal_colour]
