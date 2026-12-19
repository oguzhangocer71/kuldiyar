extends Node3D

@export var target_fps: float = 30.0
@export var blend_shapes: PackedStringArray = ["neutral", "angry", "sorrow"]

var _frames: int = 0
var _elapsed: float = 0.0

func _process(delta: float) -> void:
_frames += 1
_elapsed += delta
if _elapsed >= 5.0:
var avg_fps: float = _frames / _elapsed
var passed: bool = avg_fps >= target_fps
print("[STAGE6_FPS] avg=%.1f target=%.1f passed=%s" % [avg_fps, target_fps, str(passed)])
_frames = 0
_elapsed = 0.0