extends Node

@onready var CardManager: Node = $CardManager
@onready var MainMenu: Node2D = $MainMenu
@onready var EnemyManager: Node = $EnemyManager
@onready var MainButtons: VBoxContainer = $MainMenu/MainButtons
@onready var Credits: VBoxContainer = $MainMenu/Credits
@onready var OpenMenuButton: TextureButton = $OpenMenuButton
@onready var PlayCardsButton: TextureButton = $PlayCardsButton
@onready var PassTurnButton: TextureButton = $PassTurnButton
@onready var Title: TextureRect = $MainMenu/Title
@onready var LastHandPlayed: Label = $"../LastHandPlayed"
@onready var NoTableBackground: TextureRect = $"../NoTableBackground"
@onready var TableBackground: TextureRect = $"../TableBackground"
const CARD_SCENE = preload("uid://cgqekym10df1u")
const CARD_CONTAINER_SCENE = preload("uid://vmpq4admagaw")
enum GAME_STATES {INACTIVE, AWAITING_PLAYER, AI}
var gameState: int = GAME_STATES.INACTIVE
var handCount = 14 # Number of cards in hand
var playerHand = []
var discardPile
var lastHand = []
var enemyHandsQueue = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GoToMainMenu()

func _process(delta: float) -> void:
	if gameState == GAME_STATES.INACTIVE:
		return
	if gameState == GAME_STATES.AWAITING_PLAYER:
		if GameVariables.passThreshold == 0:
			ClearDiscardPile()
		if playerHand.cardsInContainer.size() == 0:
			SetGameState(GAME_STATES.AI)
			#print("Player hand is empty!")
		#print("Awaiting player...")
		return
	if EnemyManager.ai_timer > 0:
		if GameVariables.passThreshold == 0:
			ClearDiscardPile()
		#print("Waiting for ai timer! now at " + str(EnemyManager.ai_timer))
		EnemyManager.ai_timer -= delta
		return
	if enemyHandsQueue.size() == 0:
		if GameVariables.passThreshold == 0:
			ClearDiscardPile()
		SetGameState(GAME_STATES.AWAITING_PLAYER)
		return

	var intendedHand = EnemyManager.BestMove(enemyHandsQueue[0].cardsInContainer, {"cards" = lastHand})
	enemyHandsQueue.remove_at(0)
	if intendedHand.size() == 0:
		return
	EnemyManager.ai_timer = GameVariables.AI_WAIT_TIME
	PlaceCards(intendedHand)

# Instantiate cards and add them to a cardContainer acting as the player hand
func SetupCards():
	var newCard
	for i in range(13):		# i starts at 0 and increases by 1 till exclusive hitting the end of 14
		for j in range(GameVariables.SUITS.size()):
			newCard = CardManager.CreateCard(GameVariables.screenSize, i+1, j)
			print ("created " + newCard.name + "! It's a " + CardManager.CardToString(newCard))
	newCard = CardManager.CreateCard(GameVariables.screenSize, 14, GameVariables.SUITS.SPADE)
	print ("created " + newCard.name + "! It's a " + CardManager.CardToString(newCard))
	newCard = CardManager.CreateCard(GameVariables.screenSize, 14, GameVariables.SUITS.HEART)
	print ("created " + newCard.name + "! It's a " + CardManager.CardToString(newCard))
	CardManager.allCards.shuffle()
	var count = 0 
	var handArrays = [[], [], [], []]
	while count < CardManager.allCards.size():
		handArrays[count%4].append(CardManager.allCards[count])
		count += 1
	CardManager.UpdateAllZIndexes()
	
	
	playerHand = CARD_CONTAINER_SCENE.instantiate()
	CardManager.add_child(playerHand)
	playerHand.Setup({"name" = "Player Hand", 
					"position" = Vector2(GameVariables.screenSize.x/2, GameVariables.screenSize.y - playerHand.GetHeight()/2),
					"maxCardsInSelf" = handCount,
					"preStock" = handArrays[0],
					"scaleSelfX" = true,
					"scale" = .2,})
	
	var enemyHand1 = CARD_CONTAINER_SCENE.instantiate()
	CardManager.add_child(enemyHand1)
	enemyHand1.Setup({"name" = "Enemy Hand 1",
					"position" = Vector2(enemyHand1.GetHeight()/2, GameVariables.screenSize.y/2-100),
					"maxCardsInSelf" = handCount,
					"rotation" = PI/2,
					"canSelectCardsIn" = false,
					"preStock" = handArrays[1],
					"faceDown" = true})

	var enemyHand2 = CARD_CONTAINER_SCENE.instantiate()
	CardManager.add_child(enemyHand2)
	enemyHand2.Setup({"name" = "Enemy Hand 2",
					"position" = Vector2(GameVariables.screenSize.x/2, enemyHand2.GetHeight()/2),
					"maxCardsInSelf" = handCount,
					"rotation" = PI,
					"canSelectCardsIn" = false,
					"preStock" = handArrays[2],
					"faceDown" = true})
	
	var enemyHand3 = CARD_CONTAINER_SCENE.instantiate()
	CardManager.add_child(enemyHand3)
	enemyHand3.Setup({"name" = "Enemy Hand 3",
					"position" = Vector2(GameVariables.screenSize.x - enemyHand3.GetHeight()/2, GameVariables.screenSize.y/2-100),
					"maxCardsInSelf" = handCount,
					"rotation" = 3*PI/2,
					"canSelectCardsIn" = false,
					"preStock" = handArrays[3],
					"faceDown" = true})
	
	EnemyManager.enemyHands.append_array([enemyHand1, enemyHand2, enemyHand3])
	
	discardPile = CARD_CONTAINER_SCENE.instantiate()
	discardPile.scale.x = 1
	CardManager.add_child(discardPile)
	discardPile.Setup({"name" = "Discard Pile",
					"position" = Vector2(GameVariables.screenSize.x/2, GameVariables.screenSize.y/2 - discardPile.GetHeight()/2),
					"maxCardsInSelf" = 52,
					"canSelectCardsIn" = false,
					"pile" = true,
					"scaleSelfX" = false,
					"scale" = .1,
					"visible" = true,})

