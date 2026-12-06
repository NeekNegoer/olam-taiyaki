class_name ClashStage
extends Node2D

signal finished

const SPARK_DELAY := 0.12
const ROUND_PAUSE := 0.35

var speed: float = 1.0
var playing: bool = false

@onready var camera: CameraFx = $Camera
@onready var fighter_a: Fighter = $FighterA
@onready var fighter_b: Fighter = $FighterB


func play(result: ClashResult) -> void:
	if playing:
		return
	playing = true
	var steps := ClashTimeline.build(result)
	for step in steps:
		match step["type"]:
			"round":
				var rodada: Dictionary = result.rounds[step["index"]]
				fighter_a.show_sparks(rodada["lit_a"].size())
				fighter_b.show_sparks(rodada["lit_b"].size())
			"spark":
				var faisca := _fighter(step["side"]).spark(step["slot"])
				if step["lit"]:
					faisca.ignite()
				else:
					faisca.snuff()
				await _wait(SPARK_DELAY)
			"resolve":
				var perdedor: int = step["loser"]
				fighter_a.lunge()
				await fighter_b.lunge()
				camera.punch()
				if perdedor == 0:
					fighter_a.flash()
					await fighter_a.recoil()
				elif perdedor == 1:
					fighter_b.flash()
					await fighter_b.recoil()
				fighter_a.return_home()
				await fighter_b.return_home()
				await _wait(ROUND_PAUSE)
			"winner":
				var vencedor: int = step["side"]
				var perdedor: int = 1 - vencedor
				_fighter(vencedor).show_sparks(result.hits.size())
				_fighter(perdedor).show_sparks(0)
				await _wait(ROUND_PAUSE)
			"hit":
				var vencedor: int = step["side"]
				var perdedor: int = 1 - vencedor
				await _fighter(vencedor).lunge()
				_fighter(vencedor).spark(step["index"]).ignite()
				_fighter(perdedor).flash()
				camera.shake()
				await HitStop.freeze(get_tree())
				_fighter(vencedor).return_home()
				await _fighter(perdedor).recoil()
	playing = false
	finished.emit()


func _fighter(side: int) -> Fighter:
	return fighter_a if side == 0 else fighter_b


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds / speed).timeout


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var a := SkillData.make(&"golpe", 4, 3, 2, SkillData.Stone.RED)
		var b := SkillData.make(&"garra", 3, 4, 2, SkillData.Stone.YELLOW)
		play(Clash.resolve(a, 0, b, 0, rng))
