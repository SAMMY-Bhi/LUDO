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
 var game = game_script.new()
 if game == null:
  push_error("Native Ludo game script could not be instantiated.")
  quit(1)
  return
 game.free()
 print("Native Ludo GDScript parse and instantiation checks passed.")
 quit(0)
