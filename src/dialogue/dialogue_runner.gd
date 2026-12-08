class_name DialogueRunner
extends RefCounted

const CHARS_PER_SECOND := 40.0
const HOLD_TO_SKIP := 1.0

var lines: Array[DialogueLine]
var index: int
var shown: float
var done: bool
var held: float


func start(p_lines: Array[DialogueLine]) -> void:
    lines = p_lines
    index = 0
    shown = 0.0
    done = lines.is_empty()
    held = 0.0


func current() -> DialogueLine:
    return lines[index]


func visible_chars() -> int:
    return int(shown)


func is_typing() -> bool:
    return shown < current().text.length()


func update(delta: float) -> void:
    if done:
        return
    shown = minf(shown + delta * CHARS_PER_SECOND, current().text.length())


func advance() -> void:
    if done:
        return
    if is_typing():
        shown = current().text.length()
    elif index < lines.size() - 1:
        index += 1
        shown = 0.0
    else:
        done = true



func hold(delta: float, pressing: bool) -> void:
    if pressing:
        held += delta
        if held >= HOLD_TO_SKIP:
            skip()
    else:
        held = 0.0


func skip() -> void:
    done = true


func hold_progress() -> float:
    return held / HOLD_TO_SKIP

