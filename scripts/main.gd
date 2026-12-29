extends Control

const COLORS := [Color("#ef4058"), Color("#21bd87"), Color("#f1bd3f"), Color("#438fe0")]
const COLOR_NAMES := ["سرخ", "سبز", "پیلا", "نیلا"]
const STARTS := [0, 13, 26, 39]
const SAFE := [0, 8, 13, 21, 26, 34, 39, 47]
const PATH := [
 Vector2i(6,1),Vector2i(6,2),Vector2i(6,3),Vector2i(6,4),Vector2i(6,5),
 Vector2i(5,6),Vector2i(4,6),Vector2i(3,6),Vector2i(2,6),Vector2i(1,6),Vector2i(0,6),
 Vector2i(0,7),Vector2i(0,8),Vector2i(1,8),Vector2i(2,8),Vector2i(3,8),Vector2i(4,8),Vector2i(5,8),
 Vector2i(6,9),Vector2i(6,10),Vector2i(6,11),Vector2i(6,12),Vector2i(6,13),Vector2i(6,14),
 Vector2i(7,14),Vector2i(8,14),Vector2i(8,13),Vector2i(8,12),Vector2i(8,11),Vector2i(8,10),Vector2i(8,9),
 Vector2i(9,8),Vector2i(10,8),Vector2i(11,8),Vector2i(12,8),Vector2i(13,8),Vector2i(14,8),
 Vector2i(14,7),Vector2i(14,6),Vector2i(13,6),Vector2i(12,6),Vector2i(11,6),Vector2i(10,6),Vector2i(9,6),
 Vector2i(8,5),Vector2i(8,4),Vector2i(8,3),Vector2i(8,2),Vector2i(8,1),Vector2i(8,0),
 Vector2i(7,0),Vector2i(6,0)
]
const LANES := [
 [Vector2i(7,1),Vector2i(7,2),Vector2i(7,3),Vector2i(7,4),Vector2i(7,5)],
 [Vector2i(1,7),Vector2i(2,7),Vector2i(3,7),Vector2i(4,7),Vector2i(5,7)],
 [Vector2i(7,13),Vector2i(7,12),Vector2i(7,11),Vector2i(7,10),Vector2i(7,9)],
 [Vector2i(13,7),Vector2i(12,7),Vector2i(11,7),Vector2i(10,7),Vector2i(9,7)]
]
const HOME_SLOTS := [
 [Vector2i(2,2),Vector2i(2,4),Vector2i(4,2),Vector2i(4,4)],
 [Vector2i(2,10),Vector2i(2,12),Vector2i(4,10),Vector2i(4,12)],
 [Vector2i(10,10),Vector2i(10,12),Vector2i(12,10),Vector2i(12,12)],
 [Vector2i(10,2),Vector2i(10,4),Vector2i(12,2),Vector2i(12,4)]
]

class DieView extends Control:
 signal die_pressed
 var value := 0
 var selected := false
 var inactive := true
 var palette := [Color("#fff0b5"),Color("#b77a22"),Color("#55300d")]
 func _ready() -> void:
  custom_minimum_size=Vector2(88,88)
  mouse_filter=Control.MOUSE_FILTER_STOP
 func _gui_input(event: InputEvent) -> void:
  if inactive: return
  if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
   die_pressed.emit()
  elif event is InputEventScreenTouch and event.pressed:
   die_pressed.emit()
 func _pip(points: Array, center: Vector2, radius: float) -> void:
  for point in points:
   var p: Vector2=center+Vector2(point[0],point[1])*radius
   draw_circle(p+Vector2(0,1.2),radius*.19,Color(0,0,0,.24))
   draw_circle(p,radius*.17,palette[2])
   draw_circle(p+Vector2(-radius*.035,-radius*.045),radius*.055,palette[0].lightened(.2))
 func _draw() -> void:
  var side:=minf(size.x,size.y)*.78
  var origin: Vector2=(size-Vector2(side,side))*.5
  var rect:=Rect2(origin,Vector2(side,side))
  draw_set_transform(Vector2(0,3),0,Vector2.ONE)
  draw_rect(rect,Color(0,0,0,.34),true,10)
  draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
  var corner:=side*.18
  var face: Color = Color("#f4e6c8") if inactive else palette[0]
  var bevel: Color = Color("#ffffff").lerp(face,.48)
  var shadow: Color = palette[2]
  var main:=PackedVector2Array([origin+Vector2(corner,0),origin+Vector2(side-corner,0),origin+Vector2(side,corner),origin+Vector2(side,side-corner),origin+Vector2(side-corner,side),origin+Vector2(corner,side),origin+Vector2(0,side-corner),origin+Vector2(0,corner)])
  draw_colored_polygon(main,shadow)
  var inner:=rect.grow(-side*.055)
  draw_rect(inner,face,true,corner*.72)
  draw_rect(inner,bevel,false,2.0)
  var pip_r:=side*.18
  var layouts: Array = [
   [],
   [[0,0]],
   [[-.58,-.58],[.58,.58]],
   [[-.58,-.58],[0,0],[.58,.58]],
   [[-.58,-.58],[.58,-.58],[-.58,.58],[.58,.58]],
   [[-.58,-.58],[.58,-.58],[0,0],[-.58,.58],[.58,.58]],
   [[-.58,-.62],[.58,-.62],[-.58,0],[.58,0],[-.58,.62],[.58,.62]]
  ]
  if value>=1 and value<=6:
   _pip(layouts[value],origin+Vector2(side*.5,side*.5),pip_r)
  if selected:
   draw_rect(rect.grow(2),Color("#fff0a6"),false,4.0)


