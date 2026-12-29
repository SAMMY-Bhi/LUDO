extends SceneTree

func _player(team_id: int = 0) -> Dictionary:
 return {
  "color": team_id,
  "type": "human",
  "team": team_id,
  "tokens": [-1, -1, -1, -1],
  "finished": 0,
  "left": false
 }

func _fail(message: String) -> void:
 push_error("GAMEPLAY TEST FAILED: " + message)
 quit(1)

func _initialize() -> void:
 var game_script: GDScript = load("res://scripts/main.gd") as GDScript
 if game_script == null or not game_script.can_instantiate():
  _fail("Game script could not be loaded.")
  return
 var game = game_script.new()
 game.players = [_player(0), _player(1), _player(2), _player(3)]
 game.mode = "solo"

 if not game.legal_moves(0, 5).is_empty():
  _fail("A token in its yard must not leave without a six.")
  return
 if game.legal_moves(0, 6).size() != 4:
  _fail("A six should allow any token still in the yard to enter.")
  return

 game.players[0].tokens[0] = 56
 if not game.legal_moves(0, 1).has(0):
  _fail("A token on progress 56 must finish with an exact one.")
  return
 if game.legal_moves(0, 2).has(0):
  _fail("A token must not overshoot the finish.")
  return

 game.players = [_player(0), _player(1), _player(2), _player(3)]
 game.players[0].tokens[0] = 1
 game.players[1].tokens[0] = 40
 if not game._capture(0, 0) or game.players[1].tokens[0] != -1:
  _fail("A single enemy token on a non-safe square should be captured.")
  return

 game.players = [_player(0), _player(1), _player(2), _player(3)]
 game.players[0].tokens[0] = 0
 game.players[1].tokens[0] = 39
 if game._capture(0, 0):
  _fail("A token on a safe square must not be captured.")
  return

 game.players = [_player(0), _player(1), _player(2), _player(3)]
 game.players[0].tokens[0] = 0
 game.players[1].tokens[0] = 40
 game.players[1].tokens[1] = 40
 if game.legal_moves(0, 1).has(0):
  _fail("Two enemy tokens must block movement through their square.")
  return

 game.mode = "team"
 game.players = [_player(0), _player(1), _player(0), _player(1)]
 game.players[0].tokens[0] = 1
 game.players[2].tokens[0] = 27
 if game._capture(0, 0):
  _fail("A teammate must not be captured.")
  return

 game.players[0].finished = 4
 game.players[2].finished = 4
 if not game._check_winner():
  _fail("A team with all eight tokens finished must win.")
  return

 print("Gameplay rules validation passed: yard entry, exact finish, captures, safe squares, blockades, team immunity and team victory.")
 quit(0)
