extends Node2D

const HERO = preload("res://assets/heroes.png")
const CITY = preload("res://assets/original_city.jpg")
const ENEMY = preload("res://assets/enemy_sheet.png")
const WORLD = Vector2(2600, 1800)
const VIEW = Vector2(1280, 720)
const SAVE = "user://operation_shadow.json"
var missions: Array = []
var stage := 0
var unlocked := 0
var screen := "menu"
var coop := false
var active := 0
var players: Array = []
var enemies: Array = []
var bullets: Array = []
var drops: Array = []
var sparks: Array = []
var fallen: Array = []
var outfit := 0
var equipped := 0
const STAGE_ART = [preload("res://assets/stages/stage_1.jpg"), preload("res://assets/stages/stage_2.jpg"), preload("res://assets/stages/stage_3.jpg"), preload("res://assets/stages/stage_4.jpg"), preload("res://assets/stages/stage_5.jpg")]
var blocks: Array = []
var camera := Vector2.ZERO
var resources := 0
var armor := 0
var weapon := 0
var clock := 0.0
var touch_move := Vector2.ZERO
var touch_fire := false
var touch_indices := {}
var message := ""
var msg_time := 0.0
var ui: CanvasLayer
var menu_panel: PanelContainer
var menu_box: VBoxContainer
var hud: Label
var touch_layer: Control
var touch_mode := false
var enemy_frames: Array = []
var intro_time := 0.0
var intro_stage := 0


func _ready() -> void:
 for e in range(5):
  var frames := {}
  for pose in ["walk","shoot","cover","death"]:
   var seq: Array = []
   for i in range(4):
    seq.append(load("res://assets/enemy_anim/e%d_%s_%d.png" % [e,pose,i]))
   frames[pose] = seq
  enemy_frames.append(frames)
 var f = FileAccess.open("res://levels/missions.json", FileAccess.READ)
 missions = JSON.parse_string(f.get_as_text())
 if FileAccess.file_exists(SAVE):
  var saved = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
  if saved is Dictionary:
   unlocked = clampi(int(saved.get("unlocked", 0)), 0, 4)
   armor = int(saved.get("armor", 0))
   weapon = clampi(int(saved.get("weapon", 0)), 0, 2)
   outfit = clampi(int(saved.get("outfit", 0)), 0, 2)
   equipped = clampi(int(saved.get("equipped", weapon)), 0, weapon)
   resources = int(saved.get("resources", 0))
 touch_mode = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
 _make_ui()
 show_menu()

func _make_ui() -> void:
 ui = CanvasLayer.new()
 add_child(ui)
 hud = Label.new()
 hud.position = Vector2(20, 14)
 hud.add_theme_font_size_override("font_size", 19)
 hud.add_theme_color_override("font_color", Color("f1e4bd"))
 ui.add_child(hud)
 menu_panel = PanelContainer.new()
 menu_panel.position = Vector2(340, 100)
 menu_panel.custom_minimum_size = Vector2(600, 0)
 ui.add_child(menu_panel)
 menu_box = VBoxContainer.new()
 menu_box.add_theme_constant_override("separation", 10)
 menu_panel.add_child(menu_box)
 touch_layer = Control.new()
 touch_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 touch_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
 ui.add_child(touch_layer)
 if touch_mode:
  _touch_button("UP", Vector2(100, 505), "up")
  _touch_button("LEFT", Vector2(30, 575), "left")
  _touch_button("DOWN", Vector2(100, 575), "down")
  _touch_button("RIGHT", Vector2(170, 575), "right")
  _touch_button("FIRE", Vector2(1130, 570), "fire")
  _touch_button("SWAP", Vector2(1020, 620), "swap")
  _touch_button("COVER", Vector2(1030, 530), "cover")
  _touch_button("RELOAD", Vector2(1120, 480), "reload")
 touch_layer.visible = false

