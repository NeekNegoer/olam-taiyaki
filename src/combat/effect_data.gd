class_name EffectData
extends Resource


enum Effect {
    BLEED,
    RUPTURE,
    BURN,
    CONCUSSION
}

@export var kind: Effect
@export var amount: int = 1