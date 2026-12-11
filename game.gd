extends Node2D
enum Backgrounds { MAZE, FIELD, ARCADE }

@onready var level : Node2D = $Level
@onready var seconds_timer : Timer = $SecondsTimer
@onready var moon_bee_timer : Timer = $MoonBeeTimer
@onready var timer_label = $UI/HUD/TimeLeft
@onready var level_name_label : Label = $UI/HUD/LevelName
@onready var sound_slider : HSlider = $UI/HUD/VolumeSlider
@onready var sound_slider_label : Label = $UI/HUD/VolumeSlider/VolumeValue
@onready var sounds : Dictionary = {
	move_sfx = $Sounds/MoveSFX,
	hurt_sfx = $Sounds/HurtSFX,
	timer_sfx = $Sounds/TimerSFX,
	button_sfx = $Sounds/ButtonSFX,
}
@onready var control_scheme_label : Label = $UI/HUD/ControlSchemeLabel
@onready var background : AnimatedSprite2D = $UI/Background
@onready var madeline_timer = $MadelineTimer
@onready var player : Area2D = level.player
@onready var tiles : Array = level.tiles
@onready var bees : Array = level.bees
@onready var moon_bees : Array = level.moon_bees
@onready var stopwatches : Array = level.stopwatches

var last_volume : float
var sound_volumes : Dictionary = {
	move_sfx = -20.0,
	hurt_sfx = -10.0,
	timer_sfx = -10.0,
	button_sfx = -10.0,
	jumpscare_sfx = -10.0
}
var player_moved : bool
var player_just_died : bool
var paused: bool = false
var menu_showing : bool = true
var deaf_playthrough : bool = false
var madeline_mode_enabled : bool = false
var jumpscare_happening : bool = false
var got_good_ending : bool = false
var lives_mode_enabled : bool = false
var can_move : bool = true
var beat_game : bool = false
var held_direction : Vector2i = Vector2i.ZERO
var time_left : int = 60
var curr_level : int = 0
var displayed_level_name : int = 1
var curr_bg : Backgrounds = Backgrounds.MAZE
var levels = [
	load("res://levels/level1.tscn"),
	load("res://levels/level2.tscn"),
	load("res://levels/level3.tscn"),
	load("res://levels/level4.tscn"),
	load("res://levels/level5.tscn"),
	load("res://levels/level6.tscn"),
	load("res://levels/level7.tscn"),
	load("res://levels/level8.tscn"),
	load("res://levels/level9.tscn"),
	load("res://levels/level9.tscn"),
	load("res://levels/level9.tscn"),
	load("res://levels/level9.tscn"),
	load("res://levels/level10.tscn"),
	load("res://levels/level11.tscn"),
	load("res://levels/level12.tscn"),
	load("res://levels/level13.tscn"),
	load("res://levels/level16.tscn"),
	load("res://levels/level15.tscn"),
	load("res://levels/level14.tscn"),
	load("res://levels/level17.tscn"),
	load("res://levels/level18.tscn"),
	load("res://levels/level19.tscn"),
	load("res://levels/level20.tscn"),
	load("res://levels/level21.tscn"),
	load("res://levels/level22.tscn"),
]