func _touch_button(text: String, pos: Vector2, action: String) -> void:
 var b = Button.new()
 b.text = text
 b.position = pos
 b.size = Vector2(85, 62)
 b.mouse_filter = Control.MOUSE_FILTER_STOP
 touch_layer.add_child(b)
 b.button_down.connect(func(): _touch_action(action, true))
 b.button_up.connect(func(): _touch_action(action, false))

func _touch_action(action: String, down: bool) -> void:
 touch_indices[action] = down
 touch_move = Vector2(float(touch_indices.get("right",false))-float(touch_indices.get("left",false)), float(touch_indices.get("down",false))-float(touch_indices.get("up",false))).limit_length(1.0)
 touch_fire = bool(touch_indices.get("fire", false))
 if down and action == "swap" and not coop: _switch_hero()
 if down and action == "reload" and not players.is_empty(): _reload(players[active if not coop else 0])

func _clear_menu(title: String, description: String) -> void:
 for n in menu_box.get_children():
  menu_box.remove_child(n)
  n.queue_free()
 var heading = Label.new()
 heading.text = title
 heading.add_theme_font_size_override("font_size", 30)
 menu_box.add_child(heading)
 var info = Label.new()
 info.text = description
 info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 info.add_theme_font_size_override("font_size", 17)
 menu_box.add_child(info)
 menu_panel.show()

func _button(text: String, callback: Callable) -> void:
 var b = Button.new()
 b.text = text
 b.custom_minimum_size.y = 39
 b.pressed.connect(callback)
 menu_box.add_child(b)

func show_menu() -> void:
 screen = "menu"
 touch_layer.hide()
 hud.text = ""
 _clear_menu("OPERATION SHADOW", "A father and child fight through the city to uncover Project Shadow.\nSingle player: switch characters with Q. Two-player: both fight independently.")
 _button("STORY / START — SOLO", func(): coop=false; show_story())
 _button("STORY / START — LOCAL CO-OP", func(): coop=true; show_story())
 _button("LEVEL SELECT", show_levels)
 _button("WORKSHOP", show_workshop)
 _button("TOUCH CONTROLS: " + ("ON" if touch_mode else "OFF"), func(): touch_mode = not touch_mode; _rebuild_touch(); show_menu())
 queue_redraw()

func _rebuild_touch() -> void:
 for c in touch_layer.get_children(): c.queue_free()
 if touch_mode:
  _touch_button("UP", Vector2(100,505),"up")
  _touch_button("LEFT", Vector2(30,575),"left")
  _touch_button("DOWN", Vector2(100,575),"down")
  _touch_button("RIGHT", Vector2(170,575),"right")
  _touch_button("FIRE", Vector2(1130,570),"fire")
  _touch_button("SWAP", Vector2(1020,620),"swap")
  _touch_button("COVER", Vector2(1030,530),"cover")
  _touch_button("RELOAD", Vector2(1120,480),"reload")

func show_story() -> void:
 screen = "story"
 _clear_menu("THE SHADOW PROJECT", "A city has fallen silent. The commander and his child follow the trail from an abandoned outpost to the enemy stronghold. Clear the route, gather supplies, and survive together.")
 _button("CONTINUE CAMPAIGN", func(): begin_intro(unlocked))
 _button("LEVEL SELECT", show_levels)
 _button("BACK", show_menu)

func begin_intro(n: int) -> void:
 intro_stage = n
 intro_time = 0.0
 screen = "intro"
 menu_panel.hide()
 hud.text = ""
 touch_layer.hide()
 queue_redraw()

func show_levels() -> void:
 screen = "levels"
 _clear_menu("MISSIONS", "Finish a mission to unlock the next. Choose a mission already unlocked.")
 for i in range(5):
  var idx = i
  var label = "%d. %s%s" % [i+1, missions[i].name, "" if i <= unlocked else "  [LOCKED]"]
  _button(label, func():
   if idx <= unlocked: start_level(idx)
  )
 _button("BACK", show_menu)

