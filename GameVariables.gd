extends Node


const GAME_SCALE = .3
const SELECTION_MOTION = Vector2(0, -50) * GAME_SCALE
@onready var screenSize = get_viewport().get_visible_rect().size
enum SUITS {SPADE, HEART, CLUB, DIAMOND}
var revolution = false
var passThreshold = 3
const AI_WAIT_TIME = 1
const VALUE_ARRAY = [3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 1, 2, 14]

func _ready() -> void:
	pass
