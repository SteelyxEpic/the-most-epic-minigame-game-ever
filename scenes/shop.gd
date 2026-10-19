extends Node2D

var info:Dictionary = {
	"Skip":[7,"Alter reality; trick the minigame!"],"Watch":[4,"Ever heard of time freeze?"],"Heart":[5,"Weaving a new heart, one heart at a time!"]
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$coin2.get_node("RichTextLabel").text = "x"+str(int(Global.data["coins"]))
	$leave.pressed.connect(func():
		Transtition.trans("title_screen"))
	for i in [$Skip, $Watch, $Heart]:
		var temp = i.position.y
		var tempscale = i.scale
		i.mouse_entered.connect(func():
			$title.text = i.name
			$coin.text = str(info[i.name][0])
			$desc.text = info[i.name][1]
			$amount.text = "You have: " + str(int(Global.data["powerups"][i.name.to_lower()]))
			var tween:Tween = create_tween()
			tween.tween_property(i, "position:y", temp - 20, 0.5))
		i.mouse_exited.connect(func():
			var tween:Tween = create_tween()
			tween.tween_property(i, "position:y", temp, 0.5))
		i.button_down.connect(func():
			if Global.data["coins"] >= info[i.name][0]:
				i.scale = tempscale * 0.8
			else:
				i.modulate = Color(1.0, 1.0, 1.0, 0.541))
		i.button_up.connect(func():
			i.modulate = Color(1.0, 1.0, 1.0, 1)
			i.scale = tempscale)
		i.pressed.connect(func():
			if Global.data["coins"] >= info[i.name][0]:
				Global.data["powerups"][i.name.to_lower()] += 1
				Global.data["coins"] -= info[i.name][0]
				$coin2.get_node("RichTextLabel").text = "x"+str(int(Global.data["coins"]))
				$amount.text = "You have: " + str(int(Global.data["powerups"][i.name.to_lower()])))