const MADELINE_MOVE_TIME : float = 0.15

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for tile in tiles:
		tile.curr_type = tile.initial_type
		tile.sprite.texture = tile.textures[tile.curr_type]
		if tile.curr_type == tile.Types.PORTAL:
			tile.sprite.texture = tile.portal_textures[tile.portal_colour]
		elif tile.curr_type == tile.Types.START:
			player.global_position = tile.global_position
			player.coords = tile.coords
		
		for bee in bees:
			bee.coords = bee.initial_coords
			bee.facing = bee.initial_facing
			if bee.coords == tile.coords:
				bee.global_position = tile.global_position
			if bee.facing == bee.directions.LEFT:
				bee.sprite.flip_h = true
		
		for moon_bee in moon_bees:
			moon_bee.coords = moon_bee.initial_coords
			moon_bee.facing = moon_bee.initial_facing
			if moon_bee.coords == tile.coords:
				moon_bee.global_position = tile.global_position
			if moon_bee.facing == moon_bee.directions.LEFT:
				moon_bee.sprite.flip_h = true
		
		for stopwatch in stopwatches:
			if stopwatch.coords == tile.coords:
				stopwatch.global_position = tile.global_position
			if stopwatch.value >= 7 && stopwatch.value < 12:
				stopwatch.sprite.texture = stopwatch.textures[1]
			elif stopwatch.value >= 12:
				stopwatch.sprite.texture = stopwatch.textures[2]
	timer_label.text = str(time_left)
	moon_bee_timer.start(level.moon_bee_cooldown)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var direction = Vector2i.ZERO
	player_moved = false
	direction = check_player_movement()

	if direction != Vector2i.ZERO && !player_just_died && !jumpscare_happening && !menu_showing:
		move_player(direction)
		check_bee_collision()
		if player_moved:
			for bee in bees:
				move_bee(bee)
				check_bee_collision()
			for stopwatch in stopwatches:
				check_stopwatch_collision(stopwatch)
	
	if Input.is_action_just_pressed("reset") && !jumpscare_happening && !paused:
		reset_game()
	
	if Input.is_action_just_pressed("toggle_mute"):
		deaf_playthrough = !deaf_playthrough
		if deaf_playthrough:
			last_volume = sound_slider.value
			sound_slider.value = 0
		else:
			sound_slider.value = last_volume
			
	if Input.is_action_just_pressed("toggle_controls"):
		if madeline_mode_enabled:
			madeline_mode_enabled = false
			control_scheme_label.text = "Control Scheme:\nTap"
		else:
			madeline_mode_enabled = true
			control_scheme_label.text = "Control Scheme:\nHold"
	
	if Input.is_action_just_pressed("toggle_pause"):
		if !paused and !menu_showing:
			paused = true
			show_pause_screen()
		else:
			paused = false
			try_hide_pause_screen()

# Attempts to move the player in their desired direction.
func move_player(direction: Vector2i) -> void:
	var tile_found : bool = false
	var prev_coords : Vector2i = player.coords
	var prev_tile : Tile = get_tile(prev_coords)
	player_moved = true
	
	player.coords += direction
	if player.coords.x > level.board_area.x \
	|| player.coords.y > level.board_area.y \
	|| player.coords <= Vector2i.ZERO:
		player_moved = false
	
	if player_just_died:
		player_moved = false
		can_move = false
	
	if player_moved:
		for selected_tile in tiles:
			if selected_tile.coords == player.coords \
			&& selected_tile.curr_type != selected_tile.Types.WALL:
				if selected_tile.curr_type != selected_tile.Types.PORTAL:
					player.global_position = selected_tile.global_position
				tile_found = true
				if prev_tile and prev_tile.curr_type == prev_tile.Types.CRACKED:
					prev_tile.curr_type = prev_tile.Types.SPIKE
					update_tile_sprites()
				if selected_tile.event != selected_tile.Events.NONE:
					play_event_tile_event(selected_tile)
				if !deaf_playthrough:
					sounds.move_sfx.play()
				match selected_tile.curr_type:
					selected_tile.Types.SPIKE:
						player_moved = false
						kill_player()
					selected_tile.Types.BUTTON:
						selected_tile.curr_type = selected_tile.Types.PATH
						if !deaf_playthrough:
							sounds.button_sfx.play()
						disable_spikes(selected_tile.button_id)
						update_tile_sprites()
					selected_tile.Types.END:
						check_bee_collision()
						player_moved = false
						if player_just_died:
							kill_player()
						else:
							curr_level += 1
							if curr_level == levels.size():
								show_win_screen(time_left)
							else:
								change_level()
					selected_tile.Types.PORTAL:
						player.coords = selected_tile.portal_exit.coords
						player.global_position = selected_tile.portal_exit.global_position
				break
	if !tile_found:
		player.coords -= direction
		player_moved = false