class Die3DView extends SubViewportContainer:
 signal die_pressed
 var value: int = 0:
  set(v):
   value=v
   _update_pips()
 var selected: bool = false:
  set(v):
   selected=v
   if selection_ring: selection_ring.visible=selected
 var inactive: bool = true:
  set(v):
   inactive=v
   if die_material: die_material.albedo_color=Color("#d8d0bf") if inactive else palette[0]
 var palette: Array = [Color("#fff0b5"),Color("#b77a22"),Color("#55300d")]:
  set(v):
   palette=v
   if die_material and not inactive: die_material.albedo_color=palette[0]
   if pip_material: pip_material.albedo_color=palette[2]
 var viewport_3d: SubViewport
 var die_material: StandardMaterial3D
 var pip_material: StandardMaterial3D
 var selection_ring: MeshInstance3D
 var pip_nodes: Array[MeshInstance3D]=[]
 func _ready() -> void:
  custom_minimum_size=Vector2(88,88)
  mouse_filter=Control.MOUSE_FILTER_STOP
  stretch=true
  viewport_3d=SubViewport.new()
  viewport_3d.size=Vector2i(240,240)
  viewport_3d.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  viewport_3d.msaa_3d=Viewport.MSAA_4X
  add_child(viewport_3d)
  var root:=Node3D.new()
  viewport_3d.add_child(root)
  var env_node:=WorldEnvironment.new()
  var env:=Environment.new()
  env.background_mode=Environment.BG_COLOR
  env.background_color=Color("#111827")
  env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
  env.ambient_light_color=Color("#ffffff")
  env.ambient_light_energy=.8
  env_node.environment=env
  root.add_child(env_node)
  var camera:=Camera3D.new()
  camera.projection=Camera3D.PROJECTION_ORTHOGONAL
  camera.size=2.55
  camera.position=Vector3(2.5,3.1,3.8)
  camera.look_at(Vector3.ZERO,Vector3.UP)
  root.add_child(camera)
  camera.current=true
  var light:=DirectionalLight3D.new()
  light.rotation_degrees=Vector3(-48,-32,0)
  light.light_energy=1.5
  root.add_child(light)
  die_material=StandardMaterial3D.new()
  die_material.albedo_color=palette[0]
  die_material.roughness=.22
  die_material.metallic=.08
  die_material.clearcoat_enabled=true
  var cube:=MeshInstance3D.new()
  var cube_mesh:=BoxMesh.new()
  cube_mesh.size=Vector3.ONE*1.25
  cube.mesh=cube_mesh
  cube.material_override=die_material
  cube.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
  root.add_child(cube)
  pip_material=StandardMaterial3D.new()
  pip_material.albedo_color=palette[2]
  pip_material.roughness=.18
  var layouts:Array=[
   [],
   [[0,0]],
   [[-.28,-.28],[.28,.28]],
   [[-.28,-.28],[0,0],[.28,.28]],
   [[-.28,-.28],[.28,-.28],[-.28,.28],[.28,.28]],
   [[-.28,-.28],[.28,-.28],[0,0],[-.28,.28],[.28,.28]],
   [[-.28,-.3],[.28,-.3],[-.28,0],[.28,0],[-.28,.3],[.28,.3]]
  ]
  for i in range(6):
   var pip:=MeshInstance3D.new()
   var sphere:=SphereMesh.new()
   sphere.radius=.105
   sphere.height=.21
   pip.mesh=sphere
   pip.scale=Vector3(1,.42,1)
   pip.material_override=pip_material
   pip.position=Vector3(0,.635,0)
   root.add_child(pip)
   pip_nodes.append(pip)
  selection_ring=MeshInstance3D.new()
  var ring:=TorusMesh.new()
  ring.inner_radius=.79
  ring.outer_radius=.84
  selection_ring.mesh=ring
  var ring_mat:=StandardMaterial3D.new()
  ring_mat.albedo_color=Color("#ffe08a")
  ring_mat.emission_enabled=true
  ring_mat.emission=Color("#d69d3c")
  selection_ring.material_override=ring_mat
  selection_ring.rotation_degrees.x=90
  selection_ring.position.y=-.62
  selection_ring.visible=false
  root.add_child(selection_ring)
  _update_pips()
 func _update_pips() -> void:
  if pip_nodes.is_empty(): return
  var layouts:Array=[
   [],
   [[0,0]],
   [[-.28,-.28],[.28,.28]],
   [[-.28,-.28],[0,0],[.28,.28]],
   [[-.28,-.28],[.28,-.28],[-.28,.28],[.28,.28]],
   [[-.28,-.28],[.28,-.28],[0,0],[-.28,.28],[.28,.28]],
   [[-.28,-.3],[.28,-.3],[-.28,0],[.28,0],[-.28,.3],[.28,.3]]
  ]
  var points:Array=layouts[clampi(value,0,6)]
  for i in range(pip_nodes.size()):
   pip_nodes[i].visible=i<points.size()
   if i<points.size():
    pip_nodes[i].position=Vector3(points[i][0],.635,points[i][1])
 func _gui_input(event: InputEvent) -> void:
  if inactive: return
  if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
   die_pressed.emit()
  elif event is InputEventScreenTouch and event.pressed:
   die_pressed.emit()

