class_name MotionSettings
extends RefCounted
## Whether the game animates. Players who ask their system for less motion
## get a still game: things appear, change and disappear without moving.

signal changed

var reduced := false:
	set(value):
		if reduced != value:
			reduced = value
			changed.emit()


## Settings from the player's system: the browser's reduced-motion choice on
## the web, full motion elsewhere.
static func from_system() -> MotionSettings:
	var settings := MotionSettings.new()
	if OS.has_feature("web"):
		var query := "window.matchMedia('(prefers-reduced-motion: reduce)').matches"
		settings.reduced = JavaScriptBridge.eval(query, true) == true
	return settings
