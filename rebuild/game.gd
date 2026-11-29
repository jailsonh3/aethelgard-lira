extends Node2D
var world: Node2D
var ui: CanvasLayer
var hero: CharacterBody2D
var sprite: AnimatedSprite2D
var hud: Label
var health_bar: ProgressBar
var time_bar: ProgressBar
var touch_nodes: Array[Node] = []
var checkpoint := Vector2(100,380)
var touch_visible := true
var test_mode := false
var hearts: Array[Sprite2D] = []
var pickups: Array[Dictionary] = []
var npc: Sprite2D
var interaction_hint: Label
var dialogue_open := false
var shield_active := false
var shield_cooldown := 0.0
var freeze_ring: Sprite2D
var defense_ring: Sprite2D
var gear_drop_spawned := false
var stage_gears := 0
var needed_gears := 1
var status_line: Label
var actor_textures: Dictionary = {}
var has_sword := false
var has_watch := false
var inventory_line: Label
var energy_line: Label
var status_timer := 0.0
var action_buttons: Dictionary = {}
var enemy_bars: Array[ProgressBar] = []
var pulses: Array[Dictionary] = []
var attack_hit_pending := false
var attack_facing := 1.0
var fx_cache: Dictionary = {}
var intro_seen := false
var backdrop: Array[Node2D] = []
var backdrop_origins: Array[Vector2] = []
var ambient_time := 0.0
var menu_focus: Button
var pause_overlay: Control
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
	for spec in [["left",KEY_A,KEY_LEFT,JOY_BUTTON_DPAD_LEFT],["right",KEY_D,KEY_RIGHT,JOY_BUTTON_DPAD_RIGHT],["jump",KEY_SPACE,KEY_W,JOY_BUTTON_A],["attack",KEY_J,KEY_J,JOY_BUTTON_X],["slow",KEY_Q,KEY_K,JOY_BUTTON_Y],["dash",KEY_SHIFT,KEY_R,JOY_BUTTON_RIGHT_SHOULDER],["interact",KEY_E,KEY_E,JOY_BUTTON_B],["pulse",KEY_F,KEY_F,JOY_BUTTON_LEFT_SHOULDER],["pause",KEY_ESCAPE,KEY_ESCAPE,JOY_BUTTON_START],["defend",KEY_C,KEY_CTRL,JOY_BUTTON_RIGHT_STICK]]:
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
	for actor in ["fragment","sentinel","syn"]:
		var ts: Array[Texture2D]=[]
		for i in range(5 if actor=="syn" else 3):
			ts.append(tex("actors/%s_%02d"%[actor,i]))
		actor_textures[actor]=ts
	test_mode = "--gameplay-test" in OS.get_cmdline_user_args()
	if test_mode:
		call_deferred("_gameplay_test")
	else:
		menu()
func reset_scene() -> void:
	touch_nodes.clear()
	action_buttons.clear()
	enemy_bars.clear()
	pulses.clear()
	hearts.clear()
	pickups.clear()
	dialogue_open=false
	freeze_ring=null
	defense_ring=null
	backdrop.clear()
	backdrop_origins.clear()
	pause_overlay=null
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
	var normal:=StyleBoxTexture.new()
	normal.texture=tex("ui/button_normal")
	var selected:=StyleBoxTexture.new()
	selected.texture=tex("ui/button_selected")
	b.add_theme_stylebox_override("normal",normal)
	b.add_theme_stylebox_override("hover",selected)
	b.add_theme_stylebox_override("pressed",selected)
	b.add_theme_stylebox_override("focus",selected)
	b.add_theme_color_override("font_color",Color("f3e6c9"))
	b.add_theme_color_override("font_hover_color",Color("fff1b8"))
	ui.add_child(b)
	b.pressed.connect(cb)
	if txt=="Jogar":
		menu_focus=b
		b.grab_focus()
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
		var group:=Node2D.new()
		group.position=Vector2(65+i*183,220+sin(i*2.0)*95)
		layer.add_child(group)
		backdrop.append(group)
		backdrop_origins.append(group.position)
		var s:=art(["terrain/island","terrain/island2","terrain/island3"][i%3],Vector2.ZERO,Vector2(190,112),group)
		art("terrain/ruin",Vector2(0,-65),Vector2(90,50),group).modulate=Color(0.54,0.69,0.92,0.66)
		s.modulate=Color(0.54,0.69,0.92,0.66)
	var g:=art("terrain/clockface",Vector2(785,100),Vector2(235,235),layer)
	g.modulate=Color(1,0.88,0.6,0.32)
	for i in range(52):
		var star:=ColorRect.new()
		star.position=Vector2(fmod(i*137.73,960),fmod(i*63.23,260))
		star.size=Vector2(2,2)
		star.color=Color(0.72,0.88,1,0.22+0.18*sin(i))
		star.mouse_filter=Control.MOUSE_FILTER_IGNORE
		layer.add_child(star)
	g.create_tween().set_loops().tween_property(g,"rotation",TAU,38.0).from(0.0)
