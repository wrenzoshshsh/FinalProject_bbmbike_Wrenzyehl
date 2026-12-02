extends CanvasLayer

@onready var score_label: Label = $MarginContainer/HBoxContainer/ScoreLabel
@onready var coins_label: Label = $MarginContainer/HBoxContainer/CoinsLabel

@onready var center_container: CenterContainer = $CenterContainer
@onready var panel: Panel = $CenterContainer/Panel
@onready var center_label: Label = $CenterContainer/Panel/Label

var score: int = 0
var coins: int = 0


func _ready():
	# Hide center panel at the start
	center_container.hide()

	update_score()
	update_coins()


func update_score():
	score_label.text = "Score: " + str(score)


func update_coins():
	coins_label.text = "Coins: " + str(coins)


func add_score(amount: int):
	score += amount
	update_score()


func add_coin():
	coins += 1
	update_coins()


func show_message(message: String):
	center_container.show()
	center_label.text = message


func hide_message():
	center_container.hide()


func game_over():
	show_message("GAME OVER")
