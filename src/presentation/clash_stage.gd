class_name ClashStage
extends Node2D

signal finished

const SPARK_DELAY := 0.12
const ROUND_PAUSE := 0.35
const FIGHTER_SCENE := preload("res://scenes/combat/fighter.tscn")
const ARROW_SCENE := preload("res://scenes/combat/action_arrow.tscn")
const LINE_X := 2.6
const CLASH_X := 1.7
const SLOT_GAP := 2.3
const SLANT := 0.75
const ENTER_TIME := 0.8


var speed: float = 1.0
var playing: bool = false
var fighters := {}
var _dragging := false
var _tilting := false


@onready var camera: CameraFx = $Camera
@onready var fighter_a: Fighter = $FighterA
@onready var fighter_b: Fighter = $FighterB
@onready var orbit: OrbitCamera = $Orbit


func _ready() -> void:
	$FighterA.ground = Vector3(-CLASH_X, 0, 0)
	$FighterA.home = $FighterA.ground
	$FighterB.ground = Vector3(CLASH_X, 0, 0)
	$FighterB.home = $FighterB.ground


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
				if step["power_a"] == a.best_power(fighter_a.spark_row.get_child_count()):
					fighter_a.highlight_power()
				if step["power_b"] == b.best_power(fighter_b.spark_row.get_child_count()):
					fighter_b.highlight_power()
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
				_fighter(perdedor).lose_vigor(step["damage"])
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

func play_event(event: Dictionary) -> void:
	var lados := sides(event)
	fighter_a = fighters[lados[0]]
	fighter_b = fighters[lados[1]]
	var casa_a := fighter_a.home
	var casa_b := fighter_b.home
	if fighter_a.facing == 1:
		fighter_a.home = $FighterA.home
		fighter_b.home = $FighterB.home
	else:
		fighter_a.home = $FighterB.home
		fighter_b.home = $FighterA.home
	fighter_a.return_home()
	await fighter_b.return_home()
	if event["kind"] == "clash":
		await play(event["result"], event["skill_a"], event["skill_b"])
	else:
		await play(event["result"], event["skill"], null)
	var status : Dictionary = event["status"]
	show_status(status)
	if status[lados[0]]["down"]:
		fighter_a.show_down(0)
	if status[lados[1]]["down"]:
		fighter_b.show_down(0)
	fighter_a.show_sparks(0)
	fighter_b.show_sparks(0)
	fighter_a.home = casa_a
	fighter_b.home = casa_b
	fighter_a.return_home()
	await fighter_b.return_home()

func _add_fighter(c: Combatant, pos: Vector3, facing: int) -> void:
	var f := FIGHTER_SCENE.instantiate()
	f.facing = facing
	f.ground = pos
	add_child(f)
	f.bind(c)
	fighters[c] = f


func setup(allies: Array[Combatant], enemies: Array[Combatant]) -> void:
	$FighterA.visible = false
	$FighterB.visible = false
	for i in allies.size():
		_add_fighter(allies[i], _slot(i, -1), 1)
	_add_enemies(enemies)
	_place()


func revive_all() -> void:
	for f in fighters.values():
		f.revive()


func show_status(status: Dictionary) -> void:
	for c in fighters:
		fighters[c].set_vigor(status[c]["vigor"])
		fighters[c].set_light(status[c]["light"])


func clear_plans() -> void:
	for f in fighters:
		fighters[f].hide_intent()
	for a in $Arrows.get_children():
		$Arrows.remove_child(a)
		a.queue_free()


func show_plan(acao: Action) -> void:
	var from: Fighter = fighters[acao.actor]
	var to: Fighter = fighters[acao.target]
	from.show_intent(acao.skill.display_name)
	var color := Fighter.LIGHT_COLOR
	if from.facing == -1:
		color = Fighter.SHADOW_COLOR
	var arrow := ARROW_SCENE.instantiate()
	var until := 1.0
	if acao.is_clash():
		until = 0.48
	$Arrows.add_child(arrow)
	arrow.follow(from, to, color, until)


func _add_enemies(enemies: Array[Combatant]) -> void:
	for i in enemies.size():
		_add_fighter(enemies[i], _slot(i, 1), -1)

func enter_wave(enemies: Array[Combatant]) -> void:
	for f in fighters.keys():
		if fighters[f].facing == -1:
			fighters[f].queue_free()
			fighters.erase(f)
	_add_enemies(enemies)
	for c in enemies:
		fighters[c].ground.x += 6
		fighters[c].return_home(ENTER_TIME)
	await _wait(ENTER_TIME)
		

func _slot(i: int, side: int) -> Vector3:
	return Vector3(side * (LINE_X + i * SLANT), 0, (i - 1) * SLOT_GAP)


func _place() -> void:
	for f in get_children():
		if f is Fighter:
			f.position = orbit.to_screen(f.ground)
			f.scale = Vector2.ONE * orbit.scale_at(f.ground)
			f.z_index = int(f.scale.x * 100) - 200


func _process(delta: float) -> void:
	_place()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_MIDDLE):
		_dragging = event.pressed
	if event is InputEventMouseMotion and _dragging:
		orbit.pan(event.relative)
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_BACKSPACE:
		Engine.time_scale = 0.0 if Engine.time_scale > 0.0 else 1.0
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_tilting = event.pressed
	if event is InputEventMouseMotion and _tilting:
		orbit.tilt(event.relative.y)