func menu() -> void:
	playing=false
	reset_scene()
	background()
	art("ui/title",Vector2(218,78),Vector2(355,137),ui)
	var lore:=label("As Engrenagens do Tempo se partiram.\nLira, a última guardiã, deve restaurar\nAethelgard antes que o último segundo\ndesapareça.",Vector2(45,145),16)
	lore.size=Vector2(350,80)
	lore.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	art("terrain/island",Vector2(745,430),Vector2(430,195))
	art("terrain/arch",Vector2(857,292),Vector2(167,225))
	art("terrain/banner",Vector2(878,296),Vector2(48,112))
	var a:=AnimatedSprite2D.new()
	a.sprite_frames=frames
	a.position=Vector2(700,235)
	a.scale=Vector2(1.22,1.22)
	a.flip_h=true
	world.add_child(a)
	a.play("cast")
	a.animation_finished.connect(func(): a.play("idle"))
	button("Jogar",Vector2(72,235),new_game)
	button("Continuar",Vector2(72,279),resume_game)
	button("Controles",Vector2(72,323),func(): notice("A/D ou setas • Espaço • J espada • Q tempo • R dash • F pulso • E interagir • C defesa\nGamepad: A salto, X ataque, Y tempo, RB dash, B interação, LB pulso, R3 defesa. Start pausa."))
	button("Configurações",Vector2(72,367),settings_menu)
	button("Créditos",Vector2(72,411),func(): notice("Aethelgard — Lira | Arte fornecida pelo autor"))
	label("PC: A/D  Espaço  J  E     |     Mobile: toque nas ações",Vector2(190,505),15)
func notice(msg: String, after: Callable=Callable()) -> void:
	dialogue_open=true
	var overlay:=Control.new()
	overlay.size=Vector2(960,540)
	ui.add_child(overlay)
	var dim:=ColorRect.new()
	dim.size=overlay.size
	dim.color=Color(0.01,0.03,0.09,0.78)
	overlay.add_child(dim)
	var panel:=Panel.new()
	panel.position=Vector2(135,105)
	panel.size=Vector2(690,330)
	panel.clip_contents=true
	panel.add_theme_stylebox_override("panel",style_box(12))
	overlay.add_child(panel)
	var parts:=msg.split("\n\n",true,1)
	var heading:=Label.new()
	heading.add_theme_font_size_override("font_size",24)
	heading.add_theme_color_override("font_color",Color("f1cf8c"))
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(heading)
	heading.position=Vector2(24,16)
	heading.size=Vector2(642,52)
	heading.text=parts[0] if parts.size()>1 else "Aethelgard — Lira"
	var body:=RichTextLabel.new()
	body.fit_content=false
	body.scroll_active=true
	body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("normal_font_size",20)
	body.add_theme_color_override("default_color",Color("f4e9d5"))
	panel.add_child(body)
	body.position=Vector2(34,82)
	body.size=Vector2(622,177)
	body.text=parts[1] if parts.size()>1 else msg
	var close:=Button.new()
	close.text="Começar jornada" if after.is_valid() else "Continuar"
	close.position=Vector2(225,273)
	close.size=Vector2(240,43)
	close.add_theme_stylebox_override("normal",style_box(6))
	panel.add_child(close)
	close.pressed.connect(func():
		overlay.queue_free()
		dialogue_open=false
		if after.is_valid(): after.call()
	)
	close.grab_focus()
func settings_menu() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_WINDOWED)
func new_game() -> void:
	stage=0
	gears=0
	has_sword=false
	has_watch=false
	hp=5
	if test_mode:
		start_stage()
	else:
		notice("PRÓLOGO — O último segundo\n\nO relógio de Aethelgard se partiu e suas ilhas perderam o curso do tempo. Lira, última guardiã, precisa recuperar quatro engrenagens antes que o mundo se desfaça. Procure Aurel nas ruínas: ele conhece o caminho.",start_stage)
func resume_game() -> void:
	var c:=ConfigFile.new()
	if c.load("user://progress.cfg")==OK:
		stage=clampi(int(c.get_value("game","stage",0)),0,2)
		gears=int(c.get_value("game","gears",0))
		has_sword=bool(c.get_value("game","sword",stage>0))
		has_watch=bool(c.get_value("game","watch",stage>0))
	else:
		stage=0
		gears=0
		has_sword=false
		has_watch=false
	hp=5
	start_stage()