func show_workshop() -> void:
 screen = "workshop"
 _clear_menu("WORKSHOP", "Resources: %d     Armor: %d     Weapon: %d\nEarn resources from enemies. Equipment is shared for now." % [resources,armor,weapon+1])
 _button("UPGRADE ARMOR — 10", func():
  if resources >= 10 and armor < 5:
   resources -= 10; armor += 1; save_progress()
  show_workshop()
 )
 _button("UPGRADE WEAPON — 12", func():
  if resources >= 12 and weapon < 2:
   resources -= 12; weapon += 1; equipped = weapon; save_progress()
  show_workshop()
 )
 for i in range(weapon+1):
  var idx: int = i
  _button("EQUIP WEAPON %d%s" % [idx+1, " [ACTIVE]" if idx == equipped else ""], func():
   equipped = idx
   save_progress()
   show_workshop()
  )
 _button("CHANGE OUTFIT — 5", func():
  if resources >= 5:
   resources -= 5
   outfit = (outfit+1)%3
   save_progress()
  show_workshop()
 )
 _button("BACK", show_menu)

func save_progress() -> void:
 var f = FileAccess.open(SAVE, FileAccess.WRITE)
 if f: f.store_string(JSON.stringify({"unlocked":unlocked,"resources":resources,"armor":armor,"weapon":weapon,"outfit":outfit,"equipped":equipped}))

func make_player(pos: Vector2, id: int) -> Dictionary:
 return {"pos":pos,"id":id,"hp":100.0,"armor":float(armor*12),"dir":Vector2.RIGHT,"ammo":20,"reserve":100,"reload":0.0,"cd":0.0,"hit":0.0,"walk":0.0,"cover":false,"moving":false}

func start_level(n: int) -> void:
 stage = n
 screen = "game"
 menu_panel.hide()
 touch_layer.visible = touch_mode
 touch_indices.clear()
 touch_move = Vector2.ZERO
 touch_fire = false
 active = 0
 players = [make_player(Vector2(170,200),0),make_player(Vector2(210,260),1)]
 bullets.clear(); enemies.clear(); drops.clear(); sparks.clear(); fallen.clear(); blocks.clear()
 _build_map()
 var rng = RandomNumberGenerator.new()
 rng.seed = int(missions[stage].seed)
 var attempts := 0
 while enemies.size() < int(missions[stage].count) and attempts < 300:
  attempts += 1
  var p = Vector2(rng.randf_range(600,2450),rng.randf_range(120,1650))
  if _blocked(p,35): continue
  var boss = stage == 4 and enemies.size() == int(missions[stage].count)-1
  enemies.append({"pos":p,"hp":float(180 if boss else 45+stage*10),"max":float(180 if boss else 45+stage*10),"cd":rng.randf_range(.4,2.0),"dir":Vector2.LEFT,"hit":0.0,"move":0.0,"portrait":enemies.size()%5,"boss":boss,"decision":0.0,"cover":false,"fire_flash":0.0,"strafe":1 if rng.randf()>.5 else -1})
 camera = Vector2.ZERO
 message = missions[stage].story
 msg_time = 6.0
 queue_redraw()

