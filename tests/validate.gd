extends SceneTree

func _initialize() -> void:
 var game_script: GDScript = load("res://scripts/main.gd") as GDScript
 if game_script == null:
  push_error("Native Ludo game script failed to load.")
  quit(1)
  return
 if not game_script.can_instantiate():
  push_error("Native Ludo game script contains GDScript parse errors.")
  quit(1)
  return
 print("Native Ludo GDScript parse validation passed.")
 quit(0)
