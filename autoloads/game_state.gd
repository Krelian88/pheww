extends Node

# VARIABLES START HERE: **********************
var score: int = 0
# VARIABLES END ****************************


# FUNCTIONS START HERE: ************************
func reset() -> void:
	score = 0


## Everything that goes into a save file.
func to_dict() -> Dictionary:
	return { "score": score }


func from_dict(data: Dictionary) -> void:
	score = int(data.get("score", 0)) # JSON turns every number into a float
# FUNCTIONS END ***********************
