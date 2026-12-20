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


func play(result: ClashResult, a: SkillData, b: SkillData) -> void:
	if playing:
		return
	playing = true
	var steps := ClashTimeline.build(result)
	var poder_a := 0
	var poder_b := 0
	for step in steps:
		match step["type"]:
			"round":
				var rodada: Dictionary = result.rounds[step["index"]]
				fighter_a.show_sparks(rodada["lit_a"].size())
				fighter_b.show_sparks(rodada["lit_b"].size())
				poder_a = a.base_power
				poder_b = b.base_power
				fighter_a.reset_power(poder_a)
				fighter_b.reset_power(poder_b)
			"spark":
				var faisca := _fighter(step["side"]).spark(step["slot"])
				if step["lit"]:
					faisca.ignite()
				else:
					faisca.snuff()
				if step["lit"]:
					if step["side"] == 0:
						poder_a += a.spark_bonus + a.clash_bonus

					else:
						poder_b += b.spark_bonus + b.clash_bonus
				if step["side"] == 0:
					fighter_a.show_power(maxi(poder_a,0))
				else:
					fighter_b.show_power(maxi(poder_b,0))
				await _wait(SPARK_DELAY)
			"resolve":
				var perdedor: int = step["loser"]
				fighter_a.play_pose(&"clash")
				fighter_b.play_pose(&"clash")
				fighter_a.lunge()
				await fighter_b.lunge()
				camera.punch()
				if perdedor == 0:
					fighter_a.flash()
					fighter_a.play_pose(&"hit")
					await fighter_a.recoil()
				elif perdedor == 1:
					fighter_b.flash()
					fighter_b.play_pose(&"hit")
					await fighter_b.recoil()
				fighter_a.return_home()
				await fighter_b.return_home()
				fighter_a.play_pose(&"idle")
				fighter_b.play_pose(&"idle")
				await _wait(ROUND_PAUSE)
			"winner":
				var vencedor: int = step["side"]
				var perdedor: int = 1 - vencedor
				_fighter(vencedor).show_sparks(result.hits.size())
				_fighter(perdedor).show_sparks(0)
				fighter_a.hide_power()
				fighter_b.hide_power()
				await _wait(ROUND_PAUSE)
			"hit":
				var vencedor: int = step["side"]
				var perdedor: int = 1 - vencedor
				var skill := a if vencedor == 0 else b
				_fighter(vencedor).play_pose(_fighter(vencedor).hit_anim(skill.id, step["index"]))
				await _fighter(vencedor).lunge()
				if step["lit"]:
					_fighter(vencedor).spark(step["index"]).ignite()
				else:
					_fighter(vencedor).spark(step["index"]).snuff()
				_fighter(perdedor).flash()
				_fighter(perdedor).play_pose(&"hit")
				_fighter(perdedor).show_damage(step["damage"])
				camera.shake()
				await HitStop.freeze(get_tree())
				_fighter(vencedor).return_home()
				await _fighter(perdedor).recoil()
				fighter_a.play_pose(&"idle")
				fighter_b.play_pose(&"idle")
	playing = false
	finished.emit()


func _fighter(side: int) -> Fighter:
	return fighter_a if side == 0 else fighter_b


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds / speed).timeout


static func sides(event: Dictionary) -> Array[Combatant]:
	var a: Combatant = event["actor"]
	var b: Combatant = event["target"]
	if event["kind"] == "clash" and event["result"].winner == 1:
		return [b, a]
	return [a, b]

func play_event(event: Dictionary, allies: Array[Combatant]) -> void:
	var lados := sides(event)
	var troca := false
	if not (lados[0] in allies):
		var tmp := fighter_a
		fighter_a = fighter_b
		fighter_b = tmp
		troca = true
	fighter_a.bind(lados[0])
	fighter_b.bind(lados[1])
	if event["kind"] == "clash":
		await play(event["result"], event["skill_a"], event["skill_b"])
	else:
		await play(event["result"], event["skill"], null)
	if lados[0].is_down():
		fighter_a.show_down(0)
	if lados[1].is_down():
		fighter_b.show_down(0)
	if troca:
		var tmp := fighter_a
		fighter_a = fighter_b
		fighter_b = tmp
	


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_BACKSPACE:
		Engine.time_scale = 0.0 if Engine.time_scale > 0.0 else 1.0
