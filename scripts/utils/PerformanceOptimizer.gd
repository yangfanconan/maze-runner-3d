class_name PerformanceOptimizer
extends Node

var current_quality: String = "medium"

func _ready() -> void:
	if PlatformConfig.is_mobile_platform():
		current_quality = "low"
		apply_low_quality()
	else:
		current_quality = "high"
		apply_high_quality()

func apply_low_quality() -> void:
	Engine.max_fps = 30

func apply_high_quality() -> void:
	Engine.max_fps = 60
