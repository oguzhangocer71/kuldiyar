extends Node3D

@export var target_fps: float = 30.0
@export var face_mesh_path: NodePath = NodePath("KarçınFaceMesh")
@export var blend_shapes: PackedStringArray = ["neutral", "angry", "sorrow"]
@export var expression_interval: float = 2.0

var _frames: int = 0
var _elapsed: float = 0.0
var _expr_timer: float = 0.0
var _expr_index: int = 0
var _face_mesh: MeshInstance3D

func _ready() -> void:
if has_node(face_mesh_path):
_face_mesh = get_node(face_mesh_path) as MeshInstance3D
_apply_expression(_expr_index)

func _process(delta: float) -> void:
_frames += 1
_elapsed += delta
_expr_timer += delta

if blend_shapes.size() > 0 and _expr_timer >= expression_interval:
_expr_timer = 0.0
_expr_index = (_expr_index + 1) % blend_shapes.size()
_apply_expression(_expr_index)

if _elapsed >= 5.0:
var avg_fps: float = _frames / _elapsed
var passed: bool = avg_fps >= target_fps
print("[STAGE6_FPS] avg=%.1f target=%.1f passed=%s" % [avg_fps, target_fps, str(passed)])
_frames = 0
_elapsed = 0.0

func _apply_expression(idx: int) -> void:
if _face_mesh == null or blend_shapes.size() == 0:
return
var target_name: String = blend_shapes[idx]
for i in range(_face_mesh.get_blend_shape_count()):
var b_name: String = String(_face_mesh.get_blend_shape_name(i))
var weight: float = 1.0 if b_name == target_name else 0.0
_face_mesh.set_blend_shape_value(i, weight)
print("[STAGE6_EXPR] active=%s" % target_name)