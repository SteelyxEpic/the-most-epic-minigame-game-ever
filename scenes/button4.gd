extends TextureButton

@onready var arrow:Sprite2D = $"../../Arrow"
@onready var minigame:Node2D = $"../.."
var clr

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	clr  = Color(randf(), randf(), randf(), 1.0)
	self_modulate = clr
	pressed.connect(press)
	mouse_entered.connect(func():
		self_modulate = clr + Color(0.1, 0.1, 0.1, 1.0))
	mouse_exited.connect(func():
		self_modulate = clr)

func press():
	Global.emit_signal("minigame4",name.to_int())
	
