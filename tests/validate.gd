extends SceneTree

func _fail(message: String) -> void:
 push_error(message)
 quit(1)

func _initialize() -> void:
 var game_script: GDScript = load("res://scripts/main.gd") as GDScript
 if game_script == null or not game_script.can_instantiate():
  _fail("Native Ludo GDScript failed to parse.")
  return

 var game = game_script.new()
 if game == null:
  _fail("Native Ludo game could not be instantiated.")
  return

 game.players = [
  {"color":0,"type":"human","team":0,"tokens":[-1,-1,-1,-1],"finished":0,"left":false},
  {"color":1,"type":"ai","team":1,"tokens":[-1,-1,-1,-1],"finished":0,"left":false}
 ]
 game.mode = "solo"

 if not game.legal_moves(0,5).is_empty():
  _fail("A home token must not leave without rolling a six.")
  return
 if game.legal_moves(0,6).size()!=4:
  _fail("A six must allow any token to leave home.")
  return

 game.players[0].tokens[0]=56
 if game.legal_moves(0,1)!=[0]:
  _fail("Exact finishing roll was not accepted.")
  return
 if not game.legal_moves(0,2).is_empty():
  _fail("A token must not overshoot the finish.")
  return

 # Two opposing pawns on one square form a blockade.
 game.players[0].tokens=[4,-1,-1,-1]
 game.players[1].tokens=[44,44,-1,-1]
 if not game.legal_moves(0,1).is_empty():
  _fail("A token must not pass through an opposing blockade.")
  return

 for i in range(100):
  var roll_value: int = game._roll_die()
  if roll_value<1 or roll_value>6:
   _fail("Dice returned a value outside 1..6.")
   return

 game.free()
 print("Native Ludo parse, setup, movement, finish, blockade and dice tests passed.")
 quit(0)