class BoardView extends Control:
 var game
 func _draw() -> void:
  var side := minf(size.x, size.y)*.94
  var tile := side / 15.0
  var origin := (size - Vector2(side, side)) * 0.5
  draw_rect(Rect2(origin-Vector2(tile*.32,tile*.32),Vector2(side+tile*.64,side+tile*.64)),Color("#171c2b"))
  draw_rect(Rect2(origin-Vector2(tile*.23,tile*.23),Vector2(side+tile*.46,side+tile*.46)),Color("#c99a4e"))
  draw_rect(Rect2(origin-Vector2(tile*.12,tile*.12),Vector2(side+tile*.24,side+tile*.24)),Color("#f4e6c9"))
  draw_rect(Rect2(origin, Vector2(side, side)), Color("#e9e7df"))
  var home_rects := [Rect2(0,0,6,6),Rect2(9,0,6,6),Rect2(9,9,6,6),Rect2(0,9,6,6)]
  for i in range(4):
   var r: Rect2 = home_rects[i]
   var home := Rect2(origin + Vector2(r.position.x,r.position.y)*tile, r.size*tile)
   draw_rect(home.grow(tile*.045),Color("#5d4328"))
   draw_rect(home,game.theme_colors[i])
   draw_rect(home.grow(-tile*.12),game.theme_colors[i].lightened(.1),false,maxf(1.5,tile*.055))
   var inner := Rect2(origin + Vector2(r.position.x+1,r.position.y+1)*tile, Vector2(4,4)*tile)
   draw_rect(inner, Color("#f8f7f0"))
   for slot in HOME_SLOTS[i]:
    var c := origin + (Vector2(slot)+Vector2(0.5,0.5))*tile
    draw_circle(c+Vector2(0,tile*.035),tile*.39,Color(0,0,0,.24))
    draw_circle(c,tile*.36,Color("#b99b70"))
    draw_circle(c,tile*.30,Color("#fffaf0"))
    draw_arc(c,tile*.30,0,TAU,36,game.theme_colors[i].darkened(.18),maxf(1,tile*.035),true)
  for i in range(PATH.size()):
   _cell(origin + (Vector2(PATH[i]))*tile, tile, Color("#fffdf7"))
   if i in SAFE:
    var c := origin + (Vector2(PATH[i])+Vector2(0.5,0.5))*tile
    draw_string(ThemeDB.fallback_font,c+Vector2(-tile*.15,tile*.16), "★",HORIZONTAL_ALIGNMENT_CENTER,tile*.3, int(tile*.4),Color("#a28c58"))
  for p in range(4):
   for cell in LANES[p]:
    _cell(origin+Vector2(cell)*tile,tile,game.theme_colors[p].lightened(0.25))
  _draw_center(origin,tile)
  for p in range(game.players.size()):
   var player: Dictionary = game.players[p]
   for t in range(4):
    var progress: int = player.tokens[t]
    if progress == 57: continue
    var cell: Vector2i = game.token_cell(p,t)
    var pos := origin+(Vector2(cell)+Vector2(0.5,0.5))*tile
    var same: Array[Vector2i] = game.tokens_at_cell(cell)
    if same.size()>1:
     var idx: int = same.find(Vector2i(p,t))
     var offsets := [Vector2(-.16,-.16),Vector2(.16,-.16),Vector2(-.16,.16),Vector2(.16,.16)]
     pos += offsets[idx%4]*tile
    var rad := tile*.34
    _draw_pawn(pos,rad,game.theme_colors[p],int(game.settings.token_style),t+1)
    if game.armed_token == Vector2i(p,t):
     draw_arc(pos,rad*1.58,0,TAU,48,Color("#ffe08a"),maxf(2,tile*.065),true)
  draw_rect(Rect2(origin,Vector2(side,side)),Color("#6d4a27"),false,maxf(2,tile*.12))
  draw_rect(Rect2(origin+Vector2(tile*.07,tile*.07),Vector2(side-tile*.14,side-tile*.14)),Color("#f8dfaa"),false,maxf(1,tile*.025))
 func _draw_pawn(pos: Vector2, rad: float, tint: Color, style: int, number: int) -> void:
  # Soft ground shadow and a raised, tapered pawn body.
  draw_set_transform(pos+Vector2(0,rad*.78),0,Vector2(1.0,.34))
  draw_circle(Vector2.ZERO,rad*1.08,Color(0,0,0,.32))
  draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
  var base := tint.darkened(.34)
  draw_colored_polygon(PackedVector2Array([pos+Vector2(-rad*.88,rad*.25),pos+Vector2(rad*.88,rad*.25),pos+Vector2(rad*.62,rad*.88),pos+Vector2(-rad*.62,rad*.88)]),base)
  draw_arc(pos+Vector2(0,rad*.56),rad*.76,0,TAU,36,tint.lightened(.2),maxf(1.5,rad*.13),true)
  var body := PackedVector2Array([pos+Vector2(-rad*.72,rad*.28),pos+Vector2(rad*.72,rad*.28),pos+Vector2(rad*.43,-rad*.55),pos+Vector2(-rad*.43,-rad*.55)])
  draw_colored_polygon(body,tint.darkened(.12))
  draw_circle(pos+Vector2(0,-rad*.57),rad*.56,tint.darkened(.28))
  draw_circle(pos+Vector2(-rad*.08,-rad*.68),rad*.48,tint.lightened(.26))
  draw_circle(pos+Vector2(-rad*.23,-rad*.84),rad*.13,Color(1,1,1,.58))
  if style==1:
   draw_arc(pos+Vector2(0,-rad*.57),rad*.57,0,TAU,40,Color("#e5fbff"),maxf(1.5,rad*.1),true)
  elif style==2:
   draw_arc(pos+Vector2(0,-rad*.57),rad*.64,0,TAU,40,Color("#ffe3a0"),maxf(1.5,rad*.11),true)
   draw_circle(pos+Vector2(0,-rad*.57),rad*.16,Color("#fff0bd"))
  elif style==3:
   draw_arc(pos+Vector2(0,-rad*.57),rad*.72,0,TAU,40,Color("#55efff"),maxf(2,rad*.16),true)
  draw_string(ThemeDB.fallback_font,pos+Vector2(-rad*.18,rad*.08),str(number),HORIZONTAL_ALIGNMENT_CENTER,rad*.36,int(rad*.43),Color("#ffffff"))
 func _cell(pos: Vector2, tile: float, fill: Color) -> void:
  var outer:=Rect2(pos+Vector2(tile*.025,tile*.025),Vector2(tile*.95,tile*.95))
  draw_rect(outer,Color("#aa9878"))
  var inner:=outer.grow(-tile*.055)
  draw_rect(inner,fill)
  draw_rect(inner,fill.lightened(.18),false,maxf(1,tile*.035))
  draw_line(inner.position+Vector2(tile*.08,tile*.08),inner.position+Vector2(inner.size.x-tile*.08,tile*.08),Color(1,1,1,.55),maxf(1,tile*.025))
 func _draw_center(origin: Vector2,tile: float) -> void:
  var center := origin+Vector2(7.5,7.5)*tile
  var half := tile*1.5
  var pts := [PackedVector2Array([center,center+Vector2(-half,-half),center+Vector2(half,-half)]),PackedVector2Array([center,center+Vector2(half,-half),center+Vector2(half,half)]),PackedVector2Array([center,center+Vector2(half,half),center+Vector2(-half,half)]),PackedVector2Array([center,center+Vector2(-half,half),center+Vector2(-half,-half)])]
  for i in range(4): draw_colored_polygon(pts[i],game.theme_colors[(i+1)%4])
 func _gui_input(event: InputEvent) -> void:
  var pressed := false
  var point := Vector2.ZERO
  if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
   pressed=true; point=event.position
  elif event is InputEventScreenTouch and event.pressed:
   pressed=true; point=event.position
  if not pressed or game.players.is_empty(): return
  var side := minf(size.x,size.y); var tile := side/15.0; var origin := (size-Vector2(side,side))*.5
  var best := INF; var best_token := Vector2i(-1,-1)
  for p in range(game.players.size()):
   for t in range(4):
    if game.players[p].tokens[t] == 57: continue
    var cell: Vector2i = game.token_cell(p,t)
    var center := origin+(Vector2(cell)+Vector2(.5,.5))*tile
    var d := center.distance_to(point)
    if d < best: best=d; best_token=Vector2i(p,t)
  if best_token.x>=0 and best < tile*.8: game.on_token_tap(best_token.x,best_token.y)