func platform(x: float,y: float,w: float, elevated: bool=false) -> void:
	var body:=StaticBody2D.new()
	body.position=Vector2(x+w/2,y+12)
	world.add_child(body)
	var c:=CollisionShape2D.new()
	var shape:=RectangleShape2D.new()
	shape.size=Vector2(w,24)
	c.shape=shape
	c.one_way_collision=elevated
	body.add_child(c)
	for i in range(ceili(w/64.0)):
		var width:=minf(64,w-i*64)
		art("terrain/grass" if i%3!=1 else "terrain/ledge",Vector2(x+i*64+width/2,y+12),Vector2(width,24))
		if i%3==0:
			art("terrain/vine",Vector2(x+i*64+25,y+46),Vector2(55,65)).z_index=-1
		if i%4==1:
			art("terrain/flowers",Vector2(x+i*64+28,y-7),Vector2(45,18))
	if not elevated:
		var chunks:=ceili(w/320.0)
		for j in range(chunks):
			var span:=w/chunks
			var island:=art(["terrain/island","terrain/island2","terrain/island3"][j%3],Vector2(x+span*(j+0.5),y+span*0.25),Vector2(span,span*0.56))
			island.z_index=-3
			island.modulate=Color(0.8,0.87,1.0)
	else:
		art("terrain/island2",Vector2(x+w/2,y+42),Vector2(w,88)).z_index=-3
func start_stage() -> void:
	reset_scene()
	background()
	enemies.clear()
	switches.clear()
	active.clear()
	energy=100
	stage_gears=0
	needed_gears=2 if stage==2 else 1
	gear_drop_spawned=false
	shield_active=false
	shield_cooldown=0
	slow=0
	dash=0
	attack=0
	attack_hit_pending=false
	cast=0
	cooldown=0
	invul=0
	playing=true
	paused_game=false
	var layouts := [[[0,430,640],[700,430,550],[1310,430,650],[280,300,190],[820,295,220],[1430,300,190]],[[0,430,520],[580,430,620],[1260,430,700],[220,300,185],[690,290,220],[1370,300,220]],[[0,430,1960],[320,300,180],[980,290,220],[1500,300,180]]]
	for p in layouts[stage]:
		platform(p[0],p[1],p[2],p[1]<430)
	for x in [200,950,1650]:
		art("terrain/arch",Vector2(x,350),Vector2(120,160))
		art("terrain/banner",Vector2(x+65,350),Vector2(40,85))
	npc=art("actors/smith" if stage==1 else "actors/sage",Vector2(350,378),Vector2(104,104) if stage==1 else Vector2(85,104))
	art("icons/interact",npc.position-Vector2(0,83),Vector2(28,28))
	if stage==1:
		art("terrain/clockface",Vector2(1020,195),Vector2(150,150)).modulate=Color(0.7,0.9,1,0.7)
		art("terrain/ruin",Vector2(1140,380),Vector2(130,95))
	elif stage==2:
		art("terrain/clockface",Vector2(1480,385),Vector2(300,90)).modulate=Color(1,0.8,0.45,0.8)
		for x in [1120,1750]: art("terrain/hourglass",Vector2(x,335),Vector2(65,180))
	if stage==0:
		if not has_sword: spawn_pickup("sword",Vector2(165,393))
		if not has_watch: spawn_pickup("watch",Vector2(245,393))
	spawn_pickup("crystal",Vector2(420,265))
	spawn_pickup("heal",Vector2(1080,395))
	spawn_pickup("crystal",Vector2(1590,275))
	for x in ([490,1150] if stage==2 else [490]):
		switches.append(Vector2(x,405))
		art("terrain/lever",Vector2(x,405),Vector2(45,50))
	portal=art("terrain/portal",Vector2(1840,360),Vector2(120,140))
	portal.modulate=Color(0.45,0.5,0.65)
	for x in [820,1480]:
		var actor: String="syn" if stage==2 and x==1480 else ("sentinel" if x==1480 else "fragment")
		var e:=art("actors/%s_00"%actor,Vector2(x,360 if actor=="syn" else 368),Vector2(216,156) if actor=="syn" else (Vector2(175,125) if actor=="sentinel" else Vector2(142,102)))
		var bar:=ProgressBar.new()
		bar.position=Vector2(-35,-55)
		bar.size=Vector2(70,8)
		bar.max_value=8 if actor=="syn" else 3
		bar.value=bar.max_value
		bar.show_percentage=false
		bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var fill:=StyleBoxFlat.new()
		fill.bg_color=Color("ed6875")
		bar.add_theme_stylebox_override("fill",fill)
		world.add_child(bar)
		enemy_bars.append(bar)
		enemies.append({"node":e,"hp":8 if actor=="syn" else 3,"max_hp":8 if actor=="syn" else 3,"origin":float(x),"actor":actor,"anim":0.0,"strike":1.5,"windup":0.0,"bar":bar})
	hero=CharacterBody2D.new()
	hero.position=Vector2(100,380)
	world.add_child(hero)
	var c:=CollisionShape2D.new()
	var shape:=RectangleShape2D.new()
	shape.size=Vector2(30,70)
	c.shape=shape
	hero.add_child(c)
	sprite=AnimatedSprite2D.new()
	sprite.sprite_frames=frames
	sprite.scale=Vector2(0.74,0.74)
	sprite.position=Vector2(0,-27.9)
	sprite.z_index=2
	sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	hero.add_child(sprite)
	sprite.play("idle")
	freeze_ring=art("effects/clock_04",Vector2.ZERO,Vector2(120,120),hero)
	freeze_ring.z_index=0
	freeze_ring.modulate.a=0.32
	freeze_ring.hide()
	defense_ring=art("icons/shield",Vector2(22,0),Vector2(45,60),hero)
	defense_ring.hide()
	var camera:=Camera2D.new()
	camera.position_smoothing_enabled=true
	camera.position_smoothing_speed=7.0
	camera.limit_left=0
	camera.limit_right=1960
	camera.limit_top=0
	camera.limit_bottom=540
	hero.add_child(camera)
	_build_hud()
	checkpoint=Vector2(100,380)
	for spec in [["left","<",65,480],["right",">",145,480],["jump","^",900,480],["attack","J",815,480],["slow","Q",900,395],["dash",">>",815,395],["interact","E",730,480],["pulse","F",730,395],["defend","C",650,480],["pause","II",920,37]]:
		touch(spec[0],spec[1],Vector2(spec[2],spec[3]))
