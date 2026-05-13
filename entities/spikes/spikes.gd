extends Area2D

enum STATE {
	ACTIVE = 0,
	RETRACTED = 1
}

@export var SPIKES_POSITION: Vector2i
@export var BASE_STATE: STATE