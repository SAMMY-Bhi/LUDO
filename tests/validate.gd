extends SceneTree

func _initialize() -> void:
 var game_script = load("res://scripts/main.gd")
 if game_script == null:
  push_error("Native Ludo game script failed to parse.")
  quit(1)
  return
 print("Native Ludo GDScript parse check passed.")
 quit(0)
