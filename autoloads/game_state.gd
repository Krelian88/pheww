extends Node

# VARIABLES START HERE: **********************
var score: int = 0 # this run only
var coins: int = 0 # kept between runs until spent
# VARIABLES END ****************************


# FUNCTIONS START HERE: ************************
func reset() -> void:
	score = 0 # coins stay on purpose


## A fresh game from the main menu. Retry after dying only calls reset().
func start_new_game() -> void:
	reset()
	coins = 0


## Everything that goes into a save file.
func to_dict() -> Dictionary:
	return { "score": score, "coins": coins }


func from_dict(data: Dictionary) -> void:
	score = int(data.get("score", 0)) # JSON turns every number into a float
	coins = int(data.get("coins", 0))
# FUNCTIONS END ***********************
