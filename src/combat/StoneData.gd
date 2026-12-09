class_name StoneData
extends Resource

@export var color: SkillData.Stone = SkillData.Stone.RED
@export var engraving: Virtue.Pair = Virtue.Pair.HUMILITY

static func make(p_color: SkillData.Stone, p_engraving: Virtue.Pair) -> StoneData:
    var s := StoneData.new()
    s.color = p_color
    s.engraving = p_engraving
    return s