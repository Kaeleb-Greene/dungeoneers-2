extends AudioStreamPlayer

@onready var MENU_TRACK = preload("res://Assets/Music/MenuBackgroundMusic.mp3")
@onready var DUNGEON_TRACK = preload("res://Assets/Music/DungeonBackgroundMusic.mp3")
@onready var SHOP_TRACK = ""
@onready var VICTORY_TRACK = ""
@onready var GAME_OVER_TRACK = ""

func change_music(new_track: String) -> void:
	if new_track == null:
		return
	match new_track:
		"dungeon":
			if stream != DUNGEON_TRACK:
				stream = DUNGEON_TRACK
		"menu":
			if stream != MENU_TRACK:
				stream = MENU_TRACK
		
	play()
