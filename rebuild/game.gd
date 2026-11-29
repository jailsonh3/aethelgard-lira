extends Node2D
var world: Node2D
var ui: CanvasLayer
var hero: CharacterBody2D
var sprite: AnimatedSprite2D
var hud: Label
var portal: Sprite2D
var frames := SpriteFrames.new()
var playing := false
var paused_game := false
var stage := 0
var hp := 5
var gears := 0
var energy := 100.0
var slow := 0.0
var dash := 0.0
var cooldown := 0.0
var attack := 0.0
var invul := 0.0
var facing := 1.0
var coyote := 0.0
var buffer := 0.0
var cast := 0.0
var enemies: Array[Dictionary] = []
var switches: Array[Vector2] = []
var active: Array[int] = []
var names := ["Ruínas Flutuantes","Santuário dos Ecos","Templo do Último Segundo"]
func tex(path: String) -> Texture2D:
	return load("res://assets/"+path+".png") as Texture2D
func _ready() -> void:
	for spec in [["left",KEY_A,KEY_LEFT,JOY_BUTTON_DPAD_LEFT],["right",KEY_D,KEY_RIGHT,JOY_BUTTON_DPAD_RIGHT],["jump",KEY_SPACE,KEY_W,JOY_BUTTON_A],["attack",KEY_J,KEY_J,JOY_BUTTON_X],["slow",KEY_Q,KEY_K,JOY_BUTTON_Y],["dash",KEY_SHIFT,KEY_R,JOY_BUTTON_RIGHT_SHOULDER],["interact",KEY_E,KEY_E,JOY_BUTTON_B],["pulse",KEY_F,KEY_F,JOY_BUTTON_LEFT_SHOULDER],["pause",KEY_ESCAPE,KEY_ESCAPE,JOY_BUTTON_START]]:
		InputMap.add_action(spec[0],0.2)
		for k in [spec[1],spec[2]]:
			var e := InputEventKey.new()
			e.physical_keycode=k
			InputMap.action_add_event(spec[0],e)
		var j := InputEventJoypadButton.new()
		j.button_index=spec[3]
		InputMap.action_add_event(spec[0],j)
	for a in ["left","right"]:
		var m := InputEventJoypadMotion.new()
		m.axis=JOY_AXIS_LEFT_X
		m.axis_value=-1.0 if a=="left" else 1.0
		InputMap.action_add_event(a,m)
	for spec in [["idle",5,6],["walk",7,12],["jump",4,10],["attack",5,18],["cast",7,16]]:
		frames.add_animation(spec[0])
		frames.set_animation_speed(spec[0],spec[2])
		frames.set_animation_loop(spec[0],spec[0] in ["idle","walk"])
		for i in range(spec[1]):
			frames.add_frame(spec[0],tex("lira/%s_%02d"%[spec[0],i]))
	menu()
func reset_scene() -> void:
	for n in get_children():
		remove_child(n)
		n.queue_free()
	world=Node2D.new()
	add_child(world)
	ui=CanvasLayer.new()
	add_child(ui)
func art(path: String,pos: Vector2,sz: Vector2,parent: Node=null) -> Sprite2D:
	var s:=Sprite2D.new()
	s.texture=tex(path)
	s.position=pos
	s.scale=sz/s.texture.get_size()
	(parent if parent!=null else world).add_child(s)
	return s
func label(txt: String,pos: Vector2,sz: int) -> Label:
	var l:=Label.new()
	l.text=txt
	l.position=pos
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",Color("f7dfaa"))
	l.add_theme_color_override("font_shadow_color",Color("081426"))
	l.add_theme_constant_override("shadow_offset_y",2)
	ui.add_child(l)
	return l
func style_box(radius: int) -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=Color(0.03,0.10,0.20,0.87)
	s.border_color=Color("d9b46b")
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	return s
func button(txt: String,pos: Vector2,cb: Callable) -> void:
	var b:=Button.new()
	b.text=txt
	b.position=pos
	b.size=Vector2(290,39)
	b.add_theme_font_size_override("font_size",20)
	b.add_theme_stylebox_override("normal",style_box(6))
	var hover:=style_box(6)
	hover.bg_color=Color("654e2b")
	b.add_theme_stylebox_override("hover",hover)
	b.add_theme_stylebox_override("focus",hover)
	ui.add_child(b)
	b.pressed.connect(cb)