func touch(action: String,title: String,pos: Vector2) -> void:
	var b:=TouchScreenButton.new()
	b.action=action
	b.position=pos
	var s:=CircleShape2D.new()
	s.radius=34
	b.shape=s
	b.shape_centered=true
	b.passby_press=true
	ui.add_child(b)
	touch_nodes.append(b)
	b.visible=touch_visible
	action_buttons[action]=b
	var panel:=Panel.new()
	panel.position=Vector2(-34,-34)
	panel.size=Vector2(68,68)
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var touch_style:=style_box(34)
	touch_style.bg_color=Color(0.03,0.10,0.20,0.53)
	panel.add_theme_stylebox_override("panel",touch_style)
	b.add_child(panel)
	var l:=Label.new()
	l.text=title
	l.size=Vector2(68,68)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size",26)
	panel.add_child(l)
	var icons := {"attack":"icons/sword","slow":"icons/watch","pulse":"icons/crystal","interact":"icons/interact","dash":"icons/dash","pause":"terrain/gear","jump":"icons/jump","defend":"icons/shield"}
	if icons.has(action):
		l.hide()
		var icon:=Sprite2D.new()
		icon.texture=tex(icons[action])
		icon.position=Vector2(34,34)
		var factor:=40.0/maxf(icon.texture.get_width(),icon.texture.get_height())
		icon.scale=Vector2.ONE*factor
		panel.add_child(icon)
	b.pressed.connect(func(): panel.modulate=Color(1.5,1.4,0.8))
	b.released.connect(func(): panel.modulate=Color.WHITE)
	var caption:=Label.new()
	caption.text={"left":"Esq.","right":"Dir.","jump":"Pulo","attack":"Espada","slow":"Tempo","dash":"Dash","interact":"Interagir","pulse":"Pulso","defend":"Defesa","pause":"Pausa"}.get(action,title)
	caption.position=Vector2(-38,35)
	caption.size=Vector2(76,17)
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size",12)
	caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
	b.add_child(caption)
func effect(name: String,pos: Vector2,sz: Vector2,flip: bool=false) -> void:
	var a:=AnimatedSprite2D.new()
	var f: SpriteFrames
	if fx_cache.has(name):
		f=fx_cache[name]
	else:
		f=SpriteFrames.new()
		f.add_animation("fx")
		f.set_animation_loop("fx",false)
		f.set_animation_speed("fx",24)
		for i in range(8):
			f.add_frame("fx",tex("effects/%s_%02d"%[name,i]))
		fx_cache[name]=f
	a.sprite_frames=f
	a.position=pos
	a.scale=sz/f.get_frame_texture("fx",0).get_size()
	a.flip_h=flip
	a.z_index=1 if name in ["clock","dash","seal","gear","heal"] else 3
	a.modulate.a=0.72
	world.add_child(a)
	a.animation_finished.connect(a.queue_free)
	a.play("fx")