func ClearDiscardPile():
	GameVariables.passThreshold = 3
	var count = discardPile.cardsInContainer.size()
	while discardPile.cardsInContainer.size() > 0 && count > 0:
		CardManager.UnloadCard(discardPile.cardsInContainer[0])
	lastHand = []
	LastHandPlayed.text = ""

func HandToString(hand):
	if hand.size() == 0 or hand.size() > 4:
		return ""
	var finalString = ""
	finalString += ["One of a kind", "Two of a kind", "Three of a kind", "Four of a kind"][hand.size() - 1]
	finalString += " "
	finalString += ["Ace", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten", "Jack", "Queen", "King", "Joker"][hand[0].value - 1]
	finalString += "s"
	return finalString

func SetGameState(newGameState):
	if newGameState == GAME_STATES.AI:
		EnemyManager.ai_timer = GameVariables.AI_WAIT_TIME
		enemyHandsQueue.append_array(EnemyManager.enemyHands)
	gameState = newGameState

func ResetGameVariables():
	lastHand = []
	LastHandPlayed.text = ""
	GameVariables.revolution = false
	SetGameState(GAME_STATES.INACTIVE)
	enemyHandsQueue = []
	EnemyManager.enemyHands = []

# Hide everything, remove cards/cardContainers from existence
func Cleanup():
	CleanupGame()
	TableVisibility(false)
	TitleVisibility(false)
	MainButtonsVisibility(false)
	CreditsVisibility(false)
	ToMenuButtonVisibility(false)
	PlayCardsButtonVisibility(false)
	PassTurnButtonVisibility(false)
	LastHandPlayedVisibility(false)

func CleanupGame():
	var allCardsCopy = CardManager.allCards
	var count = allCardsCopy.size()
	while allCardsCopy.size() > 0 && count > 0:
		CardManager.UnloadCard(allCardsCopy[0])
		count -= 1
	for card in CardManager.allCards:
		push_error("Could not unload " + card.name + "!")
	ResetGameVariables()
	
	var allCardContainersCopy = CardManager.allCardContainers
	count = allCardContainersCopy.size()
	while allCardContainersCopy.size() > 0 && count>0:
		CardManager.UnloadCardContainer(allCardContainersCopy[0])
		count -= 1
	for container in CardManager.allCardContainers:
		push_error("Could not unload " + container.name + "!")
	playerHand = null
	discardPile = null

func StartGame():
	SetGameState(GAME_STATES.AWAITING_PLAYER)

func GoToMainMenu():
	Cleanup()
	MainButtonsVisibility(true)
	TitleVisibility(true)

func GoToPlay():
	Cleanup()
	ToMenuButtonVisibility(true)
	PlayCardsButtonVisibility(true)
	PassTurnButtonVisibility(true)
	LastHandPlayedVisibility(true)
	TableVisibility(true)
	SetupCards()

func GoToCredits():
	Cleanup()
	CreditsVisibility(true)

func QuitGame():
	get_tree().quit()

func PlaceCards(cards):
	var cardsCopy = cards.duplicate()
	if !CheckViableHand(cardsCopy):
		for card in cardsCopy:
			CardManager.SelectCard(card, false)
		return
	lastHand = cards.duplicate()
	LastHandPlayed.text = HandToString(lastHand)
	print(cardsCopy)
	for card in cardsCopy:
		CardManager.SelectCard(card, false)
		card.inContainer.DrawCardToContainer(discardPile, card)

func CheckViableHand(_cards):
	return true

func MainButtonsVisibility(visible):
	MainButtons.visible = visible

func ToMenuButtonVisibility(visible):
	OpenMenuButton.visible = visible

func CreditsVisibility(visible):
	Credits.visible = visible

func TitleVisibility(visible):
	Title.visible = visible

func PlayCardsButtonVisibility(visible):
	PlayCardsButton.visible = visible

func PassTurnButtonVisibility(visible):
	PassTurnButton.visible = visible

func LastHandPlayedVisibility(visible):
	LastHandPlayed.visible = visible

func TableVisibility(visible):
	TableBackground.visible = visible
	NoTableBackground.visible = !visible
