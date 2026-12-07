class_name Virtue
extends RefCounted

enum Pair {
    HUMILITY,
    CHARITY,
    DILIGENCE,
    GENEROSITY,
    TEMPERANCE,
    PATIENCE,
    CHASTITY,
}

static func virtue_name(p: Pair) -> String:
    match p:
        Pair.HUMILITY:
            return "Humildade"
        Pair.CHARITY:
            return "Caridade"
        Pair.DILIGENCE:
            return "Diligência"
        Pair.GENEROSITY:
            return "Generosidade"
        Pair.TEMPERANCE:
            return "Temperança"
        Pair.PATIENCE:
            return "Paciência"
        Pair.CHASTITY:
            return "Castidade"
    return ""


static func sin_name(p: Pair) -> String:
    match p:
        Pair.HUMILITY:
            return "Orgulho"
        Pair.CHARITY:
            return "Inveja"
        Pair.DILIGENCE:
            return "Preguiça"
        Pair.GENEROSITY:
            return "Avareza"
        Pair.TEMPERANCE:
            return "Gula"
        Pair.PATIENCE:
            return "Ira"
        Pair.CHASTITY:
            return "Luxúria"
    return ""