func _build_map() -> void:
 # Five explicitly authored sets of solid cover rectangles, in world coordinates.
 var layouts = [
  [[430,80,180,340],[430,600,180,360],[850,380,330,120],[900,1100,120,380],[1360,80,200,350],[1430,720,320,140],[1780,360,150,350],[1940,1150,340,160],[500,1350,230,130]],
  [[380,100,420,140],[420,470,120,500],[800,700,400,110],[850,1200,420,180],[1300,140,130,440],[1500,500,480,140],[1590,1050,130,430],[2000,200,180,330],[2050,1030,330,130]],
  [[350,60,320,340],[350,720,320,320],[350,1360,320,330],[980,60,340,340],[980,720,340,320],[980,1360,340,330],[1620,60,340,340],[1620,720,340,320],[1620,1360,340,330],[2200,700,200,320]],
  [[400,80,140,550],[400,820,140,760],[760,100,440,120],[760,500,440,120],[760,980,440,120],[760,1450,440,120],[1450,120,140,500],[1450,820,140,760],[1800,400,480,130],[1800,1150,480,130]],
  [[350,200,400,130],[350,650,400,130],[350,1100,400,130],[900,80,150,540],[900,820,150,800],[1250,420,450,130],[1250,1100,450,130],[1850,100,160,550],[1850,900,160,700],[2150,700,300,120]]
 ]
 for a in layouts[stage]: blocks.append(Rect2(a[0],a[1],a[2],a[3]))

func _blocked(p: Vector2, r: float=16.0) -> bool:
 if p.x < r or p.y < r or p.x > WORLD.x-r or p.y > WORLD.y-r: return true
 for b in blocks:
  if b.grow(r).has_point(p): return true
 return false

func _slide(pos: Vector2, delta: Vector2) -> Vector2:
 var p = pos
 if not _blocked(p+Vector2(delta.x,0)): p.x += delta.x
 if not _blocked(p+Vector2(0,delta.y)): p.y += delta.y
 return p

func _key(code: Key) -> bool: return Input.is_key_pressed(code)
func _switch_hero() -> void:
 if players.size() < 2: return
 var old: Dictionary = players[active]
 active = 1-active
 players[active].pos = old.pos
 players[active].dir = old.dir

func _reload(p: Dictionary) -> void:
 if p.reload <= 0 and p.ammo < 20 and p.reserve > 0: p.reload = 1.2

func _unhandled_key_input(event: InputEvent) -> void:
 if not event is InputEventKey or not event.pressed or event.echo: return
 if screen == "game":
  match event.keycode:
   KEY_Q:
    if not coop: _switch_hero()
   KEY_R: _reload(players[active if not coop else 0])
   KEY_KP_0: if coop: _reload(players[1])
   KEY_ESCAPE:
    screen = "pause"; touch_layer.hide()
    _clear_menu("PAUSED", "Return to combat or open the main menu.")
    _button("RESUME", func(): screen="game"; menu_panel.hide(); touch_layer.visible=touch_mode)
    _button("RESTART MISSION", func(): start_level(stage))
    _button("MAIN MENU", show_menu)