func _physics_process(dt: float) -> void:
	if not playing or dialogue_open: return
	if Input.is_action_just_pressed("pause"):
		paused_game=not paused_game
		_show_pause()
	if paused_game: return
	var dir:=Input.get_axis("left","right")
	shield_cooldown=maxf(0,shield_cooldown-dt)
	shield_active=has_watch and Input.is_action_pressed("defend") and energy>0 and shield_cooldown<=0
	defense_ring.visible=shield_active
	defense_ring.position.x=22*facing
	if shield_active: energy=maxf(0,energy-dt*8)
	freeze_ring.visible=slow>0
	if slow>0: freeze_ring.rotation+=dt*0.6
	if dir!=0: facing=signf(dir)
	cooldown=maxf(0,cooldown-dt)
	attack=maxf(0,attack-dt)
	cast=maxf(0,cast-dt)
	invul=maxf(0,invul-dt)
	slow=maxf(0,slow-dt)
	dash=maxf(0,dash-dt)
	coyote=0.12 if hero.is_on_floor() else maxf(0,coyote-dt)
	buffer=0.12 if Input.is_action_just_pressed("jump") else maxf(0,buffer-dt)
	if has_watch and slow<=0 and not shield_active: energy=minf(100,energy+dt*4)
	if not has_watch: energy=0
	if has_watch and Input.is_action_just_pressed("slow") and energy>=30 and slow<=0:
		energy-=30
		slow=4
		cast=0.42
		effect("clock",hero.position,Vector2(120,120))
	if has_watch and Input.is_action_just_pressed("dash") and cooldown<=0:
		dash=0.18
		cooldown=0.7
		effect("dash",hero.position,Vector2(130,78),facing<0)
	if buffer>0 and coyote>0:
		hero.velocity.y=-535
		buffer=0
		coyote=0
	if Input.is_action_just_released("jump") and hero.velocity.y<-180: hero.velocity.y=-180
	hero.velocity.y+=950*dt
	hero.velocity.x=move_toward(hero.velocity.x,dir*(110 if shield_active else 220),1800*dt)
	if dash>0: hero.velocity=Vector2(facing*500,0)
	hero.move_and_slide()
	if hero.position.y>650:
		hero.position=checkpoint
		hero.velocity=Vector2.ZERO
		hp-=1
	if has_sword and Input.is_action_just_pressed("attack") and attack<=0:
		attack=0.32
		attack_hit_pending=true
		attack_facing=facing
	if attack_hit_pending and attack<=0.20:
		attack_hit_pending=false
		effect("slash",hero.position+Vector2(attack_facing*52,0),Vector2(108,72),attack_facing<0)
		strike(112,1)
	if has_watch and Input.is_action_just_pressed("pulse") and energy>=15 and cast<=0:
		energy-=15
		cast=0.42
		_launch_pulse()
	_update_pulses(dt)
	_update_pickups(dt)
	interaction_hint.text=""
	if _near_pickup():
		interaction_hint.text="E / Interagir — recolher item"
	elif hero.position.distance_to(npc.position)<105:
		interaction_hint.text="E / Interagir — conversar"
	elif _near_switch():
		interaction_hint.text="E / Interagir — ativar relógio"
	if Input.is_action_just_pressed("interact"):
		if _near_pickup():
			_collect_nearby()
		elif hero.position.distance_to(npc.position)<105:
			_npc_dialogue()
		for i in range(switches.size()):
			if hero.position.distance_to(switches[i])<100 and not i in active:
				if not has_watch:
					status_line.text="Recolha o Relógio de Bolso primeiro."
					continue
				if stage==2 and slow<=0:
					status_line.text="Ative o poder temporal para alinhar este pilar."
					continue
				active.append(i)
				art("terrain/hourglass",switches[i]-Vector2(0,65),Vector2(35,55))
				effect("seal",switches[i],Vector2(110,70))
	_update_enemies(dt)
	var state: String="attack" if attack>0 else ("cast" if cast>0 else ("jump" if not hero.is_on_floor() else ("walk" if absf(hero.velocity.x)>20 else "idle")))
	if sprite.animation!=state: sprite.play(state)
	sprite.flip_h=(attack_facing if attack>0 else facing)<0
	if state=="walk": sprite.speed_scale=clampf(absf(hero.velocity.x)/220.0,0.65,1.2)
	else: sprite.speed_scale=1.0
	sprite.modulate=Color(0.55,0.95,1) if slow>0 else Color.WHITE
	if invul>0 and int(invul*12)%2==0: sprite.modulate.a=0.5
	var defeated:=true
	for e in enemies:
		if e.hp>0: defeated=false
	if defeated and not gear_drop_spawned:
		gear_drop_spawned=true
		for i in range(needed_gears): spawn_pickup("gear",Vector2(1480+i*65,392))
	var ready:=defeated and active.size()==switches.size() and stage_gears>=needed_gears
	portal.modulate=Color.WHITE if ready else Color(0.45,0.5,0.65)
	hud.text="%s  |  %d/4\nRelógios %d/%d • %s"%[names[stage],gears,active.size(),switches.size(),"Portal aberto" if ready else "Derrote os guardiões"]
	health_bar.value=hp
	for i in range(hearts.size()): hearts[i].texture=tex("icons/heart" if i<hp else "icons/heart_empty")
	time_bar.value=energy
	energy_line.text="%d%%"%int(energy) if has_watch else "Sem relógio"
	inventory_line.text=("Espada equipada" if has_sword else "Busque a espada")+"  |  "+("Relógio equipado" if has_watch else "Busque o relógio")
	for key in ["attack","slow","dash","pulse","defend"]:
		if action_buttons.has(key): action_buttons[key].modulate.a=1.0 if (has_sword if key=="attack" else has_watch) else 0.35
	if hp<=0:
		gears-=stage_gears
		hp=5
		start_stage.call_deferred()
		playing=false
	elif ready and hero.position.distance_to(portal.position)<85:
		stage+=1
		playing=false
		if stage>=3:
			finish_game.call_deferred()
		else:
			var c:=ConfigFile.new()
			c.set_value("game","stage",stage)
			c.set_value("game","gears",gears)
			c.set_value("game","sword",has_sword)
			c.set_value("game","watch",has_watch)
			c.save("user://progress.cfg")
			start_stage.call_deferred()
