class_name WeaponData
extends Resource

@export var display_name: String
@export var slots: Array[StoneData] = []


static func make(slot_count: int) -> WeaponData:
    var w := WeaponData.new()
    w.slots.resize(slot_count)
    return w



func equip(i: int, stone: StoneData, inv: Inventory) -> bool:
    if i < 0 or i >= slots.size():
        return false
    if not inv.remove(stone):
        return false
    if slots[i] != null:
        inv.add(slots[i])
    slots[i] = stone
    return true


func unequip(i: int, inv: Inventory) -> void:
    if i < 0 or i >= slots.size() or slots[i] == null:
        return
    inv.add(slots[i])
    slots[i] = null


func stone_for_spark(i: int) -> StoneData:
    if i < 0 or i >= slots.size():
        return null
    return slots[i]