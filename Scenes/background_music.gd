extends AudioStreamPlayer

@onready var MENU_TRACK = preload("res://Assets/Music/MenuBackgroundMusic.mp3")
@onready var DUNGEON_TRACK = ""
@onready var SHOP_TRACK = ""
@onready var VICTORY_TRACK = ""
@onready var GAME_OVER_TRACK = ""

var current_track = MENU_TRACK

func _ready() -> void:
	change_music()

func change_music() -> void:
	if stream == current_track && self.playing:
		return
	stream = current_track
	stream.play()
