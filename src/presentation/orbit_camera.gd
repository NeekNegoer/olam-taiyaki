class_name OrbitCamera
extends Camera3D


const PAN_SENS := 0.013
const PAN_LIMIT := Vector2(2.5, 2.0)
const REST_DISTANCE := 12.0
const FOCUS_DISTANCE := 8.5
const FOCUS_CENTER := Vector3(0, 0.4, 0)
const MOVE_TIME := 0.45

var yaw := 0.0
var pitch := 28.0
var distance := REST_DISTANCE
var start := Vector3(0, -0.3, 0.9)
var rest := Vector3(0, -0.3, 0.9)
var center := Vector3(0, -0.3, 0.9)
var focused := false
var _tween : Tween = null


func apply() -> void:
    rotation_degrees = Vector3(-pitch, yaw, 0)
    position = center + basis.z * distance


func _ready() -> void:
    apply()


func _process(delta: float) -> void:
    apply()


func to_screen(p: Vector3) -> Vector2:
    return unproject_position(p)


func scale_at(p: Vector3) -> float:
    var far: float = -(global_transform.affine_inverse() *p).z
    return REST_DISTANCE / far  


func pan(delta: Vector2) -> void:
    if focused:
        return
    rest.x = clampf(rest.x - delta.x * PAN_SENS, start.x - PAN_LIMIT.x, start.x + PAN_LIMIT.x)
    rest.z = clampf(rest.z - delta.y * PAN_SENS, start.z - PAN_LIMIT.y, start.z + PAN_LIMIT.y)
    center = rest