class Board3DView extends SubViewportContainer:
 var game
 var viewport_3d: SubViewport
 var camera_3d: Camera3D
 var token_models: Array = []
 var board_root: Node3D
 var board_geometry: Node3D
 func _ready() -> void:
  stretch=true
  mouse_filter=Control.MOUSE_FILTER_STOP
  viewport_3d=SubViewport.new()
  viewport_3d.size=Vector2i(900,900)
  viewport_3d.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  viewport_3d.msaa_3d=Viewport.MSAA_4X
  add_child(viewport_3d)
  var world:=World3D.new()
  viewport_3d.world_3d=world
  board_root=Node3D.new()
  viewport_3d.add_child(board_root)
  var environment:=WorldEnvironment.new()
  var env:=Environment.new()
  env.background_mode=Environment.BG_COLOR
  env.background_color=Color("#111827")
  env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
  env.ambient_light_color=Color("#dce6ff")
  env.ambient_light_energy=.7
  env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
  environment.environment=env
  board_root.add_child(environment)
  camera_3d=Camera3D.new()
  camera_3d.projection=Camera3D.PROJECTION_ORTHOGONAL
  camera_3d.size=19.2
  camera_3d.position=Vector3(0,19,20)
  camera_3d.look_at(Vector3(0,0,0),Vector3.UP)
  board_root.add_child(camera_3d)
  camera_3d.current=true
  var sun:=DirectionalLight3D.new()
  sun.rotation_degrees=Vector3(-48,-28,0)
  sun.light_energy=1.35
  sun.shadow_enabled=true
  board_root.add_child(sun)
  board_geometry=Node3D.new()
  board_root.add_child(board_geometry)
  _build_board()
  _build_tokens()
 func rebuild_visuals() -> void:
  if not is_instance_valid(board_root): return
  if is_instance_valid(board_geometry): board_geometry.queue_free()
  board_geometry=Node3D.new()
  board_root.add_child(board_geometry)
  token_models.clear()
  _build_board()
  _build_tokens()
 func _material(color: Color, metallic: float=.05, roughness: float=.38) -> StandardMaterial3D:
  var m:=StandardMaterial3D.new()
  m.albedo_color=color
  m.metallic=metallic
  m.roughness=roughness
  m.cull_mode=BaseMaterial3D.CULL_BACK
  return m
 func _box(parent: Node3D, position: Vector3, dimensions: Vector3, material: Material, bevel: bool=false) -> MeshInstance3D:
  var mesh:=BoxMesh.new()
  mesh.size=dimensions
  var node:=MeshInstance3D.new()
  node.mesh=mesh
  node.material_override=material
  node.position=position
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
  parent.add_child(node)
  return node
 func _build_board() -> void:
  var dark:=_material(Color("#111827"),.32,.28)
  var gold:=_material(Color("#c99a4e"),.72,.22)
  var cream:=_material(Color("#f5eddb"),.08,.48)
  _box(board_geometry,Vector3(0,-.35,0),Vector3(15.8,.55,15.8),dark)
  _box(board_root,Vector3(0,-.04,0),Vector3(15.55,.16,15.55),gold)
  _box(board_root,Vector3(0,.06,0),Vector3(15.25,.12,15.25),cream)
  for x in range(15):
   for z in range(15):
    var cell_mat:=_material(Color("#fffaf0"),.02,.58)
    _box(board_root,Vector3(x-7,.15,z-7),Vector3(.96,.08,.96),cell_mat)
  for p in range(4):
   var tint: Color=game.theme_colors[p]
   var home_mat:=_material(tint,.28,.3)
   var home_center:=Vector3(-4.5,.23,-4.5)
   if p==1: home_center=Vector3(4.5,.23,-4.5)
   elif p==2: home_center=Vector3(4.5,.23,4.5)
   elif p==3: home_center=Vector3(-4.5,.23,4.5)
   _box(board_root,home_center,Vector3(5.95,.18,5.95),home_mat)
   _box(board_root,home_center+Vector3(0,.13,0),Vector3(3.85,.12,3.85),_material(Color("#fffaf0"),.02,.5))
   for slot in range(4):
    var offsets=[Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]
    var o:Vector2=offsets[slot]
    _box(board_root,home_center+Vector3(o.x,.24,o.y),Vector3(1.18,.08,1.18),_material(tint.lightened(.35),.12,.4))
  var lane_colors=[game.theme_colors[0],game.theme_colors[1],game.theme_colors[2],game.theme_colors[3]]
  for i in range(4):
   var lane:Array=game.LANES[i]
   for cell in lane:
    _box(board_root,Vector3(cell.x-7,.24,cell.y-7),Vector3(.94,.09,.94),_material(lane_colors[i].lightened(.25),.12,.42))
  for cell in game.SAFE:
   var v:Vector2i=game.PATH[cell]
   _box(board_root,Vector3(v.x-7,.25,v.y-7),Vector3(.62,.1,.62),_material(Color("#d4a84f"),.5,.25))
  _box(board_root,Vector3(0,.25,0),Vector3(2.85,.12,2.85),_material(Color("#d9c49a"),.28,.35))
 func _make_piece(parent: Node3D, mesh: Mesh, y: float, mat: Material) -> void:
  var node:=MeshInstance3D.new()
  node.mesh=mesh
  node.material_override=mat
  node.position.y=y
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
  parent.add_child(node)
 func _make_pawn(color: Color) -> Node3D:
  var pawn:=Node3D.new()
  var dark_mat:=_material(color.darkened(.38),.55,.22)
  var body_mat:=_material(color,.48,.2)
  var highlight:=_material(color.lightened(.32),.42,.2)
  var token_style:=int(game.settings.token_style)
  if token_style==1:
   body_mat.albedo_color=color.lightened(.24)
   body_mat.metallic=.22
   body_mat.roughness=.1
   highlight.roughness=.08
  elif token_style==2:
   body_mat.metallic=.82
   body_mat.roughness=.16
   highlight=_material(Color("#ffe0a0"),.88,.17)
  elif token_style==3:
   body_mat.emission_enabled=true
   body_mat.emission=color
   body_mat.emission_energy_multiplier=1.4
   highlight.emission_enabled=true
   highlight.emission=color.lightened(.4)
   highlight.emission_energy_multiplier=1.8
  var base:=CylinderMesh.new()
  base.top_radius=.39
  base.bottom_radius=.43
  base.height=.16
  _make_piece(pawn,base,.12,dark_mat)
  var stem:=CylinderMesh.new()
  stem.top_radius=.23
  stem.bottom_radius=.36
  stem.height=.66
  _make_piece(pawn,stem,.51,body_mat)
  var head:=SphereMesh.new()
  head.radius=.28
  head.height=.56
  _make_piece(pawn,head,.91,highlight)
  var ring:=TorusMesh.new()
  ring.inner_radius=.31
  ring.outer_radius=.37
  _make_piece(pawn,ring,.19,highlight)
  board_geometry.add_child(pawn)
  return pawn
 func _build_tokens() -> void:
  token_models.clear()
  for p in range(4):
   var row:Array=[]
   for t in range(4):
    var pawn:=_make_pawn(game.theme_colors[p])
    row.append(pawn)
   token_models.append(row)
 func _process(_delta: float) -> void:
  if game==null or token_models.is_empty(): return
  for p in range(game.players.size()):
   for t in range(4):
    var pawn:Node3D=token_models[p][t]
    var progress:int=game.players[p].tokens[t]
    pawn.visible=progress!=57
    if pawn.visible:
     var cell:Vector2i=game.token_cell(p,t)
     pawn.position=Vector3(cell.x-7,.28,cell.y-7)
     var stacked:Array=game.tokens_at_cell(cell)
     if stacked.size()>1:
      var offsets=[Vector2(-.22,-.22),Vector2(.22,-.22),Vector2(-.22,.22),Vector2(.22,.22)]
      var idx:int=stacked.find(Vector2i(p,t))
      pawn.position.x+=offsets[idx%4].x
      pawn.position.z+=offsets[idx%4].y
 func _gui_input(event: InputEvent) -> void:
  var pressed:=false
  var point:=Vector2.ZERO
  if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
   pressed=true
   point=event.position
  elif event is InputEventScreenTouch and event.pressed:
   pressed=true
   point=event.position
  if not pressed or game==null or camera_3d==null: return
  if size.x<=0.0 or size.y<=0.0: return
  point*=Vector2(viewport_3d.size)/size
  var origin:=camera_3d.project_ray_origin(point)
  var direction:=camera_3d.project_ray_normal(point)
  var hit=Plane(Vector3.UP,.2).intersects_ray(origin,direction)
  if hit==null: return
  var best:=INF
  var selected:=Vector2i(-1,-1)
  for p in range(game.players.size()):
   for t in range(4):
    if game.players[p].tokens[t]==57: continue
    var cell:Vector2i=game.token_cell(p,t)
    var center:=Vector3(cell.x-7,.2,cell.y-7)
    var d:=Vector2(hit.x,hit.z).distance_to(Vector2(center.x,center.z))
    if d<best:
     best=d
     selected=Vector2i(p,t)
  if selected.x>=0 and best<.78:
   game.on_token_tap(selected.x,selected.y)

