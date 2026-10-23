extends Node2D

@onready var button:TextureButton = $TextureButton

@export var rotations: float = -200
@export var index: int = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	button.pressed.connect(press)

func press():
	$AudioStreamPlayer2D.play()
	Global.data["achieve"]["levers_flicked"] += 1
	if button.rotation == rotations * 2:
		button.rotation = 0
	else:
		button.rotation += rotations
	Global.emit_signal("minigame5", index, button.rotation/(rotations))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
