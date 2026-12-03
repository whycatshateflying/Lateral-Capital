extends Node


@onready var CardManager: Node = $"../CardManager"
@onready var MainMenu: Node2D = $"../MainMenu"
@onready var GameManager: Node = $".."
var enemyHands = []
var ai_timer = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func valueEval(card1, card2): # Returns true if card1 is greater than or equal to card2
	if !card2:
		return true
	if card1.value == 14:
		return true
	if card2.value == 14:
		return false
		
	if !GameVariables.revolution:
		return GameVariables.VALUE_ARRAY.find(card1.value) >= GameVariables.VALUE_ARRAY.find(card2.value)
	return GameVariables.VALUE_ARRAY.find(card1.value) <= GameVariables.VALUE_ARRAY.find(card2.value)

func cardGroups(hand: Array) -> Dictionary: # To group cards by their value
	var groups = {}
	
	for card in hand: 
		if not groups.has(card.value):
			groups[card.value] = []
			
		groups[card.value].append(card)
	return groups

func canBeat(candidate, current) -> bool: # To check whether a candidate play beats a prior play
	if candidate.size() != current.size():
		return false
		
	return valueEval(candidate[0], current[0])
	
func generateMoves(hand: Array) -> Array: # To generate possible moves
	var moves = []
	var groups = cardGroups(hand)
	
	# Generating cards to play in singles, pairs, trios, and quads
	for value in groups:
		var cards = groups[value]
		
		for count in range(1, min(cards.size(), 4) + 1):
			moves.append(cards.slice(0, count))
			
	return moves

func legalEval(hand: Array, tableState: Dictionary) -> Array: # To filter out illegal moves
	var moves = generateMoves(hand)
	var legalMoves = []
	
	var currentTurn = tableState.get("cards", [])
	
	# If the table is empty, every move is legal
	if currentTurn.is_empty():
		return moves
	
	for move in moves:
		if canBeat(move, currentTurn):
			legalMoves.append(move)
			
	return legalMoves
	
func moveEval(move: Array, hand: Array) -> float: # To meticulously decide which move is best based on a scoring system
	var score = 0.0
	
	# Reward playing multiple cards
	score += move.size() * 20
	
	# Reward finishing the hand
	if move.size() == hand.size():
		score += 1000
		
	# Punish playing stronger cards
	var strength = GameVariables.VALUE_ARRAY.find(move[0].value)
	score -= strength * 3
	
	return score
# This function feels a bit basic in nature

func BestMove(enemyHand: Array, tableState: Dictionary) -> Array: # To finally find the best move
	var legalMoves = legalEval(enemyHand, tableState)
	
	# If no legal moves exist, pass
	if legalMoves.is_empty():
		GameVariables.passThreshold -= 1
		print(GameVariables.passThreshold)
		return []
		
	var bestMoveArray = []
	var bestScore = -INF
	
	for move in legalMoves:
		var score = moveEval(move, enemyHand)
		
		if score > bestScore:
			bestScore = score
			bestMoveArray = move
	return bestMoveArray

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
