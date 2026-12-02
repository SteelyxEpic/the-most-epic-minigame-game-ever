extends Node2D
@onready var TIMER: Timer = $Timer
@onready var clock: TextureProgressBar = $TextureProgressBar

var time : float
var initialtime : float
var cont: bool = true
var stop: bool = false
var tween:Tween
var temptween:Tween
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.watch.connect(func():
		if not stop:
			TIMER.stop()
		)
	TIMER.timeout.connect(increase)


func increase():
	if cont:
		time -= 0.1
		
		var temp = remap(time, 0, initialtime, 360, 0)
		if temp > 270:
			if not tween:
				$AudioStreamPlayer2D.volume_db = 2
				$AudioStreamPlayer2D.pitch_scale = 1.2
				tween = create_tween()
				temptween = create_tween()
				tween.set_loops()
				temptween.set_loops()
				temptween.tween_property(clock, "modulate", Color(1.0, 0.0, 0.0, 1.0), 0.4)
				temptween.tween_property(clock, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.2)
				tween.tween_property(clock, "scale", Vector2(1.05, 1.05), 0.3)
				tween.tween_property(clock, "scale", Vector2(1, 1), 0.3)
		else:
			clock.modulate = Color(1.0, 1.0, 1.0, 1.0)
		clock.value = temp
		clock.get_node("TextureRect").rotation_degrees = temp
		
	
func Timer(start_time: float, require = false): # making a new function for timer countdown!
	$AudioStreamPlayer2D.play()
	if tween:
		tween.stop()
		temptween.stop()
	clock.modulate = Color(1.0, 1.0, 1.0, 1.0)
	$AudioStreamPlayer2D.volume_db = 1
	$AudioStreamPlayer2D.pitch_scale = 1
	TIMER.start()
	stop = require
	initialtime = start_time
	time = start_time
	while time > 0 && !Transtition.transtitioning:
		await get_tree().process_frame
	TIMER.stop()
	$AudioStreamPlayer2D.stop()
	return