func background() -> void:
	var layer:=CanvasLayer.new()
	layer.layer=-10
	add_child(layer)
	var bg:=ColorRect.new()
	bg.size=Vector2(960,540)
	var sh:=Shader.new()
	sh.code="shader_type canvas_item; void fragment(){COLOR=vec4(mix(vec3(0.025,0.06,0.16),vec3(0.19,0.43,0.65),UV.y),1.0);}"
	var mat:=ShaderMaterial.new()
	mat.shader=sh
	bg.material=mat
	layer.add_child(bg)
	var moon:=ColorRect.new()
	moon.position=Vector2(515,44)
	moon.size=Vector2(84,84)
	var ms:=Shader.new()
	ms.code="shader_type canvas_item; void fragment(){float d=length(UV-vec2(0.5)); COLOR=vec4(vec3(0.79,0.91,1.0),1.0-smoothstep(0.40,0.49,d));}"
	var mm:=ShaderMaterial.new()
	mm.shader=ms
	moon.material=mm
	layer.add_child(moon)
	for i in range(6):
		var s:=art("terrain/island",Vector2(85+i*174,170+sin(i*2.0)*88),Vector2(230,130),layer)
		s.modulate=Color(0.63,0.78,1,0.68)
		var tw:=s.create_tween().set_loops()
		tw.tween_property(s,"position:y",s.position.y+8,3.0).set_trans(Tween.TRANS_SINE)
		tw.tween_property(s,"position:y",s.position.y,3.0).set_trans(Tween.TRANS_SINE)
	var g:=art("terrain/gear",Vector2(785,100),Vector2(280,280),layer)
	g.modulate=Color(1,0.88,0.6,0.5)
	g.create_tween().set_loops().tween_property(g,"rotation",TAU,38.0).from(0.0)
func menu() -> void:
	playing=false
	reset_scene()
	background()
	label("AETHELGARD",Vector2(44,38),52)
	label("— Lira —",Vector2(175,104),28)
	label("As Engrenagens do Tempo se partiram.\nRestaure Aethelgard antes do último segundo.",Vector2(42,152),18)
	art("terrain/island",Vector2(740,430),Vector2(430,195))
	art("terrain/arch",Vector2(857,292),Vector2(167,225))
	art("terrain/banner",Vector2(878,296),Vector2(48,112))
	var a:=AnimatedSprite2D.new()
	a.sprite_frames=frames
	a.position=Vector2(700,300)
	a.scale=Vector2(1.14,1.14)
	a.flip_h=true
	world.add_child(a)
	a.play("cast")
	a.animation_finished.connect(func(): a.play("idle"))
	button("Jogar",Vector2(100,224),new_game)
	button("Continuar",Vector2(100,270),resume_game)
	button("Controles",Vector2(100,316),func(): notice("A/D ou setas • Espaço • J espada • Q tempo • R dash • F pulso • E interagir\nGamepad: A/X/Y/RB/B/LB • Start pausa"))
	button("Configurações / Tela cheia",Vector2(100,362),func(): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN))
	button("Créditos",Vector2(100,408),func(): notice("Aethelgard — Lira | Arte fornecida pelo autor"))
	label("PC • Gamepad • Mobile   |   Godot HTML5",Vector2(250,505),16)
func notice(msg: String) -> void:
	var d:=AcceptDialog.new()
	d.dialog_text=msg
	ui.add_child(d)
	d.popup_centered()
func new_game() -> void:
	stage=0
	gears=0
	hp=5
	start_stage()
func resume_game() -> void:
	var c:=ConfigFile.new()
	if c.load("user://progress.cfg")==OK:
		stage=clampi(int(c.get_value("game","stage",0)),0,2)
		gears=int(c.get_value("game","gears",0))
	else:
		stage=0
		gears=0
	hp=5
	start_stage()
func platform(x: float,y: float,w: float) -> void:
	var body:=StaticBody2D.new()
	body.position=Vector2(x+w/2,y+24)
	world.add_child(body)
	var c:=CollisionShape2D.new()
	var shape:=RectangleShape2D.new()
	shape.size=Vector2(w,48)
	c.shape=shape
	body.add_child(c)
	for i in range(ceili(w/64.0)):
		var width:=minf(64,w-i*64)
		art("terrain/grass",Vector2(x+i*64+width/2,y+32),Vector2(width,64))
