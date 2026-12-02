extends Node2D

const SHOWN_X := 900.0
const HIDDEN_X := 1500.0
const BASE_SCALE := Vector2(0.46679688, 0.4453125)
const HOLD_TIME := 2.5
const WOOSH := preload("res://woosh.mp3")
const DING := preload("res://liecio-collect-points-190037.mp3")

var alerts:Array[String]

func appear():
	for i in alerts:
		await _show_alert(i)
	alerts = []

func _show_alert(message: String) -> void:
	var notif: Sprite2D = $Notif
	$Notif/RichTextLabel.text = message

	notif.position.x = HIDDEN_X
	notif.scale = BASE_SCALE * 0.5
	notif.rotation = deg_to_rad(10)
	notif.modulate = Color(2.2, 2.2, 2.2, 1.0)
	notif.show()
	_play(WOOSH, 1.2)

	var slide := create_tween().set_parallel(true)
	slide.tween_property(notif, "position:x", SHOWN_X, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	slide.tween_property(notif, "scale", BASE_SCALE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	slide.tween_property(notif, "rotation", 0.0, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	slide.tween_property(notif, "modulate", Color.WHITE, 0.4).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.3).timeout
	_play(DING, 1.0)

	var punch := create_tween()
	punch.tween_property(notif, "scale", BASE_SCALE * 1.12, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	punch.tween_property(notif, "scale", BASE_SCALE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	await slide.finished

	await get_tree().create_timer(HOLD_TIME).timeout

	var leave := create_tween()
	leave.tween_property(notif, "position:x", SHOWN_X - 30.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	leave.tween_property(notif, "position:x", HIDDEN_X, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await leave.finished
	notif.hide()

func _play(stream: AudioStream, pitch: float) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_linear = 0.7
	player.bus = &"SFX"
	player.pitch_scale = pitch
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
