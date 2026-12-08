extends Node

@onready var box: DialogueBox = $DialogueBox

func _ready() -> void:
	var enosh := Speaker.make("Enosh")
	var ben := Speaker.make("Ben")
	var falas: Array[DialogueLine] = [DialogueLine.make(enosh, "Hello, world!"), DialogueLine.make(ben, "This is a test."), DialogueLine.make(enosh, "Goodbye!")]
	await box.play(falas)
	print ("Dialogue finished!")