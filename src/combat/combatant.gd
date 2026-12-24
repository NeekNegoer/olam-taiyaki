class_name Combatant
extends RefCounted

const LIGHT_CLASH_WIN := 3
const LIGHT_CLASH_LOSS := -3
const LIGHT_ALLY_DOWN := -6
const LIGHT_NIGHT_START := -10

const RESIST_THRESHOLD := -20
const RESIST_LIGHT := 15
const RESISTIR_VIGOR := 5

const AWAKENING_PER_CLASH_WIN := 20
const AWAKENING_LIGHT_COST := 5
const AWAKENING_MIN_LIGHT := -5

var display_name: String
var max_vigor: int
var vigor: int
var light: int = 0
var dark: bool = false
var resistir_unlocked: bool = false
var skills: Array[SkillData]
var resist : Dictionary = {}
var type_resist : Dictionary = {}
var parts: Array[BodyPart] = []
var frames: SpriteFrames = null
var identity: IdentityData = null
var level: int = 1


static func from_identity(p_identity: IdentityData, p_level: int = 1) -> Combatant:
	var copias : Array[SkillData] = []
	for s in p_identity.skills:
		copias.append(s.duplicate(true))
	var c := Combatant.new(p_identity.display_name, p_identity.max_vigor, copias)
	c.resist = p_identity.resist.duplicate()
	c.type_resist = p_identity.type_resist.duplicate()
	c.frames = p_identity.frames
	c.identity = p_identity
	var alvo := mini(p_level, p_identity.max_level())
	c.level = alvo
	for n in range(alvo - 1):
		var lv :=  p_identity.levels[n]
		c.max_vigor += lv.vigor
		c.vigor = c.max_vigor
		if lv.skill_id != &"":
			for s in c.skills:
				if s.id == lv.skill_id:
					s.base_power += lv.base_power
					s.spark_bonus += lv.spark_bonus
					if lv.new_spark != null:
						s.spark_data.append(lv.new_spark.duplicate(true))
	return c



func _init(p_name: String, p_max_vigor: int, p_skills: Array[SkillData] = []) -> void:
	display_name = p_name
	max_vigor = p_max_vigor
	vigor = p_max_vigor
	skills = p_skills

func add_light(amount: int) -> void:
	light = clampi(light + amount, Sparks.LIGHT_MIN, Sparks.LIGHT_MAX)

func take_damage(amount: int) -> void:
	var minimo = 0
	for p in parts:
		if not p.is_destroyed():
			minimo = 1
			break
	vigor = maxi(vigor - amount, minimo)

func is_down() -> bool:
	return vigor == 0


func can_act() -> bool:
	return not is_down()


func spend(amount: int) -> void:
	vigor = maxi(vigor - amount, 0)


func gain(amount: int) -> void:
	if is_down():
		return
	vigor = mini(vigor + amount, max_vigor)


func reset() -> void:
	for p in parts:
		p.vigor = p.max_vigor
	vigor = max_vigor
	light = 0


static func all_down(team: Array[Combatant]) -> bool:
	for c in team:
		if not c.is_down():
			return false
	return true


func is_escurecido() -> bool:
	return light == Sparks.LIGHT_MIN


func on_clash_won() -> void:
	add_light(LIGHT_CLASH_WIN)


func on_clash_lost() -> void:
	add_light(LIGHT_CLASH_LOSS)


func on_hit(skill: SkillData) -> void:
	add_light(skill.light_on_hit)


func can_resist() -> bool:
	return resistir_unlocked and can_act() and light <= RESIST_THRESHOLD and not is_escurecido()


func resist_sin() -> bool:
	if not can_resist():
		return false
	light = RESIST_LIGHT
	spend(RESISTIR_VIGOR)
	return true


func damage_mult(p: Virtue.Pair) -> float:
	var tier = resist.get(p, Resistance.Tier.NORMAL)
	if is_escurecido() and tier > Resistance.Tier.NORMAL:
		tier = Resistance.Tier.WEAK
	return Resistance.MULT[tier]


func add_part(p: BodyPart) -> void:
	parts.append(p)


func usable_skills() -> Array[SkillData]:
	var lista := skills.duplicate()
	for p in parts:
		if not p.is_destroyed():
			lista.append_array(p.skills)
	return lista


func part_of(skill) -> BodyPart:
	for p in parts:
		if skill in p.skills:
			return p
	return null


func type_mult(t: SparkData.DamageType) -> float:
	var tier = type_resist.get(t, Resistance.Tier.NORMAL)
	if is_escurecido() and tier > Resistance.Tier.NORMAL:
		tier = Resistance.Tier.WEAK
	return Resistance.MULT[tier]