func finish_game() -> void:
	menu()
	notice("Aethelgard restaurada! Quatro engrenagens recuperadas.")
func strike(distance: float,damage: int) -> void:
	for e in enemies:
		if e.hp<=0: continue
		var n: Sprite2D=e.node
		if hero.position.distance_to(n.position)<distance and (n.position.x-hero.position.x)*attack_facing>=-15:
			e.hp-=damage
			effect("hit",n.position,Vector2(80,80))
			e.bar.value=e.hp
			if e.hp<=0:
				n.hide()
				e.bar.hide()
				spawn_pickup("crystal",n.position)
			else: n.position.x+=attack_facing*25

func _build_hud() -> void:
	var panel:=Panel.new()
	panel.position=Vector2(12,10)
	panel.size=Vector2(420,118)
	panel.add_theme_stylebox_override("panel",style_box(8))
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(panel)
	art("icons/portrait",Vector2(42,43),Vector2(42,52),ui)
	hud=label("",Vector2(73,15),16)
	health_bar=ProgressBar.new()
	health_bar.position=Vector2(75,63)
	health_bar.custom_minimum_size=Vector2(175,13)
	health_bar.size=Vector2(175,13)
	health_bar.max_value=5
	health_bar.show_percentage=false
	var red:=StyleBoxFlat.new()
	var track:=StyleBoxFlat.new()
	track.bg_color=Color("142b42")
	track.set_corner_radius_all(5)
	health_bar.add_theme_stylebox_override("background",track)
	red.bg_color=Color("ed6d76")
	red.set_corner_radius_all(5)
	health_bar.add_theme_stylebox_override("fill",red)
	ui.add_child(health_bar)
	health_bar.hide()
	for i in range(5):
		hearts.append(art("icons/heart",Vector2(87+i*32,69),Vector2(26,26),ui))
	time_bar=ProgressBar.new()
	time_bar.position=Vector2(75,85)
	time_bar.custom_minimum_size=Vector2(175,13)
	time_bar.size=Vector2(175,13)
	time_bar.show_percentage=false
	var blue:=StyleBoxFlat.new()
	blue.bg_color=Color("60d9e8")
	blue.set_corner_radius_all(5)
	time_bar.add_theme_stylebox_override("background",track)
	time_bar.add_theme_stylebox_override("fill",blue)
	ui.add_child(time_bar)
	label("Vida",Vector2(260,57),15)
	art("icons/watch",Vector2(54,92),Vector2(25,25),ui)
	interaction_hint=label("",Vector2(265,450),16)
	status_line=label("",Vector2(20,151),15)
	label("PC: A/D mover · Espaço pular · J atacar · E interagir",Vector2(18,12+117),12)
	energy_line=label("",Vector2(258,83),14)
	inventory_line=label("",Vector2(75,104),12)
	var toggle:=Button.new()
	toggle.text="Toque"
	toggle.position=Vector2(810,14)
	toggle.size=Vector2(72,36)
	ui.add_child(toggle)
	toggle.pressed.connect(func():
		touch_visible=not touch_visible
		for n in touch_nodes:
			if n.action!="pause": n.visible=touch_visible
	)