# Resets the player's position to the start of the current level.
func kill_player() -> void:
	player_moved = false
	player_just_died = true
	can_move = false
	moon_bee_timer.stop()
	if !deaf_playthrough:
		sounds.hurt_sfx.play()
	player.animation_player.play("hurt")
	await player.animation_player.animation_finished
	for tile in tiles:
		tile.curr_type = tile.initial_type
		if tile.curr_type == tile.Types.START:
			player.global_position = tile.global_position
			player.coords = tile.coords
	
	for bee in bees:
		bee.coords = bee.initial_coords
		bee.facing = bee.initial_facing
		for tile in tiles:
			if bee.coords == tile.coords:
				bee.global_position = tile.global_position
				break 
		if bee.facing == bee.directions.LEFT:
			bee.sprite.flip_h = true
		else:
			bee.sprite.flip_h = false
	
	for moon_bee in moon_bees:
		moon_bee.coords = moon_bee.initial_coords
		moon_bee.facing = moon_bee.initial_facing
		for tile in tiles:
			if moon_bee.coords == tile.coords:
				moon_bee.global_position = tile.global_position
				break 
		if moon_bee.facing == moon_bee.directions.LEFT:
			moon_bee.sprite.flip_h = true
		else:
			moon_bee.sprite.flip_h = false
	update_tile_sprites()
	can_move = true
	player_just_died = false
	moon_bee_timer.start(level.moon_bee_cooldown)

# Updates tile sprites in the event of a type change.
func update_tile_sprites() -> void:
	for tile in tiles:
		tile.sprite.texture = tile.textures[tile.curr_type]
		if tile.curr_type == tile.Types.PORTAL:
			tile.sprite.texture = tile.portal_textures[tile.portal_colour]

# Disables a set of spikes when a button is pressed.
func disable_spikes(button_id: int) -> void:
	for tile in tiles:
		if tile.button_id == button_id:
			tile.curr_type = tile.Types.PATH
			update_tile_sprites()

# Changes the scene to the next level.
func change_level() -> void:
	var next_level = levels[curr_level].instantiate()
	remove_child(level)
	level.queue_free()
	add_child(next_level)
	level = next_level
	player = level.player
	tiles = level.tiles
	bees = level.bees
	moon_bees = level.moon_bees
	moon_bee_timer.stop()
	moon_bee_timer.start(level.moon_bee_cooldown)
	stopwatches = level.stopwatches
	for stopwatch in stopwatches:
		if stopwatch.value >= 7 && stopwatch.value < 12:
			stopwatch.sprite.texture = stopwatch.textures[1]
		elif stopwatch.value >= 12:
			stopwatch.sprite.texture = stopwatch.textures[2]
	for tile in tiles:
		tile.curr_type = tile.initial_type
		if tile.curr_type == tile.Types.PORTAL:
			tile.sprite.texture = tile.portal_textures[tile.portal_colour]
		elif tile.curr_type == tile.Types.START:
			player.coords = tile.coords
			player.global_position = tile.global_position
	for bee in bees:
		bee.coords = bee.initial_coords
		bee.facing = bee.initial_facing
		if bee.facing == bee.directions.LEFT:
			bee.sprite.flip_h = true
		else:
			bee.sprite.flip_h = false
	
	for moon_bee in moon_bees:
		moon_bee.coords = moon_bee.initial_coords
		moon_bee.facing = moon_bee.initial_facing
		if moon_bee.facing == moon_bee.directions.LEFT:
			moon_bee.sprite.flip_h = true
		else:
			moon_bee.sprite.flip_h = false
	update_tile_sprites()
	
	displayed_level_name += 1
	level_name_label.text = "Level " + str(displayed_level_name)
	if curr_level >= 9 && curr_level <= 12:
		displayed_level_name = 9
		level_name_label.text = "Level " + str(displayed_level_name)
		for num_question_marks in curr_level - 8:
			level_name_label.text += "?"
	
	if displayed_level_name == 13:
		level_name_label.text = "Moral Dilemna."
	
	if displayed_level_name == 21:
		level_name_label.text = "LMAO just kidding :)"
	
	if displayed_level_name % 10 == 0:
		match curr_bg:
			Backgrounds.MAZE:
				change_background(Backgrounds.FIELD)
			Backgrounds.FIELD:
				change_background(Backgrounds.ARCADE)
			Backgrounds.ARCADE:
				change_background(Backgrounds.MAZE)
	
	if beat_game:
		player.sprite.texture = load("res://assets/biblically_accurate_pixel_starby.png")