var players: Array[Dictionary] = []
var turn := 0
var dice: Array[int] = []
var used: Array[bool] = []
var selected_die := 0
var pending_dice := 0
var rolling := false
var consecutive_sixes := 0
var turn_had_six := false
var game_over := false
var armed_token := Vector2i(-1,-1)
var mode := "solo"
var settings := {"dice_count":2,"dice_mode":"together","extra_six":true,"triple_six":true,"difficulty":"hard","sound":true,"board_theme":0,"token_style":0,"dice_style":0}
var theme_colors := [COLORS[0],COLORS[1],COLORS[2],COLORS[3]]
var board: Board3DView
var root_box: VBoxContainer
var setup_panel: VBoxContainer
var game_panel: VBoxContainer
var settings_panel: VBoxContainer
var player_count_option: OptionButton
var mode_option: OptionButton
var seat_options: Array[OptionButton] = []
var turn_label: Label
var message_label: Label
var dice_labels: Array[Die3DView] = []
var roll_button: Button
var profiles_box: HBoxContainer
var settings_return := "setup"

func _ready() -> void:
 randomize()
 _load_settings()
 _build_ui()
 _show_setup()

func _build_ui() -> void:
 var bg := ColorRect.new()
 bg.color=Color("#080f22")
 bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(bg)
 var scroll := ScrollContainer.new()
 scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(scroll)
 root_box=VBoxContainer.new()
 root_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 root_box.add_theme_constant_override("separation",12)
 scroll.add_child(root_box)
 var header := HBoxContainer.new()
 root_box.add_child(header)
 var title := Label.new()
 title.text="♛  LUDO ROYALE"
 title.add_theme_font_size_override("font_size",28)
 title.add_theme_color_override("font_color",Color("#f4ce78"))
 title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 header.add_child(title)
 var settings_btn := _button("⚙",false)
 settings_btn.pressed.connect(_open_settings)
 header.add_child(settings_btn)
 setup_panel=VBoxContainer.new()
 setup_panel.add_theme_constant_override("separation",12)
 root_box.add_child(setup_panel)
 _build_setup()
 game_panel=VBoxContainer.new()
 game_panel.add_theme_constant_override("separation",10)
 root_box.add_child(game_panel)
 _build_game()
 settings_panel=VBoxContainer.new()
 settings_panel.add_theme_constant_override("separation",12)
 root_box.add_child(settings_panel)
 _build_settings_panel()

func _button(text_value: String, primary: bool) -> Button:
 var b := Button.new()
 b.text=text_value
 b.custom_minimum_size=Vector2(0,52)
 b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 b.add_theme_font_size_override("font_size",17)
 b.add_theme_color_override("font_color",Color("#ffffff"))
 var style := StyleBoxFlat.new()
 style.bg_color=Color("#b88636") if primary else Color("#263b60")
 style.corner_radius_top_left=14; style.corner_radius_top_right=14
 style.corner_radius_bottom_left=14; style.corner_radius_bottom_right=14
 style.border_width_left=1; style.border_width_right=1; style.border_width_top=1; style.border_width_bottom=1
 style.border_color=Color("#f6d88c")
 b.add_theme_stylebox_override("normal",style)
 var hover := style.duplicate()
 hover.bg_color=style.bg_color.lightened(.14)
 b.add_theme_stylebox_override("hover",hover)
 return b

func _label(text_value: String, size_value: int=16) -> Label:
 var l := Label.new()
 l.text=text_value
 l.add_theme_font_size_override("font_size",size_value)
 l.add_theme_color_override("font_color",Color("#f1f4ff"))
 return l

func _option(items: Array[String], selected: int=0) -> OptionButton:
 var o := OptionButton.new()
 o.custom_minimum_size=Vector2(0,48)
 for item in items: o.add_item(item)
 o.select(clampi(selected,0,items.size()-1))
 return o

func _build_setup() -> void:
 setup_panel.add_child(_label("نیا میچ",24))
 setup_panel.add_child(_label("کھلاڑیوں کی تعداد"))
 player_count_option=_option(["2 کھلاڑی","3 کھلاڑی","4 کھلاڑی"],2)
 setup_panel.add_child(player_count_option)
 setup_panel.add_child(_label("گیم موڈ"))
 mode_option=_option(["سب کے لیے الگ","2 بمقابلہ 2 ٹیم"],0)
 setup_panel.add_child(mode_option)
 setup_panel.add_child(_label("کھلاڑیوں کی ترتیب"))
 var seats := GridContainer.new()
 seats.columns=2
 setup_panel.add_child(seats)
 seat_options.clear()
 for i in range(4):
  var wrap := VBoxContainer.new()
  seats.add_child(wrap)
  wrap.add_child(_label(COLOR_NAMES[i]))
  var o := _option(["انسان","کمپیوٹر"],0 if i==0 else 1)
  seat_options.append(o)
  wrap.add_child(o)
 var start := _button("گیم شروع کریں",true)
 start.pressed.connect(start_game)
 setup_panel.add_child(start)
 player_count_option.item_selected.connect(func(_i): _refresh_setup())
 mode_option.item_selected.connect(func(_i): _refresh_setup())
 _refresh_setup()

func _refresh_setup() -> void:
 var count := player_count_option.selected+2
 if mode_option.selected==1: player_count_option.select(2); count=4
 for i in range(4):
  seat_options[i].get_parent().visible=i<count
 mode="team" if mode_option.selected==1 else "solo"