func _gameplay_test() -> void:
	new_game()
	for i in range(45): await get_tree().physics_frame
	if not hero.is_on_floor():
		push_error("TEST FAIL: spawn not grounded")
		get_tree().quit(1)
		return
	var start_x:=hero.position.x
	Input.action_press("right")
	for i in range(45): await get_tree().physics_frame
	Input.action_release("right")
	if hero.position.x<start_x+100:
		push_error("TEST FAIL: horizontal movement")
		get_tree().quit(1)
		return
	var ground_y:=hero.position.y
	Input.action_press("jump")
	var top:=ground_y
	for i in range(25):
		await get_tree().physics_frame
		top=minf(top,hero.position.y)
	Input.action_release("jump")
	if ground_y-top<95:
		push_error("TEST FAIL: jump clearance")
		get_tree().quit(1)
		return
	for i in range(60): await get_tree().physics_frame
	if not hero.is_on_floor():
		push_error("TEST FAIL: landing")
		get_tree().quit(1)
		return
	hero.position=Vector2(165,395)
	_collect_nearby()
	hero.position=Vector2(245,395)
	_collect_nearby()
	if not has_sword or not has_watch:
		push_error("TEST FAIL: equipment collection")
		get_tree().quit(1)
		return
	var old_energy:=energy
	Input.action_press("slow")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("slow")
	if energy>=old_energy or slow<=0:
		push_error("TEST FAIL: temporal action")
		get_tree().quit(1)
		return
	var target: Sprite2D=enemies[0].node
	var frozen_position:=target.position
	for i in range(10): await get_tree().physics_frame
	if target.position!=frozen_position:
		push_error("TEST FAIL: frozen enemy moved")
		get_tree().quit(1)
		return
	print("GAMEPLAY TEST PASS: spawn, movement, jump, landing, equipment collection, temporal action and frozen enemy")
	get_tree().quit()

func _process(dt: float) -> void:
	ambient_time+=dt
	var scroll:=hero.position.x if playing and is_instance_valid(hero) else 0.0
	for i in range(backdrop.size()):
		var origin:=backdrop_origins[i]
		backdrop[i].position=Vector2(fposmod(origin.x-scroll*(0.09+0.025*(i%3))+150,1100)-150,origin.y+sin(ambient_time*0.65+i)*4)
func _show_pause() -> void:
	if not paused_game:
		if is_instance_valid(pause_overlay): pause_overlay.queue_free()
		return
	pause_overlay=Control.new()
	pause_overlay.size=Vector2(960,540)
	ui.add_child(pause_overlay)
	var dim:=ColorRect.new()
	dim.color=Color(0.01,0.03,0.09,0.76)
	dim.size=pause_overlay.size
	pause_overlay.add_child(dim)
	var panel:=Panel.new()
	panel.position=Vector2(310,150)
	panel.size=Vector2(340,220)
	panel.add_theme_stylebox_override("panel",style_box(12))
	pause_overlay.add_child(panel)
	for i in range(2):
		var b:=Button.new()
		b.text=["Continuar","Menu principal"][i]
		b.position=Vector2(35,45+i*70)
		b.size=Vector2(270,48)
		b.add_theme_stylebox_override("normal",style_box(6))
		panel.add_child(b)
		if i==0: b.pressed.connect(func(): paused_game=false; _show_pause())
		else: b.pressed.connect(menu)

func spawn_pickup(kind: String,pos: Vector2) -> void:
	var path: String={"crystal":"icons/crystal","gear":"terrain/gear","heal":"icons/heart","sword":"icons/sword","watch":"icons/watch"}[kind]
	var n:=art(path,pos,Vector2(38,38))
	n.z_index=4
	pickups.append({"kind":kind,"node":n,"base":pos,"collected":false})
func _update_pickups(_dt: float) -> void:
	for p in pickups:
		if p.collected: continue
		var n: Sprite2D=p.node
		var base: Vector2=p.base
		n.position=base+Vector2(0,sin(ambient_time*3+base.x)*5)
