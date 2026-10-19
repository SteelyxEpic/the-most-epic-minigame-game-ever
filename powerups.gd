extends Node2D
@onready var skip: TextureButton = $canvas/skip
@onready var heart: TextureButton = $canvas/heart
@onready var watch: TextureButton = $canvas/watch


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in [skip, heart, watch]:
		var temp = i.position.y
		var tempscale = i.scale
		i.mouse_entered.connect(func():
			var tween:Tween = create_tween()
			tween.tween_property(i, "position:y", temp - 20, 0.5))
		i.mouse_exited.connect(func():
			var tween:Tween = create_tween()
			tween.tween_property(i, "position:y", temp, 0.5))
		i.button_down.connect(func():
			i.scale = tempscale * 0.8)
		i.button_up.connect(func():
			i.scale = tempscale)
		i.pressed.connect(func():
			if Global.data["powerups"][i.name] > 0:
				Global.emit_signal(i.name)
				Global.data["powerups"][i.name] -= 1
				i.get_child(0).text = str(int(Global.data["powerups"][i.name])))
		i.visibility_changed.connect(func():
			i.get_child(0).text = str(int(Global.data["powerups"][i.name])))
