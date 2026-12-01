extends Node

@onready var CardManager: Node = $"../CardManager"
@onready var MainMenu: Node2D = $"../MainMenu"
@onready var GameManager: Node = $".."
var enemyHands = []
var ai_timer = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func ReturnBestMove(enemyHand):
	if enemyHand.size() == 0:
		return []
	return [enemyHand[0]]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
