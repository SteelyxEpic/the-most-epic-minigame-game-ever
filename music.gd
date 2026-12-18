extends Node2D
var current
const HOVER_SOUND = preload("res://kock.mp3")
const CLICK_SOUND = preload("res://dop.mp3")
var hover_player: AudioStreamPlayer
@onready var music: AudioStreamPlayer2D = $music


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		_connect_button(node)

func _connect_buttons_in_tree(root: Node) -> void:
	for child in root.get_children():
		if child is BaseButton:
			_connect_button(child)
		_connect_buttons_in_tree(child)

func _connect_button(button: BaseButton) -> void:
	if not button.mouse_entered.is_connected(_on_button_hovered):
		button.mouse_entered.connect(_on_button_hovered.bind(button))
	if not button.pressed.is_connected(_on_button_pressed):
		button.pressed.connect(_on_button_pressed.bind(button))

func _on_button_hovered(button: BaseButton) -> void:
	if not button.disabled:
		hover_player.stream = HOVER_SOUND
		hover_player.play()
func _on_button_pressed(button: BaseButton) -> void:
	if not button.disabled:
		hover_player.stream = CLICK_SOUND
		hover_player.play()

	
func _ready() -> void:
	_update_bus_volume("SFX", Global.data["Settings"]["SFX"])
	_update_bus_volume("Music", Global.data["Settings"]["Music"])
	hover_player = AudioStreamPlayer.new()
	hover_player.bus = "SFX" 
	add_child(hover_player)
	_connect_buttons_in_tree(get_tree().root)
	get_tree().node_added.connect(_on_node_added)
	
func _update_bus_volume(names, value) -> void:
	# Find the index position of the "SFX" bus
	var bus_index = AudioServer.get_bus_index(names)
	
	# Convert the linear 0.0 - 1.0 value into decibels
	var db_volume = linear_to_db(value)
	
	# Apply the new decibel volume to the SFX bus
	AudioServer.set_bus_volume_db(bus_index, db_volume)

func change(path):
	var next = load(path)
	if not music.stream == next:
		var tween = create_tween()
		tween.tween_property(music, "volume_linear", 10**-8, 1)
		await tween.finished
		music.stream = next
		music.play()
		tween = create_tween()
		tween.tween_property(music, "volume_linear", db_to_linear(-20.0), 1)
