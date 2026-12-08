class_name Resistance
extends RefCounted

enum Tier {
    FATAL,
    WEAK,
    NORMAL,
    RESISTANT,
    STURDY,
    IMMUNE
}

const MULT := {
    Tier.FATAL: 2.0,
    Tier.WEAK: 1.5,
    Tier.NORMAL: 1.0,
    Tier.RESISTANT: 0.5,
    Tier.STURDY: 0.25,
    Tier.IMMUNE: 0.0
}