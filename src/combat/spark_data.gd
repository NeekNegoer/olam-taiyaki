class_name SparkData
extends Resource

enum DamageType {
    SLASH,
    BLUNT,
    PIERCE
}


@export var damage_type: DamageType
@export var effects: Array[EffectData] = []