func _near_pickup() -> bool:
	for p in pickups:
		if not p.collected and hero.position.distance_to(p.node.position)<80: return true
	return false
func _near_switch() -> bool:
	for i in range(switches.size()):
		if not i in active and hero.position.distance_to(switches[i])<100: return true
	return false
func _collect_nearby() -> void:
	for p in pickups:
		if p.collected or hero.position.distance_to(p.node.position)>=80: continue
		p.collected=true
		p.node.hide()
		match p.kind:
			"sword":
				has_sword=true
				status_line.text="Espada da Luz equipada. Use J ou o ícone de espada."
			"watch":
				has_watch=true
				energy=100
				status_line.text="Relógio de Bolso equipado. Use Q para congelar o tempo."
			"crystal":
				energy=minf(100,energy+35)
				status_line.text="Cristal temporal: +35 energia"
			"heal":
				hp=mini(5,hp+2)
				status_line.text="Vida restaurada"
			"gear":
				gears+=1
				stage_gears+=1
				energy=100
				status_line.text="Engrenagem do Tempo recuperada!"
		effect("heal" if p.kind=="heal" else "gear",hero.position,Vector2(100,90))
func _npc_dialogue() -> void:
	var texts:=["AUREL — Guardião das Ruínas\n\nEncontre a Espada da Luz e o Relógio de Bolso. A engrenagem que protegia estas ilhas foi roubada pela Sentinela. Ative o relógio, vença os guardiões e recolha a engrenagem. Use o poder temporal para imobilizar seus inimigos.","BORIN — Ferreiro dos Ecos\n\nOs ecos do tempo aprisionaram meu santuário. Recolha cristais para abastecer o relógio, use a defesa contra golpes e restaure o mecanismo antes de seguir.","AUREL — Templo do Último Segundo\n\nSyn controla as duas últimas engrenagens. Congele o tempo junto de cada pilar para ativá-lo. Derrote Syn e recupere as engrenagens para restaurar Aethelgard."]
	notice(texts[stage])
func _update_enemies(dt: float) -> void:
	for e in enemies:
		if e.hp<=0: continue
		var n: Sprite2D=e.node
		e.bar.position=n.position+Vector2(-35,-65 if e.actor!="syn" else -82)
		e.bar.value=e.hp
		if slow>0:
			n.modulate=Color(0.42,0.85,1)
			continue
		n.modulate=Color.WHITE
		e.anim+=dt
		var ts: Array=actor_textures[e.actor]
		var next: Texture2D=ts[int(e.anim*5)%ts.size()]
		var size_before:=n.texture.get_size()*n.scale
		n.texture=next
		n.scale=size_before/next.get_size()
		var delta:=hero.position.x-n.position.x
		n.flip_h=delta<0
		e.strike-=dt
		if e.windup>0:
			e.windup-=dt
			n.modulate=Color(1,0.65,0.4)
			if e.windup<=0:
				effect("enemy" if e.actor=="fragment" else "hit",n.position,Vector2(120,100))
				if n.position.distance_to(hero.position)<(160 if e.actor=="syn" else 90):
					if shield_active:
						energy=maxf(0,energy-10)
						shield_cooldown=0.18
					elif invul<=0:
						hp-=1
						invul=1.2
						hero.velocity.x=-signf(delta)*180
				e.strike=1.4
		elif absf(delta)<300:
			if absf(delta)>62: n.position.x=clampf(n.position.x+signf(delta)*dt*85,e.origin-100,e.origin+100)
			if absf(delta)<(150 if e.actor=="syn" else 85) and e.strike<=0:
				e.windup=0.45

func _launch_pulse() -> void:
	var n:=art("effects/pulse_04",hero.position+Vector2(facing*35,0),Vector2(88,40))
	n.flip_h=facing<0
	n.z_index=3
	pulses.append({"node":n,"direction":facing,"life":0.64})
func _update_pulses(dt: float) -> void:
	for p in pulses:
		if p.life<=0: continue
		var n: Sprite2D=p.node
		p.life-=dt
		n.position.x+=p.direction*510*dt
		for e in enemies:
			if e.hp<=0: continue
			var target: Sprite2D=e.node
			if n.position.distance_to(target.position)<56:
				e.hp-=1
				effect("hit",target.position,Vector2(80,70))
				if e.hp<=0:
					target.hide()
					e.bar.hide()
					spawn_pickup("crystal",target.position)
				p.life=0
				break
		if p.life<=0: n.queue_free()
	pulses=pulses.filter(func(p): return p.life>0)
