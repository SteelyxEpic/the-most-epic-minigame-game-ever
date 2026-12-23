extends Node2D

var index = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$prev.pressed.connect(prev)
	$next.pressed.connect(next)
	$test.pressed.connect(test)
	$leave.pressed.connect(func():
		Transtition.trans("title_screen"))
	datachange()
	
func next():
	if index == len(Global.minigamesinfo) - 1:
		index = 0
	else:
		index += 1
	datachange()
func prev():
	if index ==  0:
		index = len(Global.minigamesinfo) - 1
	else:
		index -= 1
	datachange()
	
func datachange():
	if Global.data["minigameunlocked"].has(str(index + 1)):
		$title.text = Global.minigamesinfo[index]["name"]
		$desc.text = Global.minigamesinfo[index]["description"]
		$play.text = Global.minigamesinfo[index]["how_to_play"]
		$TextureRect.texture = load("res://minigameimages/" + str(index + 1) +  ".png")
		$test.disabled = false
	else:
		$title.text = "Not Unlocked!~"
		$desc.text = "Go play some more games to unlock it!~"
		$play.text = "-"
		$TextureRect.texture = null
		$test.disabled = true

func test():
	Global.test = true
	Global.speed = 1
	Global.difficulty = $OptionButton2.selected as Global.Difficulty
	Transtition.trans("minigame_" + str(index + 1))
