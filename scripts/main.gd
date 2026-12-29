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

class BoardView extends Control:
 var game
 func _draw() -> void:
  var side := minf(size.x, size.y)
  var tile := side / 15.0
  var origin := (size - Vector2(side, side)) * 0.5
  draw_rect(Rect2(origin, Vector2(side, side)), Color("#e9e7df"))
  var home_rects := [Rect2(0,0,6,6),Rect2(9,0,6,6),Rect2(9,9,6,6),Rect2(0,9,6,6)]
  for i in range(4):
   var r: Rect2 = home_rects[i]
   draw_rect(Rect2(origin + Vector2(r.position.x,r.position.y)*tile, r.size*tile), game.theme_colors[i])
   var inner := Rect2(origin + Vector2(r.position.x+1,r.position.y+1)*tile, Vector2(4,4)*tile)
   draw_rect(inner, Color("#f8f7f0"))
   for slot in HOME_SLOTS[i]:
    var c := origin + (Vector2(slot)+Vector2(0.5,0.5))*tile
    draw_circle(c, tile*0.36, Color("#d5d5d2"))
    draw_circle(c, tile*0.29, Color("#ffffff"))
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
    var cell := game.token_cell(p,t)
    var pos := origin+(Vector2(cell)+Vector2(0.5,0.5))*tile
    var same := game.tokens_at_cell(cell)
    if same.size()>1:
     var idx := same.find(Vector2i(p,t))
     var offsets := [Vector2(-.16,-.16),Vector2(.16,-.16),Vector2(-.16,.16),Vector2(.16,.16)]
     pos += offsets[idx%4]*tile
    var rad := tile*.32
    if int(game.settings.token_style)==3:
     draw_circle(pos,rad*1.42,Color("#32eaff"))
    draw_circle(pos+Vector2(0,tile*.055),rad*1.12,Color(0,0,0,.28))
    draw_circle(pos,rad,game.theme_colors[p].darkened(.24))
    draw_circle(pos-Vector2(rad*.18,rad*.2),rad*.78,game.theme_colors[p].lightened(.28))
    draw_circle(pos-Vector2(rad*.2,rad*.28),rad*.24,Color(1,1,1,.45))
    if int(game.settings.token_style)==1:
     draw_arc(pos,rad*1.02,0,TAU,32,Color("#d9f8ff"),maxf(1.5,tile*.045),true)
    elif int(game.settings.token_style)==2:
     draw_string(ThemeDB.fallback_font,pos+Vector2(-tile*.16,tile*.12),"♛",HORIZONTAL_ALIGNMENT_CENTER,tile*.32,int(tile*.3),Color("#ffe8a0"))
    if game.armed_token == Vector2i(p,t):
     draw_arc(pos,rad*1.35,0,TAU,40,Color("#ffd66c"),maxf(2,tile*.07),true)
    draw_string(ThemeDB.fallback_font,pos+Vector2(-tile*.11,tile*.12),str(t+1),HORIZONTAL_ALIGNMENT_CENTER,tile*.22,int(tile*.22),Color("#ffffff"))
  draw_rect(Rect2(origin,Vector2(side,side)),Color("#b88d4b"),false,maxf(2,tile*.12))
 func _cell(pos: Vector2, tile: float, fill: Color) -> void:
  draw_rect(Rect2(pos+Vector2(1,1),Vector2(tile-2,tile-2)),fill)
  draw_rect(Rect2(pos+Vector2(1,1),Vector2(tile-2,tile-2)),Color("#36445a"),false,1.0)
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
    var cell := game.token_cell(p,t)
    var center := origin+(Vector2(cell)+Vector2(.5,.5))*tile
    var d := center.distance_to(point)
    if d < best: best=d; best_token=Vector2i(p,t)
  if best_token.x>=0 and best < tile*.8: game.on_token_tap(best_token.x,best_token.y)

var players: Array[Dictionary] = []
var turn := 0
var dice: Array[int] = []
var used: Array[bool] = []
var selected_die := 0
var pending_dice := 0
var consecutive_sixes := 0
var turn_had_six := false
var game_over := false
var armed_token := Vector2i(-1,-1)
var mode := "solo"
var settings := {"dice_count":2,"dice_mode":"together","extra_six":true,"triple_six":true,"difficulty":"hard","sound":true,"board_theme":0,"token_style":0,"dice_style":0}
var theme_colors := [COLORS[0],COLORS[1],COLORS[2],COLORS[3]]
var preselected_winner := -1
var preselected_team := -1
var secret_panel := false
var board: BoardView
var root_box: VBoxContainer
var setup_panel: VBoxContainer
var game_panel: VBoxContainer
var settings_panel: VBoxContainer
var player_count_option: OptionButton
var mode_option: OptionButton
var seat_options: Array[OptionButton] = []
var turn_label: Label
var message_label: Label
var dice_labels: Array[Button] = []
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
 board=BoardView.new()
 board.custom_minimum_size=Vector2(300,300)
 board.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 board.size_flags_vertical=Control.SIZE_EXPAND_FILL
 board.game=self
 game_panel.add_child(board)
 var dice_row := HBoxContainer.new()
 dice_row.alignment=BoxContainer.ALIGNMENT_CENTER
 game_panel.add_child(dice_row)
 for i in range(2):
  var d := Button.new()
  d.text="⚄"
  d.custom_minimum_size=Vector2(76,68)
  d.add_theme_font_size_override("font_size",34)
  d.disabled=true
  var die_index:=dice_labels.size()
  d.pressed.connect(func(): _choose_die(die_index))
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
 ts.item_selected.connect(func(i): settings.token_style=i; _save_settings(); board.queue_redraw())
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
 var palettes := [[Color("#fff0b5"),Color("#b77a22"),Color("#55300d")],[Color("#e5f8ff"),Color("#78b5d3"),Color("#164766")],[Color("#ffc2d0"),Color("#d62d58"),Color("#650d27")],[Color("#bfe6ff"),Color("#287acb"),Color("#082f70")],[Color("#687286"),Color("#171c2a"),Color("#05070d")]]
 var palette:Array = palettes[clampi(int(settings.dice_style),0,4)]
 for label in dice_labels:
  var style:=StyleBoxFlat.new()
  style.bg_color=palette[1]
  style.border_color=palette[0]
  style.set_border_width_all(3)
  style.set_corner_radius_all(17)
  style.shadow_color=Color(0,0,0,.45)
  style.shadow_size=8
  label.add_theme_stylebox_override("normal",style)
  label.add_theme_stylebox_override("disabled",style)
  label.add_theme_color_override("font_color",palette[2])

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

