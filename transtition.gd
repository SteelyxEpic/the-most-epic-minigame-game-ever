extends Node2D

var tween: Tween
var transtitioning: bool
@onready var transtition: Sprite2D = $CanvasLayer/Transtition


func trans(scene: String):
	if tween:
		tween.kill()
	transtition.position.x = 2100.0
	transtitioning = true
	tween = create_tween()
	tween.tween_property(transtition, "position:x", 600, 1/Global.speed)
	await get_tree().create_timer(1/Global.speed).timeout
	if scene == "level_scene" and Global.test:
		scene = "tutorials"
	if scene == "title_screen":
		if Global.data["achieve"]["minigames_played"] >= 20 :
			Global.new(0, 5) #infinity gamemode
		if Global.data["achieve"]["aliens_tapped"] >= 50:
			Global.new(0, 4) #alien gamemode
		Acheivements.appear()
	Powerups.find_child("watch").disabled = not scene.contains("minigame")
	Powerups.find_child("skip").disabled = not scene.contains("minigame")
	Powerups.find_child("heart").disabled = not scene.contains("level_scene")
	await get_tree().change_scene_to_file("res://scenes/"+ scene + ".tscn")
	
	
	tween.kill()
	tween = create_tween()
	tween.tween_property(transtition, "position:x", -900, 1/Global.speed)
	await get_tree().create_timer(1/Global.speed).timeout
	#Music.add_to_button(get_tree().current_scene)
	transtition.position.x = 2100.0
	transtitioning = false
	
	
