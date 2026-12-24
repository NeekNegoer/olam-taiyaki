class_name IdentityData
extends Resource

@export var id: StringName
@export var display_name: String
@export var character: StringName
@export var max_vigor: int
@export var resist: Dictionary
@export var type_resist: Dictionary
@export var stagger_limits: Array[float] = [0.25, 0.40, 0.60]
@export var frames: SpriteFrames
@export var skills: Array[SkillData] = []
@export var resistir: SkillData
@export var levels: Array[LevelUpData] = []


func max_level() -> int:
    return levels.size() + 1    