class_name Inventory
extends RefCounted

var stones: Array[StoneData] = []


func add(stone: StoneData) -> void:
    stones.append(stone)


func remove(stone: StoneData) -> bool:
    if not stones.has(stone):
        return false
    stones.erase(stone)
    return true


func count(color: SkillData.Stone) -> int:
    var n := 0
    for s in stones:
        if s.color == color:
            n += 1
    return n