class_name OrbitCamera
extends Camera3D


const PAN_SENS := 0.013
const PAN_LIMIT := Vector2(2.5, 2.0)
const REST_DISTANCE := 12.0
const FOCUS_DISTANCE := 8.5
const FOCUS_CENTER := Vector3(0, 0.4, 0)
const MOVE_TIME := 0.45
const REST_PITCH := 28.0
const PITCH_MIN := 15.0
const PITCH_MAX := 60.0
const TILT_SENS := 0.2
const TILT_BACK := 0.05

var yaw := 0.0
var pitch := REST_PITCH
var distance := REST_DISTANCE
var start := Vector3(0, -0.3, 0.9)
var rest := Vector3(0, -0.3, 0.9)
var center := Vector3(0, -0.3, 0.9)
var focused := false
var _tween : Tween = null
var rest_pitch := REST_PITCH


func apply() -> void:
    rotation_degrees = Vector3(-pitch, yaw, 0)
    position = center + basis.z * distance + Vector3(0, 0, (REST_PITCH - pitch) * TILT_BACK)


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



func tilt(amount: float) -> void:
    if focused:
        return
    rest_pitch = clampf(rest_pitch + amount * TILT_SENS, PITCH_MIN, PITCH_MAX)
    pitch = rest_pitch

