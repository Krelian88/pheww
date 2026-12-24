class_name WeaponData
extends Resource

@export var display_name := ""
## The bullet scene this weapon fires.
@export var projectile: PackedScene
## Which bullet animation to play: "" (default), "triple" or "rapid".
@export var bullet_type := ""
@export var damage: int = 1
## One bullet per angle, in degrees. [0] = one straight shot.
@export var spread_angles: Array[float] = [0.0]
## True = hold Fire to keep shooting.
@export var automatic := false
## Seconds between shots while Fire is held (automatic weapons only).
@export var fire_rate := 0.12
## 0 = unlimited.
@export var max_ammo := 0
## HUD ammo bar for this weapon (only shown when max_ammo is above 0).
@export var ammo_bar_texture: Texture2D

@export_group("Sound")
@export var shot_sound: AudioStream
@export var pitch_min := 1.0
@export var pitch_max := 1.0
## False = don't restart the sound while it is still playing (rapid fire).
@export var restart_sound := true