# Moves a bee's position based on its direction.
func move_bee(bee : Area2D) -> void:
	var tile_found : bool = false
	var direction : Vector2i
	match bee.facing:
		bee.directions.LEFT:
			direction = Vector2i(-1, 0)
		bee.directions.RIGHT:
			direction = Vector2i(1, 0)
		bee.directions.UP:
			direction = Vector2i(0, -1)
		bee.directions.DOWN:
			direction = Vector2i(0, 1)
	
	if bee.coords.x + direction.x > level.board_area.x || bee.coords.y + direction.y > level.board_area.y || bee.coords.x + direction.x <= 0 || bee.coords.y + direction.y <= 0:
		direction *= -1
		change_bee_direction(bee)
	
	bee.coords += direction
	
	for tile in tiles:
		if bee.coords == tile.coords && tile.curr_type != tile.Types.WALL:
			if tile.curr_type == tile.Types.PORTAL:
				bee.coords = tile.portal_exit.coords
				bee.global_position = tile.portal_exit.global_position
			else:
				bee.global_position = tile.global_position
			tile_found = true
			break
	
	if !tile_found:
		bee.coords -= direction
		change_bee_direction(bee)
		if !bee.rebounded:
			bee.rebounded = true
			move_bee(bee)
		else:
			change_bee_direction(bee)
	bee.rebounded = false

# Kills the player if they are on the same tile as the bee.
func check_bee_collision() -> void:
	for bee in bees:
		if player.coords == bee.coords:
			kill_player()
	for moon_bee in moon_bees:
		if player.coords == moon_bee.coords:
			kill_player()

# Changes the bee's direction to the opposite of what it is currently facing.
func change_bee_direction(bee : Area2D) -> void:
	match bee.facing:
		bee.directions.LEFT:
			bee.sprite.flip_h = false
			bee.facing = bee.directions.RIGHT
		bee.directions.RIGHT:
			bee.sprite.flip_h = true
			bee.facing = bee.directions.LEFT
		bee.directions.UP:
			bee.facing = bee.directions.DOWN
		bee.directions.DOWN:
			bee.facing = bee.directions.UP

# Lowers the timer's value by 1 every second.
func _on_seconds_timer_timeout() -> void:
	time_left -= 1
	timer_label.text = str(time_left)
	if time_left > 0:
		seconds_timer.start(1)
	else:
		show_lose_screen()

# Determines whether or not the player has collected a stopwatch.
func check_stopwatch_collision(stopwatch : Area2D) -> void:
	if player.coords == stopwatch.coords && !stopwatch.collected:
		stopwatch.sprite.visible = false
		stopwatch.collected = true
		if !deaf_playthrough:
			sounds.timer_sfx.play()
		for second in stopwatch.value:
			time_left += 1
			timer_label.text = str(time_left)
			await get_tree().create_timer(0.05).timeout

# Moves all moon bees when the movement cooldown ends.
func _on_moon_bee_timer_timeout() -> void:
	for moon_bee in moon_bees:
		move_bee(moon_bee)
	moon_bee_timer.start(level.moon_bee_cooldown)
	check_bee_collision()