func _apply_dice_style() -> void:
 var palettes := [[Color("#fff0b5"),Color("#b77a22"),Color("#55300d")],[Color("#e5f8ff"),Color("#78b5d3"),Color("#164766")],[Color("#ffc2d0"),Color("#d62d58"),Color("#650d27")],[Color("#bfe6ff"),Color("#287acb"),Color("#082f70")],[Color("#687286"),Color("#171c2a"),Color("#05070d")]]
 var palette:Array = palettes[clampi(int(settings.dice_style),0,4)]
 for label in dice_labels:
  var style:=StyleBoxFlat.new()
  style.bg_color=palette[1]
  style.border_color=palette[0]
  style.set_border_width_all(3)
  style.set_corner_radius_all(17)
  style.shadow_color=Color(0,0,0,.45)
  style.shadow_size=8
  label.add_theme_stylebox_override("normal",style)
  label.add_theme_color_override("font_color",palette[2])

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
 theme_colors=palettes[int(settings.board_theme)]
 if is_instance_valid(board): board.queue_redraw()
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

func legal_moves(p: int,d: int) -> Array[int]:
 var out:Array[int]=[]
 for t in range(4):
  var v:int=players[p].tokens[t]
  if v<57 and ((v==-1 and d==6) or (v>=0 and v+d<=57)): out.append(t)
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

func roll() -> void:
 if game_over or not dice.is_empty() or pending_dice>0: return
 armed_token=Vector2i(-1,-1); turn_had_six=false
 _play_sound("roll")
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
 var value:=randi_range(1,6)
 var favored:=false
 if mode=="team" and preselected_team>=0:
  favored=players[turn].team==preselected_team
 elif preselected_winner>=0:
  favored=players[turn].color==preselected_winner
 if favored:
  if randf()<.62: value=6
 elif (preselected_winner>=0 or preselected_team>=0) and randf()<.48:
  value=randi_range(1,5)
 return value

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
 var square:=(STARTS[p]+v)%52
 if square in SAFE: return false
 var did:=false
 for q in range(players.size()):
  if q==p or players[q].left: continue
  if mode=="team" and players[q].team==players[p].team: continue
  for j in range(4):
   var x:int=players[q].tokens[j]
   if x>=0 and x<52 and (STARTS[q]+x)%52==square:
    players[q].tokens[j]=-1; did=true
 return did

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
  var square:=(STARTS[p]+nxt)%52
  if square in SAFE: score+=180
  for q in range(players.size()):
   if q==p or (mode=="team" and players[q].team==players[p].team): continue
   for x in players[q].tokens:
    if x>=0 and x<52 and (STARTS[q]+x)%52==square: score+=1800
 return score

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
  dice_labels[i].text=("⚄" if dice.is_empty() else str(dice[i])) if i<dice.size() else "⚄"
  dice_labels[i].add_theme_color_override("font_color",Color("#f5d078") if i==selected_die else Color("#ffffff"))
  dice_labels[i].disabled=(i>=dice.size() or used[i])
  dice_labels[i].visible=(i==0 or int(settings.dice_count)==2)
 roll_button.disabled=game_over or not dice.is_empty() or pending_dice>0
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

func _input(event: InputEvent) -> void:
 if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_S:
  _toggle_secret()

func _toggle_secret() -> void:
 if secret_panel: return
 secret_panel=true
 var dialog:=ConfirmationDialog.new()
 dialog.title="Hidden match setup"
 dialog.dialog_text="Winner color (0-3) or -1 for random. Team: 0=A, 1=B, -1=None"
 var box:=VBoxContainer.new()
 var winner:=SpinBox.new(); winner.min_value=-1; winner.max_value=3; winner.value=preselected_winner
 var team:=SpinBox.new(); team.min_value=-1; team.max_value=1; team.value=preselected_team
 box.add_child(_label("Winner color")); box.add_child(winner)
 box.add_child(_label("Winner team")); box.add_child(team)
 dialog.add_child(box)
 dialog.confirmed.connect(func(): preselected_winner=int(winner.value); preselected_team=int(team.value); secret_panel=false)
 dialog.canceled.connect(func(): secret_panel=false)
 add_child(dialog); dialog.popup_centered()

func _notification(what: int) -> void:
 if what==NOTIFICATION_WM_GO_BACK_REQUEST:
  if settings_panel.visible: settings_panel.hide(); setup_panel.show() if settings_return=="setup" else game_panel.show()
  elif game_panel.visible: _show_setup()
  else: get_tree().quit()
