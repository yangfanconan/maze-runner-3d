class_name PlatformConfig
extends RefCounted

static func is_mobile_platform() -> bool:
	var os_name = OS.get_name()
	return os_name == "Android" or os_name == "iOS"

static func has_touch_support() -> bool:
	return is_mobile_platform() or DisplayServer.is_touchscreen_available()

static func get_target_fps() -> int:
	if is_mobile_platform():
		return 30
	return 60