func _process(delta: float) -> void:
 clock += delta
 if screen == "intro":
  intro_time += delta
  if intro_time >= 7.0: start_level(intro_stage)
  queue_redraw()
  return
 if screen != "game": queue_redraw(); return
 var dt = minf(delta, 0.05)
 msg_time = maxf(0, msg_time-dt)
 var controlled = [0,1] if coop else [active]
 for id in controlled:
  var p: Dictionary = players[id]
  if p.hp <= 0: continue
  var dir = Vector2.ZERO
  var firing = false
  if id == 0 or not coop:
   dir = Vector2(float(_key(KEY_D) or _key(KEY_RIGHT) and not coop)-float(_key(KEY_A) or _key(KEY_LEFT) and not coop),float(_key(KEY_S) or _key(KEY_DOWN) and not coop)-float(_key(KEY_W) or _key(KEY_UP) and not coop)) + touch_move
   firing = _key(KEY_SPACE) or touch_fire
   p.cover = _key(KEY_SHIFT) or bool(touch_indices.get("cover", false))
  else:
   dir = Vector2(float(_key(KEY_RIGHT))-float(_key(KEY_LEFT)),float(_key(KEY_DOWN))-float(_key(KEY_UP)))
   firing = _key(KEY_ENTER) or _key(KEY_KP_ENTER)
   p.cover = _key(KEY_CTRL)
  dir = dir.limit_length(1.0)
  p.moving = dir.length() > 0.05
  if p.moving:
   p.dir = dir.normalized(); p.walk += dt
   var speed = (210.0 if id == 0 else 250.0) * (0.48 if p.cover else 1.0)
   p.pos = _slide(p.pos,dir*speed*dt)
  p.cd = maxf(0,p.cd-dt)
  p.hit = maxf(0,p.hit-dt)
  if p.reload > 0:
   p.reload -= dt
   if p.reload <= 0:
    var take = mini(20-int(p.ammo),int(p.reserve)); p.ammo += take; p.reserve -= take
  if firing and p.cd <= 0 and p.reload <= 0 and p.ammo > 0:
   p.ammo -= 1; p.cd = [0.26,0.20,0.36][equipped]
   _fire(p.pos+p.dir*24,p.dir, true, 16.0+equipped*9)
  if p.ammo == 0 and p.reload <= 0: _reload(p)
 _update_enemies(dt, controlled)
 _update_bullets(dt, controlled)
 _update_drops(controlled)
 for s in sparks: s.pos += s.vel*dt; s.life -= dt
 sparks = sparks.filter(func(s): return s.life > 0)
 var alive = 0
 for id in controlled:
  if players[id].hp > 0: alive += 1
 if alive == 0: _game_over(); return
 if enemies.is_empty():
  for id in controlled:
   if players[id].hp > 0 and players[id].pos.distance_to(Vector2(2460,1640)) < 100: _finish(); return
 var focus: Vector2 = players[controlled[0]].pos
 if coop and players[0].hp > 0 and players[1].hp > 0: focus = (players[0].pos+players[1].pos)/2
 var target = (focus - VIEW/2).clamp(Vector2.ZERO,WORLD-VIEW)
 camera = camera.lerp(target, minf(1.0,dt*7))
 hud.text = _hud_text(controlled)
 queue_redraw()

func _hud_text(controlled: Array) -> String:
 var text = "%d/5  %s    HOSTILES: %d    RESOURCES: %d\n" % [stage+1,missions[stage].name,enemies.size(),resources]
 for id in controlled:
  var p: Dictionary = players[id]
  text += "%s  HP %d  ARM %d  AMMO %d/%d%s     " % ["FATHER" if id == 0 else "CHILD",p.hp,p.armor,p.ammo,p.reserve," RELOADING" if p.reload>0 else ""]
 text += "\n" + (message if msg_time>0 else ("CLEAR — REACH GREEN EXIT" if enemies.is_empty() else "WASD MOVE • SPACE FIRE • R RELOAD • SHIFT CROUCH • Q SWITCH • ESC PAUSE"))
 return text

func _fire(pos: Vector2, dir: Vector2, friendly: bool, damage: float) -> void:
 bullets.append({"pos":pos,"vel":dir.normalized()*(680 if friendly else 410),"friendly":friendly,"damage":damage,"life":3.0})
 _burst(pos, Color("ffc871") if friendly else Color("ff5262"), 4)

func _burst(pos: Vector2, color: Color, count: int) -> void:
 for i in range(count): sparks.append({"pos":pos,"vel":Vector2(randf_range(-120,120),randf_range(-120,120)),"life":randf_range(.15,.5),"color":color})

