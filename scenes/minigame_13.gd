extends Node2D
@onready var themed_timer: Node2D = $Time 
@onready var matching: Sprite2D = $Match/matching
@onready var alienempty: Sprite2D = $Alienempty
var value = [0, 0, 0]
var current = [1, 1, 1]


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$TextureButton1.pressed.connect(func():
		$AudioStreamPlayer2D.play()
		current[0] += 1
		if current[0] == 4:
			current[0] = 1
		alienempty.find_child("alieneye").texture = load("res://minigame13/alieneye" + str(current[0]) +  ".png")
		check())
	$TextureButton4.pressed.connect(func():
		$AudioStreamPlayer2D.play()
		current[0] -= 1
		if current[0] == 0:
			current[0] = 3
		alienempty.find_child("alieneye").texture = load("res://minigame13/alieneye" + str(current[0]) +  ".png")
		check())
	$TextureButton3.pressed.connect(func():
		$AudioStreamPlayer2D.play()
		current[1] += 1
		if current[1] == 4:
			current[1] = 1
		alienempty.find_child("alienmouth").texture = load("res://minigame13/alienmouth" + str(current[1]) +  ".png")
		check())
	$TextureButton6.pressed.connect(func():
		$AudioStreamPlayer2D.play()
		current[1] -= 1
		if current[1] == 0:
			current[1] = 3
		alienempty.find_child("alienmouth").texture = load("res://minigame13/alienmouth" + str(current[1]) +  ".png")
		check())
	$TextureButton2.pressed.connect(func():
		$AudioStreamPlayer2D.play()
		current[2] += 1
		if current[2] == 4:
			current[2] = 1
		alienempty.find_child("aliennose").texture = load("res://minigame13/aliennose" + str(current[2]) +  ".png")
		check())
	$TextureButton5.pressed.connect(func():
		$AudioStreamPlayer2D.play()
		current[2] -= 1
		if current[2] == 0:
			current[2] = 3
		alienempty.find_child("aliennose").texture = load("res://minigame13/aliennose" + str(current[2]) +  ".png")
		check())
	value = [randi_range(1, 3), randi_range(1, 3), randi_range(1, 3)]
	matching.find_child("alieneye").texture = load("res://minigame13/alieneye" + str(value[0]) +  ".png")
	matching.find_child("alienmouth").texture = load("res://minigame13/alienmouth" + str(value[1]) +  ".png")
	matching.find_child("aliennose").texture = load("res://minigame13/aliennose" + str(value[2]) +  ".png")
	for i in range(6):
		find_child("TextureButton" + str(i + 1)).hide()
	while Transtition.transtitioning:
		await get_tree().process_frame
	if Global.difficulty == "Hell" or Global.difficulty == "Hard":
		await themed_timer.Timer(2.0 / Global.speed) #accessing a function from this node
		$Match.modulate = Color(0.0, 0.0, 0.0, 1.0)
	
	for i in range(6):
		find_child("TextureButton" + str(i + 1)).show()
	await themed_timer.Timer(10.0 / Global.speed) #accessing a function from this node
	if !Transtition.transtitioning:
		Global.lost = true
		Global.minigames_done -= 1 #go back a minigame
		Global.lives -= 1 # lose ur lives
		Transtition.trans("level_scene") # back to intermission

func check():
	print("didit!")
	if value == current:
		print("didit!")
		Transtition.trans("level_scene")
