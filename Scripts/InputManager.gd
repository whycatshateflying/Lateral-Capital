extends Node

const SHORT_PRESS_DURATION = .116		# Below how many seconds is a "short" press?
const COLLISION_MASK_CARD = 1	# Bitmask for the card collider. Cards have a collision mask of 1, as opposed to other things like containers. Should always be 1
const COLLISION_MASK_CARD_CONTAINER = 2	# Bitmask for the cardContainer collider. CardContainers have a collision mask of 2, as opposed to other things like cards. Should always be 2
var mousePressTime: float			# Time, in sec, since the mouse started being pressed
@onready var CardManager: Node = $"../GameManager/CardManager"
@onready var GameManager: Node = $"../GameManager"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	mousePressTime = mousePressTime + delta

func _input(event) -> void:
	HandleMouseEvents(event)

# Handles mouse events specifically
func HandleMouseEvents(event):
	if !event is InputEventMouseButton:
		return
	if event.button_index == MOUSE_BUTTON_LEFT:
		HandleLeftClick(event)
	elif event.button_index == MOUSE_BUTTON_RIGHT: 
		HandleRightClick(event)
	elif event.button_index == MOUSE_BUTTON_MIDDLE:
		HandleMiddleClick(event)

func HandleLeftClick(event):
	var currentMousePos = get_viewport().get_mouse_position()	# Finds the mouse position rn instead of using mousePos cause otherwise it lags like half a frame
	var card = RaycastCheck(currentMousePos, COLLISION_MASK_CARD)
	if event.is_pressed():
		CardManager.OnMousePress(card)
	elif event.is_released():
		CardManager.OnMouseRelease(card)

func HandleMiddleClick(event):
	if !event.is_pressed():
		return
	var currentMousePos = get_viewport().get_mouse_position()
	var card = RaycastCheck(currentMousePos, COLLISION_MASK_CARD)
	if card:
		CardManager.FlipCard(card)
	#var currentMousePos = get_viewport().get_mouse_position()	# Finds the mouse position rn instead of using mousePos cause otherwise it lags like half a frame
	#var containerBelowMouse = RaycastCheck(currentMousePos, COLLISION_MASK_CARD_CONTAINER)
	#if containerBelowMouse:
		#containerBelowMouse.Shuffle()

func HandleRightClick(event):
	if !event.is_pressed():
		return
	var currentMousePos = get_viewport().get_mouse_position()	# Finds the mouse position rn instead of using mousePos cause otherwise it lags like half a frame
	var newCard = CardManager.CreateCard(currentMousePos)
	var containerBelowMouse = RaycastCheck(currentMousePos, COLLISION_MASK_CARD_CONTAINER)
	if containerBelowMouse:
		containerBelowMouse.TryAddCard(newCard)

# Returns the first card the mouse is over, by z axis
func RaycastCheck(pos, mask):
	var space_state = get_viewport().world_2d.direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = pos
	parameters.collide_with_areas = true;
	parameters.collision_mask = mask
	
	var result = space_state.intersect_point(parameters)
	return GetCardWithHighestZ(result)

# Given a list of Area2Ds (of cards), return the ->card<- containing it with the highest Z index. Returns null if the list is empty
func GetCardWithHighestZ(cards):
	if (!cards or cards.size() == 0):
		return null
	var highest = cards[0]
	for card in cards:
		if card != highest && card.collider.get_parent().z_index == highest.collider.get_parent().z_index:
			push_warning("z index collision with " + highest.collider.get_parent().name + " and " + card.collider.get_parent().name + " at z index " + str(highest.collider.get_parent().z_index))
		if card.collider.get_parent().z_index > highest.collider.get_parent().z_index:
			highest = card
	return highest.collider.get_parent()


func _on_play_button_pressed() -> void:
	GameManager.GoToPlay()
	GameManager.StartGame()

func _on_exit_pressed() -> void:
	GameManager.QuitGame()

func _on_credits_button_pressed() -> void:
	GameManager.GoToCredits()

func _on_back_from_credits_pressed() -> void:
	GameManager.GoToMainMenu()

func _on_open_menu_button_pressed() -> void:
	GameManager.GoToMainMenu()

func _on_play_cards_button_pressed() -> void:
	if GameManager.gameState == GameManager.GAME_STATES.AWAITING_PLAYER and CardManager.cardsSelected.size():
		GameManager.PlaceCards(CardManager.cardsSelected)
		GameManager.SetGameState(GameManager.GAME_STATES.AI)

func _on_pass_turn_button_pressed() -> void:
	if GameManager.gameState == GameManager.GAME_STATES.AWAITING_PLAYER:
		GameManager.SetGameState(GameManager.GAME_STATES.AI)
		GameVariables.passThreshold -= 1
		#print(GameVariables.passThreshold)
