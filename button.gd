extends Node2D

@onready var gearanim:AnimationPlayer = $Gear/AnimationPlayer
@onready var gear:Sprite2D = $Gear
@onready var traveller:Sprite2D = $Traveller
@onready var travelleranim:AnimationPlayer = $Traveller/AnimationPlayer
@onready var achieve:TextureButton = $acheivements
@onready var shop:TextureButton = $shop
@onready var buttoncontainer: VBoxContainer = $VBoxContainer

var current_tween: Tween
var play_tween: Tween
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Music.add_to_button(self)
	$Button4.pressed.connect(func():
		Transtition.trans("tutorials"))
	for i in [achieve, shop]:
		i.find_child("AnimationPlayer").play("thorpy")
		i.mouse_entered.connect(func():
			i.scale += Vector2(0.1, 0.1)
			i.find_child("Th").show())
		i.mouse_exited.connect(func():
			i.scale -= Vector2(0.1, 0.1)
			i.find_child("Th").hide())
		i.button_down.connect(func():
			i.scale -= Vector2(0.05, 0.05)
			)
		i.button_up.connect(func():
			i.scale += Vector2(0.05, 0.05)
			)
	shop.pressed.connect(func():
		Transtition.trans("shop"))
	achieve.pressed.connect(func():
		Transtition.trans("achievements"))

func delete():
	Global.override()
	get_tree().reload_current_scene()
func _on_button_3_pressed() -> void:
	Global.speed = 1
	Global.test = false
	Global.lives = 5
	Global.lost = false
	Global.minigames_done = 0
	for i in buttoncontainer.get_children():
		i.disabled = true
	Transtition.trans("modeselect")


func _on_button_pressed() -> void:
	get_tree().quit()


func _on_button_2_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")



func _on_button_2_mouse_entered():
	if current_tween:
		current_tween.kill()

	gearanim.play("gearspin")
	current_tween = create_tween()
	current_tween.tween_property(gear, "global_position:x", 975, 0.5)

func _on_button_2_mouse_exited():
	if current_tween:
		current_tween.kill()

	current_tween = create_tween()
	current_tween.tween_property(gear, "global_position:x", 1400, 0.5)


func _on_button_3_mouse_entered() -> void:
	if play_tween:
		play_tween.kill()
	travelleranim.play("hover")
	play_tween = create_tween()
	play_tween.tween_property(traveller, "global_position:x", 150, 0.5)


func _on_button_3_mouse_exited() -> void:
	if play_tween:
		play_tween.kill()
	play_tween = create_tween()
	play_tween.tween_property(traveller, "global_position:x", -260, 0.5)


func rusure() -> void:
	$rusure.show()


func changedmymind() -> void:
	$rusure.hide()
