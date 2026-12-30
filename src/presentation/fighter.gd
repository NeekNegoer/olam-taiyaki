class_name Fighter
extends Node2D

@export var facing: int = 1
const SPARK_SCENE := preload("res://scenes/combat/spark_view.tscn")
const DOWN_COLOR := Color(0.35, 0.35, 0.4)
const LIGHT_COLOR := Color(1.0, 0.85, 0.4)
const SHADOW_COLOR := Color(0.7, 0.5, 1.0)
const PLACEHOLDER := preload("res://assets/art/combat/characters/Ben/ben_frames.tres")

@onready var body: AnimatedSprite2D = $Body
@onready var name_label: Label = $NameLabel
@onready var spark_row: Node2D = $SparkRow
@onready var power_label: Label = $PowerLabel
@onready var intent_label: Label = $IntentLabel
@onready var vigor_bar: ProgressBar = $VigorBar
@onready var vigor_label: Label = $VigorBar/VigorLabel
@onready var light_label: Label = $LightLabel
@onready var target_button: Button = $TargetButton

@export var frames: SpriteFrames

var home: Vector2
var _power: int = 0
var _vigor: int = 0
var _vigor_tween: Tween


func _ready() -> void:
	home = global_position
	body.flip_h = facing == -1
	if frames:
		body.sprite_frames = frames
	play_pose(&"idle")


func play_pose(anim: StringName) -> void:
	if body.sprite_frames == null:
		return
	if body.sprite_frames.has_animation(anim):
		body.play(anim)
	else:
		body.play("idle")


func hit_anim(skill_id: StringName, i: int) -> StringName:
	if body.sprite_frames == null:
		return &"idle"
	else:
		for n in range(i +1, 0, -1):
			var anim := StringName("%s_%d" % [skill_id, n])
			if body.sprite_frames.has_animation(anim):
				return anim
	return &"idle"


func lunge(distance: float = 120.0, duration: float = 0.25) -> void:
	var tween := create_tween()
	var target_pos := home + Vector2(distance * facing, 0)
	tween.tween_property(self, "global_position", target_pos, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween.finished


func recoil(distance: float = 40.0, duration: float = 0.2) -> void:
	var tween := create_tween()
	var initial_pos := global_position
	var recoil_pos := initial_pos - Vector2(distance * facing, 0)
	tween.tween_property(self, "global_position", recoil_pos, duration * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", initial_pos, duration * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished


func return_home(duration: float = 0.2) -> void:
	var tween := create_tween()
	tween.tween_property(self, "global_position", home, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween.finished


func flash() -> void:
	var tween := create_tween()
	modulate = Color(3, 3, 3)
	tween.tween_property(self, "modulate", Color.WHITE, 0.1)


func show_sparks(count: int) -> void:
	for filho in spark_row.get_children():
		spark_row.remove_child(filho)
		filho.queue_free()
	for i in count:
		var s := SPARK_SCENE.instantiate()
		spark_row.add_child(s)
		s.position.x = i * 28 - (count -1) * 28 / 2.0


func spark(slot: int) -> SparkView:
	return spark_row.get_child(slot)

func show_power(value: int) -> void:
	if value > _power:
		power_label.modulate = Color.GREEN
	elif value < _power:
		power_label.modulate = Color.RED
	else:
		power_label.modulate = SparkView.SNUFF_COLOR
	_power = value
	power_label.text = str(value)
	power_label.visible = true
	var t := create_tween()
	t.tween_property(power_label, "scale", Vector2(1.3, 1.3), 0.06)
	t.tween_property(power_label, "scale", Vector2.ONE, 0.1)

func reset_power(value: int) -> void:
	_power = value
	power_label.modulate = SparkView.SNUFF_COLOR
	power_label.text = str(_power)
	power_label.visible = true

func hide_power() -> void:
	power_label.visible = false

func show_damage(value: int) -> void:
	var l := Label.new()
	l.text = "-" + str(value)
	l.add_theme_font_size_override("font_size", 28)
	add_child(l)
	l.position = Vector2(-20, -220)
	var t := create_tween().set_parallel()
	t.tween_property(l, "position:y", l.position.y - 40, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 0.0, 0.6)
	t.chain().tween_callback(l.queue_free)



func show_down(spark_count: int) -> void:
	play_pose(&"down")
	modulate = DOWN_COLOR
	hide_power()
	show_sparks(spark_count)
	for s in spark_row.get_children():
		s.snuff()


func revive() -> void:
	modulate = Color.WHITE
	play_pose(&"idle")


func bind(c: Combatant) -> void:
	name_label.text = c.display_name
	body.sprite_frames = c.frames
	if c.frames != null:
		body.modulate = Color.WHITE
	else:
		body.sprite_frames = PLACEHOLDER
		if facing == -1:
			body.modulate = Color(0.1, 0.1, 0.15)
		else:
			body.modulate = Color(0.5, 0.5, 0.6)
	hide_power()
	revive()
	vigor_bar.max_value = c.max_vigor
	set_vigor(c.vigor)
	set_light(c.light)


func lose_vigor(amount: int) -> void:
	set_vigor(_vigor - amount)


func set_vigor(value: int) -> void:
	_vigor = maxi(value, 0)
	vigor_label.text = "%d/%d" % [_vigor, vigor_bar.max_value]
	if _vigor_tween != null:
		_vigor_tween.kill()
	_vigor_tween = create_tween()
	_vigor_tween.tween_property(vigor_bar, "value", _vigor, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func set_light(value: int) -> void:
	light_label.text = "Light: %+d" % value
	if value > 0:
		light_label.modulate = LIGHT_COLOR
	elif value < 0:
		light_label.modulate = SHADOW_COLOR
	else:
		light_label.modulate = Color.WHITE


func show_intent(skill_name: String) -> void:
	intent_label.text = skill_name
	intent_label.visible = true


func hide_intent() -> void:
	intent_label.visible = false


func arrow_point() -> Vector2:
	return home + Vector2(45 * facing, -150)


func highlight_power() -> void:
	power_label.modulate = Color.GREEN
	

func set_targetable(on: bool) -> void:
	target_button.visible = on