# Changes the animation of the background.
func change_background(selected_bg : Backgrounds) -> void:
	match selected_bg:
		Backgrounds.MAZE:
			curr_bg = Backgrounds.MAZE
			background.play("MAZE")
		Backgrounds.FIELD:
			curr_bg = Backgrounds.FIELD
			background.play("FIELD")
		Backgrounds.ARCADE:
			curr_bg = Backgrounds.ARCADE
			background.play("ARCADE")

# Plays events if the player lands on a tile with an event attached. 
func play_event_tile_event(selected_tile : Area2D):
	match selected_tile.event:
		selected_tile.Events.GOOD_ENDING:
			for tile in tiles:
				if tile.button_id == 3:
					tile.curr_type = tile.Types.WALL
			update_tile_sprites()
			level_name_label.text = "Good Ending :D"
			got_good_ending = true
		selected_tile.Events.BAD_ENDING:
			for tile in tiles:
				if tile.button_id == 2:
					tile.curr_type = tile.Types.WALL
			update_tile_sprites()
			level_name_label.text = "Bad Ending :("
		selected_tile.Events.JUMPSCARE:
			var jumpscare_scene : PackedScene = load("res://ui/jumpscare.tscn") 
			var jumpscare = jumpscare_scene.instantiate()
			can_move = false
			jumpscare_happening = true
			seconds_timer.paused = true
			moon_bee_timer.paused = true
			if deaf_playthrough:
				jumpscare.mute_jumpscare = true
			else:
				jumpscare.mute_jumpscare = false
			
			jumpscare.volume = linear_to_db(sound_slider.value) + sound_volumes["jumpscare_sfx"]
			level.add_child(jumpscare)
			await jumpscare.audio.finished
			can_move = true
			seconds_timer.paused = false
			moon_bee_timer.paused = false
			jumpscare_happening = false
			selected_tile.event = selected_tile.Events.NONE
		selected_tile.Events.SPAWN_BEES:
			var moon_bee_scene : PackedScene = load("res://entities/moon_bee/moon_bee.tscn")
			for tile in tiles:
				if tile.button_id == 2:
					var moon_bee = moon_bee_scene.instantiate()
					moon_bee.initial_coords = tile.coords
					moon_bee.initial_facing = moon_bee.directions.DOWN
					moon_bee.global_position = tile.global_position
					level.entities.add_child(moon_bee)
				elif tile.button_id == 1 && !got_good_ending:
					var moon_bee = moon_bee_scene.instantiate()
					moon_bee.initial_coords = tile.coords
					moon_bee.initial_facing = moon_bee.directions.UP
					moon_bee.global_position = tile.global_position
					level.entities.add_child(moon_bee)
			level.moon_bees = get_tree().get_nodes_in_group("Moon Bee")
			moon_bees = level.moon_bees
			selected_tile.event = selected_tile.Events.NONE
			selected_tile.initial_type = selected_tile.Types.PATH
			level_name_label.text = "Final Boss!!!"
			for moon_bee in moon_bees:
				moon_bee.coords = moon_bee.initial_coords
				moon_bee.facing = moon_bee.initial_facing
				if moon_bee.facing == moon_bee.directions.LEFT:
					moon_bee.sprite.flip_h = true
				else:
					moon_bee.sprite.flip_h = false

# Resets the game and timer to their default values.
func reset_game() -> void:
	curr_level = 23
	displayed_level_name = 0
	time_left = 60
	timer_label.text = str(time_left)
	seconds_timer.stop()
	seconds_timer.start(1)
	change_level()
	change_background(Backgrounds.MAZE)
	hide_screens()
	can_move = true
	player_just_died = false
	got_good_ending = false
	if beat_game:
		player.sprite.texture = load("res://assets/biblically_accurate_pixel_starby.png")

