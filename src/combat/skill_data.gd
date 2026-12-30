class_name SkillData
extends Resource

enum Stone {RED, YELLOW, WHITE, BLACK}

@export var id: StringName
@export var display_name: String
@export var description: String
@export var base_power: int
@export var spark_bonus: int
@export var stone: Stone
@export var pair: Virtue.Pair
@export var dark: bool = false
@export var clash_bonus: int = 0
@export var light_on_hit: int = 0
@export var field_light: int = 0
@export var spark_data: Array[SparkData] = []
@export var light_all_lit: int = 0

var sparks: int:
	get:
		return spark_data.size()


static func make(p_id: StringName, p_base_power: int, p_sparks: int, p_spark_bonus: int, p_stone: Stone) -> SkillData:
	var s := SkillData.new()
	s.id = p_id
	s.base_power = p_base_power
	for i in range(p_sparks):
		s.spark_data.append(SparkData.new())
	s.spark_bonus = p_spark_bonus
	s.stone = p_stone
	return s


func spark_at(i: int) -> SparkData:
	return spark_data[i]


func best_power(count: int) -> int:
	var best := count * (spark_bonus + clash_bonus)
	return base_power + maxi(0, best)


func worst_power(count: int) -> int:
	var worst := count * (spark_bonus + clash_bonus)
	return maxi(0, base_power + mini(0, worst))
