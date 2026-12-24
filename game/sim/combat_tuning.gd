class_name CombatTuning
extends Resource
@export var windup_s := Vector2(0.12,0.26)
@export var active_s := Vector2(0.10,0.14)
@export var recovery_s := Vector2(0.28,0.50)
@export var reach_m := PackedFloat64Array([1.85,2.15])
@export var along_m := PackedFloat64Array([1.15,1.30])
@export var damage := Vector2(24,42)
@export var shove_mps := Vector2(3.6,7.9)
@export var safe_s := 1.5
@export var ai_warning_s := 0.39