func _build_game() -> void:
 turn_label=_label("باری",22)
 game_panel.add_child(turn_label)
 profiles_box=HBoxContainer.new()
 profiles_box.add_theme_constant_override("separation",5)
 game_panel.add_child(profiles_box)
 board=Board3DView.new()
 board.custom_minimum_size=Vector2(300,300)
 board.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 board.size_flags_vertical=Control.SIZE_EXPAND_FILL
 board.game=self
 game_panel.add_child(board)
 var dice_row := HBoxContainer.new()
 dice_row.alignment=BoxContainer.ALIGNMENT_CENTER
 game_panel.add_child(dice_row)
 for i in range(2):
  var d:=Die3DView.new()
  d.custom_minimum_size=Vector2(88,88)
  var die_index:=dice_labels.size()
  d.die_pressed.connect(func(): _choose_die(die_index))
  dice_labels.append(d)
  dice_row.add_child(d)
 roll_button=_button("🎲 ڈائس رول",true)
 roll_button.pressed.connect(roll)
 game_panel.add_child(roll_button)
 message_label=_label("ڈائس رول کریں۔",16)
 message_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 game_panel.add_child(message_label)
 var row := HBoxContainer.new()
 game_panel.add_child(row)
 var new_btn := _button("نیا میچ",false)
 new_btn.pressed.connect(_show_setup)
 row.add_child(new_btn)
 var set_btn := _button("سیٹنگز",false)
 set_btn.pressed.connect(_open_settings)
 row.add_child(set_btn)
 game_panel.hide()

func _build_settings_panel() -> void:
 settings_panel.add_child(_label("گیم سیٹنگز",24))
 settings_panel.add_child(_label("ڈائس کی تعداد"))
 var dc := _option(["ایک ڈائس","دو ڈائس"],1)
 settings_panel.add_child(dc)
 dc.item_selected.connect(func(i): settings.dice_count=i+1; _save_settings())
 settings_panel.add_child(_label("دو ڈائس کا طریقہ"))
 var dm := _option(["دونوں اکٹھے رول","ایک کے بعد دوسرا"],0 if settings.dice_mode=="together" else 1)
 settings_panel.add_child(dm)
 dm.item_selected.connect(func(i): settings.dice_mode="together" if i==0 else "sequential"; _save_settings())
 settings_panel.add_child(_label("بورڈ تھیم"))
 var bt := _option(["Royal Gold","Midnight","Emerald","Ocean","Sunset"],int(settings.board_theme))
 settings_panel.add_child(bt)
 bt.item_selected.connect(func(i): settings.board_theme=i; _apply_theme())
 settings_panel.add_child(_label("ٹوکن اسٹائل"))
 var ts := _option(["Classic 3D","Crystal","Royal","Neon"],int(settings.token_style))
 settings_panel.add_child(ts)
 ts.item_selected.connect(func(i): settings.token_style=i; _save_settings(); board.rebuild_visuals())
 settings_panel.add_child(_label("ڈائس اسٹائل"))
 var ds := _option(["Gold 3D","Crystal","Ruby","Sapphire","Obsidian"],int(settings.dice_style))
 settings_panel.add_child(ds)
 ds.item_selected.connect(func(i): settings.dice_style=i; _save_settings(); _render())
 var diff := _option(["Easy","Hard","Perfect"],["easy","hard","perfect"].find(settings.difficulty))
 settings_panel.add_child(_label("کمپیوٹر کی سطح"))
 settings_panel.add_child(diff)
 diff.item_selected.connect(func(i): settings.difficulty=["easy","hard","perfect"][i]; _save_settings())
 var extra := CheckButton.new()
 extra.text="چھ پر اضافی باری"
 extra.button_pressed=settings.extra_six
 settings_panel.add_child(extra)
 extra.toggled.connect(func(v): settings.extra_six=v; _save_settings())
 var triple := CheckButton.new()
 triple.text="تین مسلسل چھ پر باری ختم"
 triple.button_pressed=settings.triple_six
 settings_panel.add_child(triple)
 triple.toggled.connect(func(v): settings.triple_six=v; _save_settings())
 var sound := CheckButton.new()
 sound.text="آواز کے اثرات"
 sound.button_pressed=settings.sound
 settings_panel.add_child(sound)
 sound.toggled.connect(func(v): settings.sound=v; _save_settings())
 var back := _button("واپس",true)
 back.pressed.connect(func(): settings_panel.hide(); setup_panel.show() if settings_return=="setup" else game_panel.show())
 settings_panel.add_child(back)
 settings_panel.hide()

func _open_settings() -> void:
 settings_return="game" if game_panel.visible else "setup"
 setup_panel.hide(); game_panel.hide(); settings_panel.show()

func _show_setup() -> void:
 game_panel.hide(); settings_panel.hide(); setup_panel.show()

func _load_settings() -> void:
 var cfg:=ConfigFile.new()
 if cfg.load("user://settings.cfg")==OK:
  for k in settings.keys(): settings[k]=cfg.get_value("game",k,settings[k])

func _save_settings() -> void:
 var cfg:=ConfigFile.new()
 for k in settings.keys(): cfg.set_value("game",k,settings[k])
 cfg.save("user://settings.cfg")

func _apply_dice_style() -> void:
 var palettes := [[Color("#fff0b5"),Color("#b77a22"),Color("#55300d")],[Color("#e5f8ff"),Color("#78b5d3"),Color("#164766")],[Color("#ffc2d0"),Color("#d62d58"),Color("#650d27")],[Color("#bfe6ff"),Color("#287acb"),Color("#082f70")],[Color("#d7deeb"),Color("#303849"),Color("#090d16")]]
 var palette:Array = palettes[clampi(int(settings.dice_style),0,4)]
 for label in dice_labels:
  label.palette=palette
  label.queue_redraw()

func _play_sound(kind: String="tap") -> void:
 if not settings.sound: return
 var rate:=22050
 var freq:=520.0 if kind=="roll" else (820.0 if kind=="capture" else (960.0 if kind=="finish" else 650.0))
 var wav:=AudioStreamWAV.new()
 wav.format=AudioStreamWAV.FORMAT_16_BITS
 wav.mix_rate=rate
 wav.stereo=false
 var bytes:=PackedByteArray()
 for i in range(int(rate*.11)):
  var envelope:=1.0-float(i)/float(rate*.11)
  var sample:=int(sin(TAU*freq*float(i)/rate)*9000.0*envelope)
  bytes.append(sample & 255)
  bytes.append((sample >> 8) & 255)
 wav.data=bytes
 var player:=AudioStreamPlayer.new()
 player.stream=wav
 add_child(player)
 player.finished.connect(player.queue_free)
 player.play()

func _apply_theme() -> void:
 var palettes := [
  COLORS,
  [Color("#b3bed3"),Color("#9bcbb2"),Color("#f0d28b"),Color("#9bbde5")],
  [Color("#c3edda"),Color("#9dd9bf"),Color("#f1e1a2"),Color("#a4c5e9")],
  [Color("#b8e7f5"),Color("#9bd2e8"),Color("#f4e1aa"),Color("#acd4f2")],
  [Color("#ffd1bd"),Color("#f3b5a0"),Color("#f5d39b"),Color("#d4b0cf")]
 ]
 theme_colors=palettes[clampi(int(settings.board_theme),0,palettes.size()-1)]
 if is_instance_valid(board): board.rebuild_visuals()
 _save_settings()

