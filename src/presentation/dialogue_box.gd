class_name DialogueBox
extends CanvasLayer

signal finished

@onready var portrait_bg: ColorRect = %PortraitBG
@onready var portrait: TextureRect = %Portrait
@onready var initial: Label = %Initial
@onready var name_label: Label = %NameLabel
@onready var text_label: RichTextLabel = %Text
@onready var skip_button: Button = %SkipButton
@onready var skip_ring: SkipRing = %SkipRing

var runner := DialogueRunner.new()
var holding_button := false


func _ready() -> void:
	visible = false
	skip_button.button_down.connect(_on_skip_down)
	skip_button.button_up.connect(_on_skip_up)


func _on_skip_down() -> void:
	holding_button = true


func _on_skip_up() -> void:
	holding_button = false


func play(lines: Array[DialogueLine]) -> void:
	runner.start(lines)
	visible = true
	await finished


func _process(delta: float) -> void:
	if not visible:
		return
	runner.update(delta)
	runner.hold(delta, holding_button or Input.is_action_pressed("ui_accept"))
	if runner.done:
		visible = false
		finished.emit()
		return
	_refresh()


func _refresh() -> void:
	var line := runner.current()
	name_label.text = line.speaker.display_name
	text_label.text = line.text
	text_label.visible_characters = runner.visible_chars()
	initial.text = line.speaker.display_name.left(1)
	portrait.texture = line.speaker.portrait
	skip_ring.progress = runner.hold_progress()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		runner.advance()
	elif event.is_action_pressed("ui_accept"):
		runner.advance()