# Checks if the player has made a valid move.
func check_player_movement() -> Vector2i:
	var direction : Vector2i = Vector2i.ZERO
	
	if Input.is_action_pressed("move_left"): 
		direction = Vector2i.LEFT
	elif Input.is_action_pressed("move_right"): 
		direction = Vector2i.RIGHT
	elif Input.is_action_pressed("move_up"): 
		direction = Vector2i.UP
	elif Input.is_action_pressed("move_down"): 
		direction = Vector2i.DOWN
	
	if !madeline_mode_enabled && can_move:
		if Input.is_action_just_pressed("move_left"): return Vector2i.LEFT
		elif Input.is_action_just_pressed("move_right"): return Vector2i.RIGHT
		elif Input.is_action_just_pressed("move_up"): return Vector2i.UP
		elif Input.is_action_just_pressed("move_down"): return Vector2i.DOWN
		return Vector2i.ZERO
	
	if direction == Vector2i.ZERO:
		held_direction = Vector2i.ZERO
		madeline_timer.stop()
		if !player_just_died:
			can_move = true
		return Vector2i.ZERO
	
	if direction != held_direction:
		held_direction = direction
		can_move = false
		madeline_timer.start(MADELINE_MOVE_TIME)
		return direction
	
	if can_move:
		can_move = false
		madeline_timer.start(MADELINE_MOVE_TIME)
		return held_direction
	
	return Vector2i.ZERO

# Reset the movement cooldown for the player.
func _on_madeline_timer_timeout() -> void:
	if !player_just_died && !jumpscare_happening && !menu_showing:
		can_move = true

# Updates the previously selected volume to the current one upon starting the slider drag.
func _on_volume_slider_drag_started() -> void:
	last_volume = sound_slider.value

# Updates the volume of all sound effects upon moving the volume slider.
func _on_volume_slider_value_changed(value) -> void:
	if value == 0:
		deaf_playthrough = true
	else:
		deaf_playthrough = false

	sound_slider_label.text = str(snapped(value * 100, 1))
	for sound_name in sounds:
		sounds[sound_name].volume_db = linear_to_db(value) + sound_volumes[sound_name]

# Updates the previously selected volume to the current one, if the value changed.
func _on_volume_slider_drag_ended(value_changed: bool) -> void:
	if value_changed:
		last_volume = sound_slider.value

# Displays the win screen upon completing the final level.
func show_win_screen(score : int) -> void:
	var win_screen_scene : PackedScene = load("res://ui/win_screen.tscn")
	var win_screen = win_screen_scene.instantiate()
	menu_showing = true
	beat_game = true
	seconds_timer.stop()
	add_child(win_screen)
	win_screen.score_label.text = str(score)

# Displays the pause screen upon pressing the ESC key.
func show_pause_screen() -> void:
	var pause_screen_scene : PackedScene = load("res://ui/pause_screen.tscn")
	var pause_screen = pause_screen_scene.instantiate()
	menu_showing = true
	can_move = false
	seconds_timer.paused = true
	moon_bee_timer.paused = true
	madeline_timer.paused = true
	add_child(pause_screen)

# Hides the pause screen upon unpausing.
func try_hide_pause_screen() -> void:
	var pause_screen = get_tree().root.find_child("PauseScreen", true, false)
	if pause_screen:
		pause_screen.queue_free()
		menu_showing = false
		seconds_timer.paused = false
		moon_bee_timer.paused = false
		madeline_timer.paused = false

# Displays the lose screen upon running out of time.
func show_lose_screen() -> void:
	var lose_screen_scene : PackedScene = load("res://ui/lose_screen.tscn")
	var lose_screen = lose_screen_scene.instantiate()
	menu_showing = true
	seconds_timer.stop()
	moon_bee_timer.stop()
	add_child(lose_screen)

# Hides popup screens upon resetting the game.
func hide_screens() -> void:
	var screens = get_tree().get_nodes_in_group("Menu")
	menu_showing = false
	for screen in screens:
		screen.queue_free()

func get_tile(coords: Vector2i):
	var selectedTile: Tile
	for tile in tiles:
		if tile.coords == coords:
			selectedTile = tile
			break
	return selectedTile
