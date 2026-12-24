class_name Powerup
extends Area2D

# The numbers are kept so existing pickup scenes keep their type.
enum Type { WEAPON = 0, HP_FILL = 2, GRENADE = 3 }

# VARIABLES START HERE: ****************************************
@export var type : Type = Type.WEAPON
## Only for WEAPON pickups: the weapon it gives.
@export var weapon: WeaponData
# VARIABLES END ******************************************

# FUNCTIONS START HERE: ****************************************
func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.take_powerup(type, weapon)
		queue_free()
# FUNCTIONS END **********************************************
