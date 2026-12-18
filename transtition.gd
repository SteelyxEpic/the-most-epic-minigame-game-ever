extends Node2D

var tween: Tween
var transtitioning: bool
@onready var transtition: Sprite2D = $CanvasLayer/Transtition


func trans(scene: String, change_music_path = "res://alexguz-funk-amp-breakbeat-541097.mp3"):
	get_viewport().gui_disable_input = true
	if tween:
		tween.kill()
	transtition.position.x = 2100.0
	transtitioning = true
	if scene == "level_scene":
		if Global.test:
			scene = "tutorials"
		if Global.lost == true:
			print("s")
			$AudioStreamPlayer2D.play()
			await $AudioStreamPlayer2D.finished
	tween = create_tween()
	tween.tween_property(transtition, "position:x", 600, 1/Global.speed)
	await get_tree().create_timer(1/Global.speed).timeout
	if scene == "title_screen":
		if Global.data["achieve"]["minigames_played"] >= 20 :
			Global.new(0, 5) #infinity gamemode
		if Global.data["achieve"]["aliens_tapped"] >= 50:
			Global.new(0, 4) #alien gamemode
	Powerups.find_child("watch").disabled = not scene.contains("minigame")
	Powerups.find_child("skip").disabled = not scene.contains("minigame")
	Powerups.find_child("heart").disabled = not scene.contains("level_scene")
	get_tree().change_scene_to_file("res://scenes/"+ scene + ".tscn")
	tween.kill()
	tween = create_tween()
	tween.tween_property(transtition, "position:x", -900, 1/Global.speed)
	Music.change(change_music_path)
	await tween.finished
	transtition.position.x = 2100.0
	transtitioning = false
	get_viewport().gui_disable_input = false
	if scene == "title_screen":
		Acheivements.appear()
	
	