func _update_enemies(dt: float, controlled: Array) -> void:
 for e in enemies:
  e.cd -= dt
  e.hit = maxf(0,e.hit-dt)
  e.fire_flash = maxf(0,e.fire_flash-dt)
  e.decision -= dt
  var target: Dictionary = players[controlled[0]]
  for id in controlled:
   var candidate: Dictionary = players[id]
   if candidate.hp > 0 and (target.hp <= 0 or candidate.pos.distance_to(e.pos)<target.pos.distance_to(e.pos)): target = candidate
  if target.hp <= 0: continue
  var d: Vector2 = target.pos-e.pos
  var distance = d.length()
  if distance < 800 and distance > 1:
   e.dir = d.normalized()
   if e.decision <= 0:
    e.strafe = -e.strafe
    e.cover = randf() < 0.55 and distance < 520
    e.decision = randf_range(1.5,3.5)
   var velocity: Vector2 = Vector2.ZERO
   if distance > 300: velocity += e.dir
   if distance < 150: velocity -= e.dir
   velocity += e.dir.orthogonal()*e.strafe*0.35
   if e.cover:
    # Move toward a nearby obstacle edge, then hold position.
    var best: Vector2 = e.pos
    var best_dist := 140.0
    for block in blocks:
     var nearest: Vector2 = Vector2(clampf(e.pos.x,block.position.x,block.end.x),clampf(e.pos.y,block.position.y,block.end.y))
     var away: Vector2 = (e.pos-nearest).normalized()
     if away.length_squared() < 0.1: continue
     var candidate: Vector2 = nearest+away*19
     if not _blocked(candidate) and candidate.distance_to(e.pos)<best_dist:
      best=candidate
      best_dist=candidate.distance_to(e.pos)
    velocity = (best-e.pos).normalized() if best_dist > 8 else Vector2.ZERO
   e.pos = _slide(e.pos,velocity.normalized()*(65+stage*6)*dt)
   if velocity.length()>0.05: e.move += dt
   if e.cd <= 0 and distance < 650 and _line_clear(e.pos,target.pos):
    _fire(e.pos+e.dir*22,e.dir.rotated(randf_range(-0.08,0.08)),false,8+stage*2)
    e.fire_flash = 0.22
    e.cd = randf_range(1.1,2.2)
func _line_clear(a: Vector2, b: Vector2) -> bool:
 var d = b-a
 var steps = int(d.length()/15)+1
 for i in range(steps):
  if _blocked(a+d*float(i)/steps,2): return false
 return true

func _update_bullets(dt: float, controlled: Array) -> void:
 for b in bullets:
  var old: Vector2 = b.pos
  b.pos += b.vel*dt
  b.life -= dt
  if not _line_clear(old,b.pos):
   b.life = 0
   _burst(b.pos,Color("f4bc76"),5)
   continue
  if b.friendly:
   for e in enemies:
    if e.hp <= 0: continue
    if e.pos.distance_to(b.pos) < (35 if e.boss else 23):
     e.hp -= b.damage * (0.65 if e.cover else 1.0)
     e.hit = 0.15
     b.life = 0
     _burst(b.pos,Color("e25a55"),6)
     if e.hp <= 0:
      fallen.append({"pos":e.pos,"portrait":e.portrait,"life":1.1,"dir":e.dir})
      # Distinct pickups: health, bandage, armor, or money.
      drops.append({"pos":e.pos,"type":randi()%4,"value":4})
     break
  else:
   for id in controlled:
    var p: Dictionary = players[id]
    if p.hp > 0 and p.pos.distance_to(b.pos)<20:
     var damage: float = b.damage * (0.55 if p.cover else 1.0)
     var absorbed = minf(p.armor,damage*0.55)
     p.armor -= absorbed
     p.hp -= damage-absorbed
     p.hit = .2
     b.life=0
     _burst(b.pos,Color("e25a55"),5)
     break
 enemies = enemies.filter(func(e): return e.hp > 0)
 bullets = bullets.filter(func(b): return b.life > 0)

func _update_drops(controlled: Array) -> void:
 for d in drops.duplicate():
  for id in controlled:
   var p: Dictionary = players[id]
   if p.hp>0 and p.pos.distance_to(d.pos)<32:
    if d.type == 0: p.hp = minf(100,p.hp+35)
    elif d.type == 1: p.hp = minf(100,p.hp+20); p.reserve += 10
    elif d.type == 2: p.armor = minf(60,p.armor+20)
    else: resources += d.value
    _burst(d.pos,Color("efd470"),8)
    drops.erase(d)
    break