func start_stage() -> void:
	reset_scene()
	background()
	enemies.clear()
	switches.clear()
	active.clear()
	energy=100
	slow=0
	dash=0
	attack=0
	cast=0
	cooldown=0
	invul=0
	playing=true
	paused_game=false
	for p in [[0,430,640],[700,430,550],[1310,430,650],[280,325,190],[820,315,220],[1430,310,190]]:
		platform(p[0],p[1],p[2])
	for x in [200,950,1650]:
		art("terrain/arch",Vector2(x,350),Vector2(120,160))
		art("terrain/banner",Vector2(x+65,350),Vector2(40,85))
	art("actors/smith" if stage==1 else "actors/sage",Vector2(350,279),Vector2(70,90))
	for x in ([490,1150] if stage==2 else [490]):
		switches.append(Vector2(x,405))
		art("terrain/lever",Vector2(x,405),Vector2(45,50))
	portal=art("terrain/portal",Vector2(1840,360),Vector2(120,140))
	portal.modulate=Color(0.45,0.5,0.65)
	for x in [820,1480]:
		var actor: String="syn" if stage==2 and x==1480 else ("sentinel" if x==1480 else "fragment")
		var e:=art("actors/"+actor,Vector2(x,385),Vector2(110,105) if actor=="syn" else Vector2(74,80))
		enemies.append({"node":e,"hp":8 if actor=="syn" else 3,"origin":float(x)})
	hero=CharacterBody2D.new()
	hero.position=Vector2(100,380)
	world.add_child(hero)
	var c:=CollisionShape2D.new()
	var shape:=RectangleShape2D.new()
	shape.size=Vector2(28,60)
	c.shape=shape
	hero.add_child(c)
	sprite=AnimatedSprite2D.new()
	sprite.sprite_frames=frames
	sprite.scale=Vector2(0.58,0.58)
	sprite.position=Vector2(0,-19.3)
	hero.add_child(sprite)
	sprite.play("idle")
	var camera:=Camera2D.new()
	camera.position_smoothing_enabled=true
	camera.limit_left=0
	camera.limit_right=1960
	camera.limit_top=0
	camera.limit_bottom=540
	hero.add_child(camera)
	hud=label("",Vector2(18,12),19)
	for spec in [["left","◀",70,465],["right","▶",150,465],["jump","↑",900,465],["attack","J",815,465],["slow","Q",900,380],["dash","R",815,380],["interact","E",730,465],["pulse","F",730,380],["pause","Ⅱ",920,37]]:
		touch(spec[0],spec[1],Vector2(spec[2],spec[3]))
func touch(action: String,title: String,pos: Vector2) -> void:
	var b:=TouchScreenButton.new()
	b.action=action
	b.position=pos
	var s:=CircleShape2D.new()
	s.radius=34
	b.shape=s
	b.shape_centered=false
	ui.add_child(b)
	var panel:=Panel.new()
	panel.position=Vector2(-34,-34)
	panel.size=Vector2(68,68)
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel",style_box(34))
	b.add_child(panel)
	var l:=Label.new()
	l.text=title
	l.size=Vector2(68,68)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size",26)
	panel.add_child(l)
	b.pressed.connect(func(): panel.modulate=Color(1.5,1.4,0.8))
	b.released.connect(func(): panel.modulate=Color.WHITE)
func effect(name: String,pos: Vector2,sz: Vector2,flip: bool=false) -> void:
	var a:=AnimatedSprite2D.new()
	var f:=SpriteFrames.new()
	f.add_animation("fx")
	f.set_animation_loop("fx",false)
	f.set_animation_speed("fx",22)
	for i in range(8):
		f.add_frame("fx",tex("effects/%s_%02d"%[name,i]))
	a.sprite_frames=f
	a.position=pos
	a.scale=sz/f.get_frame_texture("fx",0).get_size()
	a.flip_h=flip
	a.z_index=5
	world.add_child(a)
	a.animation_finished.connect(a.queue_free)
	a.play("fx")