func start_game() -> void:
 var count:=player_count_option.selected+2
 if mode=="team": count=4
 players.clear()
 for i in range(count):
  players.append({"color":i,"type":"human" if seat_options[i].selected==0 else "ai","team":i%2,"tokens":[-1,-1,-1,-1],"finished":0,"left":false})
 turn=0; dice.clear(); used.clear(); selected_die=0; pending_dice=0
 consecutive_sixes=0; turn_had_six=false; game_over=false; armed_token=Vector2i(-1,-1)
 _apply_theme(); setup_panel.hide(); settings_panel.hide(); game_panel.show()
 board.queue_redraw(); _render()
 for step in ["3","2","1","LET'S GO!"]:
  message_label.text=step
  await get_tree().create_timer(.38).timeout
 _message("میچ شروع ہوگیا۔")
 if players[turn].type=="ai": _ai_turn()

func token_cell(p: int,t: int) -> Vector2i:
 var v:int=players[p].tokens[t]
 if v<0: return HOME_SLOTS[p][t]
 if v<52: return PATH[(STARTS[p]+v)%52]
 if v<57: return LANES[p][v-52]
 return Vector2i(7,7)

func tokens_at_cell(cell: Vector2i) -> Array[Vector2i]:
 var found:Array[Vector2i]=[]
 for p in range(players.size()):
  for t in range(4):
   if players[p].tokens[t]!=57 and token_cell(p,t)==cell: found.append(Vector2i(p,t))
 return found

func _has_blockade_at(p: int, progress: int) -> bool:
 if progress<0 or progress>=52: return false
 var square: int = (STARTS[p]+progress)%52
 for q in range(players.size()):
  if q==p: continue
  var stacked:=0
  for token_progress in players[q].tokens:
   if token_progress>=0 and token_progress<52 and (STARTS[q]+token_progress)%52==square:
    stacked+=1
  if stacked>=2: return true
 return false

func legal_moves(p: int,d: int) -> Array[int]:
 var out:Array[int]=[]
 for t in range(4):
  var v:int=players[p].tokens[t]
  if v==-1 and d==6:
   if not _has_blockade_at(p,0): out.append(t)
  elif v>=0 and v+d<=57:
   var blocked:=false
   for step in range(1,d+1):
    if v+step<52 and _has_blockade_at(p,v+step):
     blocked=true
     break
   if not blocked: out.append(t)
 return out

func on_token_tap(p: int,t: int) -> void:
 if game_over or p!=turn or players[p].type=="ai" or dice.is_empty(): return
 if used[selected_die] or t not in legal_moves(turn,dice[selected_die]):
  _message("اس ڈائس سے یہ ٹوکن نہیں چل سکتا۔"); return
 if armed_token==Vector2i(p,t):
  _move_token(p,t)
 else:
  armed_token=Vector2i(p,t)
  _message("منتخب ٹوکن دوبارہ دبائیں، یہ چال مکمل کرے گا۔")
  board.queue_redraw()

func _animate_dice_roll() -> void:
 for frame in range(9):
  for i in range(dice_labels.size()):
   if i==0 or int(settings.dice_count)==2:
    dice_labels[i].value=randi_range(1,6); dice_labels[i].queue_redraw()
  await get_tree().create_timer(.055).timeout

func roll() -> void:
 if game_over or rolling or not dice.is_empty() or pending_dice!=0: return
 rolling=true
 pending_dice=-1
 armed_token=Vector2i(-1,-1); turn_had_six=false
 roll_button.disabled=true
 _play_sound("roll")
 await _animate_dice_roll()
 rolling=false
 pending_dice=0
 if game_over: return
 var count:int=int(settings.dice_count)
 if count==2 and settings.dice_mode=="together":
  dice=[_roll_die(),_roll_die()]; used=[false,false]
  if not _register_dice(dice): return
  selected_die=0
  _message("دونوں ڈائس رول ہوگئے۔ پہلے استعمال ہونے والا ڈائس منتخب کریں۔")
 else:
  pending_dice=count
  _roll_next()
 _render()
 if players[turn].type=="ai": await get_tree().create_timer(.4).timeout; _ai_turn()

func _roll_die() -> int:
 # Every player receives a fair, independent six-sided random roll.
 return randi_range(1,6)

func _register_dice(values: Array) -> bool:
 for v in values:
  if v==6: consecutive_sixes+=1; turn_had_six=true
  else: consecutive_sixes=0
  if settings.triple_six and consecutive_sixes>=3:
   dice.clear(); used.clear(); pending_dice=0; consecutive_sixes=0
   _next_turn(); _message("تین مسلسل چھ آنے پر باری ختم ہوگئی۔")
   return false
 return true

func _roll_next() -> void:
 if pending_dice<=0: return
 pending_dice-=1
 dice.append(_roll_die()); used.append(false); selected_die=dice.size()-1
 if not _register_dice([dice[-1]]): return

func _move_token(p: int,t: int) -> void:
 var d:=dice[selected_die]
 var old:int=players[p].tokens[t]
 players[p].tokens[t]=0 if old==-1 else old+d
 used[selected_die]=true; armed_token=Vector2i(-1,-1)
 var captured:=_capture(p,t)
 _play_sound("move")
 if captured: _play_sound("capture")
 if players[p].tokens[t]==57:
  _play_sound("finish")
  players[p].finished+=1
  _message(COLOR_NAMES[p]+" کا ٹوکن گھر پہنچ گیا!")
 elif captured: _message("مخالف کا ٹوکن واپس گھر بھیج دیا!")
 else: _message(COLOR_NAMES[p]+" نے چال چل دی۔")
 if _check_winner(): _render(); return
 var next:=used.find(false)
 if next>=0: selected_die=next
 elif pending_dice>0: _roll_next()
 else: _finish_turn()
 _render()
 if not game_over and players[turn].type=="ai": _ai_turn()

func _capture(p: int,t: int) -> bool:
 var v:int=players[p].tokens[t]
 if v<0 or v>=52: return false
 var square: int = (STARTS[p]+v)%52
 if square in SAFE: return false
 var target_player:=-1
 var target_token:=-1
 var enemy_count:=0
 for q in range(players.size()):
  if q==p or players[q].left: continue
  if mode=="team" and players[q].team==players[p].team: continue
  for j in range(4):
   var x:int=players[q].tokens[j]
   if x>=0 and x<52 and (STARTS[q]+x)%52==square:
    enemy_count+=1
    target_player=q
    target_token=j
 # A pair of opposing pawns forms a blockade and cannot be captured.
 if enemy_count==1:
  players[target_player].tokens[target_token]=-1
  return true
 return false