func _game_over() -> void:
 screen = "gameover"; touch_layer.hide(); save_progress()
 _clear_menu("GAME OVER", "YOU HAVE BEEN DEFEATED")
 _button("RESTART LEVEL", func(): start_level(stage))
 _button("RETURN TO MAIN MENU", show_menu)

func _finish() -> void:
 if stage < 4: unlocked = maxi(unlocked,stage+1)
 save_progress(); screen = "complete"; touch_layer.hide()
 _clear_menu("MISSION COMPLETE", "The route is clear. " + ("Project Shadow has fallen." if stage==4 else "The next mission is unlocked."))
 if stage < 4: _button("NEXT MISSION", func(): start_level(stage+1))
 _button("WORKSHOP", show_workshop)
 _button("MAIN MENU", show_menu)

func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO,VIEW), Color("101a29"))
 if screen == "intro":
  draw_texture_rect(STAGE_ART[intro_stage],Rect2(Vector2.ZERO,VIEW),false,Color(.65,.65,.65))
  draw_rect(Rect2(0,0,1280,100),Color(0,0,0,.7))
  draw_rect(Rect2(0,490,1280,230),Color(0,0,0,.78))
  draw_string(ThemeDB.fallback_font,Vector2(60,65),"OPERATION SHADOW  /  %02d" % (intro_stage+1),HORIZONTAL_ALIGNMENT_LEFT,-1,34,Color("f1e4bd"))
  draw_string(ThemeDB.fallback_font,Vector2(60,550),missions[intro_stage].name,HORIZONTAL_ALIGNMENT_LEFT,-1,34,Color("f1e4bd"))
  draw_string(ThemeDB.fallback_font,Vector2(60,610),missions[intro_stage].story,HORIZONTAL_ALIGNMENT_LEFT,1150,22,Color.WHITE)
  draw_string(ThemeDB.fallback_font,Vector2(60,675),"SPACE / ESC — SKIP",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("f1e4bd"))
  return
 if screen == "menu" or screen == "story" or screen == "levels" or screen == "workshop":
  draw_texture_rect(CITY,Rect2(Vector2.ZERO,VIEW),false,Color(0.45,0.45,0.45,0.6)); return
 draw_set_transform(-camera)
 draw_texture_rect(STAGE_ART[stage],Rect2(Vector2.ZERO,WORLD),false)
 var exitpos = Vector2(2460,1640)
 draw_circle(exitpos,42,Color(0.1,0.9,0.45,0.25 if not enemies.is_empty() else 0.8))
 for d in drops:
  var colors = [Color("dc5050"),Color("e8e4cf"),Color("6faad4"),Color("e7bc4e")]
  var c: Color = colors[d.type]
  var pos: Vector2 = d.pos
  var bob = sin(clock*3.0)*2.0
  draw_circle(pos+Vector2(0,5),16,Color(0,0,0,.35))
  var box = Rect2(pos+Vector2(-13,-12+bob),Vector2(26,22))
  draw_rect(box,Color("242b32"))
  draw_rect(box.grow(-2),c)
  draw_rect(box.grow(-4),Color(1,1,1,.12),false,1)
  if d.type == 0 or d.type == 1:
   draw_line(pos+Vector2(-7,bob-1),pos+Vector2(7,bob-1),Color.WHITE,4)
   draw_line(pos+Vector2(0,bob-8),pos+Vector2(0,bob+6),Color.WHITE,4)
  elif d.type == 2:
   draw_arc(pos+Vector2(0,bob-1),7,0,TAU,12,Color.WHITE,2)
  else:
   draw_string(ThemeDB.fallback_font,pos+Vector2(-6,5+bob),"$",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
 for f in fallen:
  var frame = clampi(int((1.1-f.life)*4),0,3)
  var tex: Texture2D = enemy_frames[f.portrait]["death"][frame]
  draw_texture_rect(tex,Rect2(f.pos+Vector2(-30,-20),Vector2(60,30)),false,Color(1,1,1,minf(1,f.life*2)))
 var actors: Array = []
 for e in enemies: actors.append({"y":e.pos.y,"enemy":e})
 if coop:
  for p in players: actors.append({"y":p.pos.y,"player":p})
 else: actors.append({"y":players[active].pos.y,"player":players[active]})
 actors.sort_custom(func(a,b): return a.y < b.y)
 for a in actors:
  if a.has("enemy"): _draw_enemy(a.enemy)
  else: _draw_player(a.player)
 for b in bullets:
  var tail: Vector2 = b.pos-b.vel.normalized()*22
  draw_line(tail,b.pos,Color(1,0.42,0.13,0.28),7)
  draw_line(tail,b.pos,Color("ffde8b") if b.friendly else Color("ff9960"),3)
  draw_circle(b.pos,3,Color("fff1c7"))
 for s in sparks: draw_circle(s.pos,3,s.color)
 draw_set_transform(Vector2.ZERO)

func _draw_player(p: Dictionary) -> void:
 var pos: Vector2 = p.pos
 draw_ellipse_shadow(pos)
 var frame = 0
 if p.moving: frame = 1
 if p.cd > 0.05: frame = 3
 var src = Rect2(frame*384,p.id*512,384,512)
 var height = 90.0 if not p.cover else 68.0
 var bob = sin(p.walk*12.0)*2.5 if p.moving else 0.0
 var tint = Color(1,0.5,0.5) if p.hit>0 else Color.WHITE
 if outfit == 1: tint *= Color(0.80,0.92,1.0)
 if outfit == 2: tint *= Color(1.0,0.87,0.72)
 if p.hp <= 0: tint.a = 0.45
 var flip = -1.0 if p.dir.x < -0.1 else 1.0
 draw_set_transform(pos+Vector2(0,bob),0,Vector2(flip,1))
 draw_texture_rect_region(HERO,Rect2(-37,-height+25,75,height),src,tint)
 draw_set_transform(-camera)
 if armor>0: draw_arc(pos+Vector2(0,-25),22,3.3,6.1,12,Color("c0a461"),3)

func _draw_enemy(e: Dictionary) -> void:
 var pos: Vector2 = e.pos
 draw_ellipse_shadow(pos)
 var size = Vector2(56,100) if e.boss else Vector2(43,78)
 var pose = "cover" if e.cover else ("shoot" if e.fire_flash>0 else "walk")
 var frame = int(e.move*7.0)%4 if pose == "walk" else int(clock*6.0)%4
 var tex: Texture2D = enemy_frames[e.portrait][pose][frame]
 if e.cover: size.y *= 0.80
 var bob = sin(e.move*10.0)*1.5 if pose == "walk" else 0.0
 var flip = -1.0 if e.dir.x < -0.1 else 1.0
 draw_set_transform(pos+Vector2(0,bob),0,Vector2(flip,1))
 draw_texture_rect(tex,Rect2(-size.x/2,-size.y+14,size.x,size.y),false,Color(1,.5,.5) if e.hit>0 else Color.WHITE)
 draw_set_transform(-camera)
 if e.fire_flash>0:
  var muzzle = pos+e.dir*25+Vector2(0,-25)
  draw_circle(muzzle,6,Color("ffd67a"))
  draw_circle(muzzle,3,Color.WHITE)
 var bar = pos+Vector2(-25,-size.y-7)
 draw_rect(Rect2(bar,Vector2(50,7)),Color("171b20"))
 draw_rect(Rect2(bar+Vector2(1,1),Vector2(48*clampf(e.hp/e.max,0,1),5)),Color("e65b63"))
 draw_rect(Rect2(bar,Vector2(50,7)),Color("b9a98b"),false,1)

func draw_ellipse_shadow(pos: Vector2) -> void:
 draw_set_transform(pos,0,Vector2(1,0.35))
 draw_circle(Vector2.ZERO,28,Color(0,0,0,.4))
 draw_set_transform(-camera)