func _physics_process(dt: float) -> void:
	if not playing: return
	if Input.is_action_just_pressed("pause"): paused_game=not paused_game
	if paused_game: return
	var dir:=Input.get_axis("left","right")
	if dir!=0: facing=signf(dir)
	cooldown=maxf(0,cooldown-dt)
	attack=maxf(0,attack-dt)
	cast=maxf(0,cast-dt)
	invul=maxf(0,invul-dt)
	slow=maxf(0,slow-dt)
	dash=maxf(0,dash-dt)
	coyote=0.12 if hero.is_on_floor() else maxf(0,coyote-dt)
	buffer=0.12 if Input.is_action_just_pressed("jump") else maxf(0,buffer-dt)
	if slow<=0: energy=minf(100,energy+dt*8)
	if Input.is_action_just_pressed("slow") and energy>=30:
		energy-=30
		slow=4
		cast=0.42
		effect("clock",hero.position,Vector2(120,120))
	if Input.is_action_just_pressed("dash") and cooldown<=0:
		dash=0.18
		cooldown=0.7
		effect("dash",hero.position,Vector2(130,78),facing<0)
	if buffer>0 and coyote>0:
		hero.velocity.y=-430
		buffer=0
		coyote=0
	if Input.is_action_just_released("jump") and hero.velocity.y<-180: hero.velocity.y=-180
	hero.velocity.y+=950*dt
	hero.velocity.x=move_toward(hero.velocity.x,dir*220,1800*dt)
	if dash>0: hero.velocity=Vector2(facing*500,0)
	hero.move_and_slide()
	if hero.position.y>650:
		hero.position=Vector2(100,380)
		hero.velocity=Vector2.ZERO
		hp-=1
	if Input.is_action_just_pressed("attack") and attack<=0:
		attack=0.32
		effect("slash",hero.position+Vector2(facing*45,0),Vector2(120,85),facing<0)
		strike(100,1)
	if Input.is_action_just_pressed("pulse") and energy>=15:
		energy-=15
		cast=0.42
		effect("pulse",hero.position+Vector2(facing*105,0),Vector2(180,80),facing<0)
		strike(260,1)
	if Input.is_action_just_pressed("interact"):
		for i in range(switches.size()):
			if hero.position.distance_to(switches[i])<100 and not i in active:
				active.append(i)
				art("terrain/hourglass",switches[i]-Vector2(0,65),Vector2(35,55))
				effect("seal",switches[i],Vector2(110,70))
	for e in enemies:
		if e.hp<=0: continue
		var n: Sprite2D=e.node
		var delta:=hero.position.x-n.position.x
		if absf(delta)<300: n.position.x+=signf(delta)*dt*(28 if slow>0 else 85)
		if n.position.distance_to(hero.position)<45 and invul<=0:
			hp-=1
			invul=1.2
			hero.velocity.x=-facing*200
	var state: String="attack" if attack>0 else ("cast" if cast>0 else ("jump" if not hero.is_on_floor() else ("walk" if absf(hero.velocity.x)>20 else "idle")))
	if sprite.animation!=state: sprite.play(state)
	sprite.flip_h=facing<0
	sprite.modulate=Color(0.55,0.95,1) if slow>0 else Color.WHITE
	if invul>0 and int(invul*12)%2==0: sprite.modulate.a=0.5
	var defeated:=true
	for e in enemies:
		if e.hp>0: defeated=false
	var ready:=defeated and active.size()==switches.size()
	portal.modulate=Color.WHITE if ready else Color(0.45,0.5,0.65)
	hud.text="%s  |  ♥ %d/5  |  Tempo %d%%  |  Engrenagens %d/4\nMecanismos %d/%d • %s"%[names[stage],hp,int(energy),gears,active.size(),switches.size(),"Portal aberto" if ready else "Derrote os guardiões e ative as alavancas"]
	if hp<=0:
		hp=5
		start_stage.call_deferred()
		playing=false
	elif ready and hero.position.distance_to(portal.position)<85:
		gears+=2 if stage==2 else 1
		stage+=1
		playing=false
		if stage>=3:
			finish_game.call_deferred()
		else:
			var c:=ConfigFile.new()
			c.set_value("game","stage",stage)
			c.set_value("game","gears",gears)
			c.save("user://progress.cfg")
			start_stage.call_deferred()
func finish_game() -> void:
	menu()
	notice("Aethelgard restaurada! Quatro engrenagens recuperadas.")
func strike(distance: float,damage: int) -> void:
	for e in enemies:
		if e.hp<=0: continue
		var n: Sprite2D=e.node
		if hero.position.distance_to(n.position)<distance and (n.position.x-hero.position.x)*facing>=-15:
			e.hp-=damage
			effect("hit",n.position,Vector2(80,80))
			if e.hp<=0: n.hide()
			else: n.position.x+=facing*35