func _finish_turn() -> void:
 var got_six:=turn_had_six or 6 in dice
 dice.clear(); used.clear(); pending_dice=0; selected_die=0
 if got_six and settings.extra_six:
  turn_had_six=false; _message("چھ آیا تھا، اضافی باری!")
 else: _next_turn()

func _next_turn() -> void:
 armed_token=Vector2i(-1,-1); dice.clear(); used.clear(); pending_dice=0
 consecutive_sixes=0; turn_had_six=false
 if _check_winner(): return
 for step in range(1,players.size()+1):
  var candidate:=(turn+step)%players.size()
  if not players[candidate].left and players[candidate].finished<4:
   turn=candidate; break
 _render()
 if players[turn].type=="ai": _ai_turn()

func _check_winner() -> bool:
 var active_players:=0
 for player in players:
  if not player.left: active_players+=1
 if active_players==0:
  game_over=true; _message("میچ ختم ہوگیا۔"); return true
 if mode=="team":
  for team in range(2):
   var total:=0
   for p in players:
    if p.team==team: total+=p.finished
   if total==8:
    game_over=true; _message("ٹیم "+("A" if team==0 else "B")+" جیت گئی!"); return true
 else:
  if active_players==1:
   for p in players:
    if not p.left:
     game_over=true; _message(COLOR_NAMES[p.color]+" جیت گیا!"); return true
  for p in players:
   if p.finished==4:
    game_over=true; _message(COLOR_NAMES[p.color]+" جیت گیا!"); return true
 return false

func _ai_turn() -> void:
 if game_over or players.is_empty() or players[turn].type!="ai": return
 if dice.is_empty():
  await get_tree().create_timer(.35).timeout
  if not game_over: roll()
  return
 var choices:Array[Dictionary]=[]
 for di in range(dice.size()):
  if used[di]: continue
  for t in legal_moves(turn,dice[di]):
   choices.append({"die":di,"token":t,"score":_score_move(turn,t,dice[di])})
 if choices.is_empty():
  used.fill(true)
  if pending_dice>0: _roll_next(); _render(); await get_tree().create_timer(.3).timeout; _ai_turn()
  else: _finish_turn(); _render()
  return
 choices.sort_custom(func(a,b): return a.score>b.score)
 var pick:int= randi_range(0,choices.size()-1) if settings.difficulty=="easy" else (randi_range(0,min(1,choices.size()-1)) if settings.difficulty=="hard" and randf()<.12 else 0)
 selected_die=choices[pick].die
 await get_tree().create_timer(.45).timeout
 if game_over: return
 _move_token(turn,choices[pick].token)

func _score_move(p: int,t: int,d: int) -> int:
 var old:int=players[p].tokens[t]
 var nxt:int=0 if old==-1 else old+d
 var score:=nxt*5
 if nxt==57: score+=10000
 if old==-1: score+=350
 if nxt>=52: score+=250
 if nxt<52:
  var square: int = (STARTS[p]+nxt)%52
  if square in SAFE: score+=180
  for q in range(players.size()):
   if q==p or (mode=="team" and players[q].team==players[p].team): continue
   for x in players[q].tokens:
    if x>=0 and x<52 and (STARTS[q]+x)%52==square: score+=1800
 return score

func _die_face(value: int) -> String:
 var faces := ["⚀","⚁","⚂","⚃","⚄","⚅"]
 return faces[clampi(value,1,6)-1]

func _render() -> void:
 if not is_instance_valid(board): return
 _apply_dice_style()
 board.queue_redraw()
 turn_label.text="باری: "+COLOR_NAMES[players[turn].color] if not players.is_empty() else "باری"
 for old_child in profiles_box.get_children(): old_child.queue_free()
 for i in range(players.size()):
  var b:=Button.new()
  b.text=COLOR_NAMES[i]+"  "+str(players[i].finished)+"/4"
  b.custom_minimum_size=Vector2(0,42)
  b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  b.pressed.connect(func(): _show_profile(i))
  profiles_box.add_child(b)
 for i in range(2):
  dice_labels[i].value=dice[i] if i<dice.size() else 0
  dice_labels[i].selected=(i==selected_die and i<dice.size() and not used[i])
  dice_labels[i].inactive=(i>=dice.size() or used[i])
  dice_labels[i].visible=(i==0 or int(settings.dice_count)==2)
  dice_labels[i].queue_redraw()
 roll_button.disabled=game_over or rolling or not dice.is_empty() or pending_dice!=0
 roll_button.text="ڈائس رول" if dice.is_empty() else "چال منتخب کریں"

func _choose_die(i: int) -> void:
 if i<0 or i>=dice.size() or used[i] or game_over: return
 selected_die=i
 if legal_moves(turn,dice[i]).is_empty():
  used[i]=true
  var other:=used.find(false)
  if other>=0: selected_die=other
  elif pending_dice>0: _roll_next()
  else: _finish_turn()
 _render()

func _message(value: String) -> void:
 if is_instance_valid(message_label): message_label.text=value
 if is_instance_valid(turn_label) and not players.is_empty(): turn_label.text="باری: "+COLOR_NAMES[turn]
 _render()

func _show_profile(i: int) -> void:
 var popup:=PopupPanel.new()
 var box:=VBoxContainer.new()
 box.custom_minimum_size=Vector2(260,0)
 box.add_theme_constant_override("separation",10)
 var type_label:="انسان"
 if players[i]["type"]=="ai": type_label="کمپیوٹر"
 box.add_child(_label(COLOR_NAMES[i]+" — پروفائل",20))
 box.add_child(_label(type_label+" • گھر پہنچے ٹوکن: "+str(players[i]["finished"])+"/4",14))
 if players[i]["type"]=="human":
  var switch_btn:=_button("کمپیوٹر کو کنٹرول دیں",true)
  switch_btn.pressed.connect(func(): _switch_to_ai(i,popup))
  box.add_child(switch_btn)
 var leave_btn:=_button("کھلاڑی میچ چھوڑے",false)
 leave_btn.pressed.connect(func(): _leave_player(i,popup))
 box.add_child(leave_btn)
 var close_btn:=_button("بند کریں",false)
 close_btn.pressed.connect(func(): popup.hide())
 box.add_child(close_btn)
 popup.add_child(box)
 add_child(popup)
 popup.popup_centered()

func _switch_to_ai(i: int,popup: PopupPanel) -> void:
 players[i]["type"]="ai"
 popup.hide()
 _render()
 if i==turn: _ai_turn()

func _leave_player(i: int,popup: PopupPanel) -> void:
 players[i]["left"]=true
 popup.hide()
 if _check_winner(): _render(); return
 if i==turn: _next_turn()
 else: _render()

func _notification(what: int) -> void:
 if what==NOTIFICATION_WM_GO_BACK_REQUEST:
  if settings_panel.visible: settings_panel.hide(); setup_panel.show() if settings_return=="setup" else game_panel.show()
  elif game_panel.visible: _show_setup()
  else: get_tree().quit()
