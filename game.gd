extends Node2D
const W=18
const H=12
const T=36
const ORIGIN=Vector2(24,124)
const HERO=Color("#ffe9a5")
const INK=Color("#142325")
const LIGHT=Color("#f7edcc")
const YELLOW=Color("#f0ba53")
const MINT=Color("#a5dbad")
const GARDEN=Vector2i(2,2)
const NEIGHBOR=Vector2i(5,3)
const SHED=Vector2i(3,6)
const START=Vector2i(2,3)
var cell=START
var seed=false
var key=false
var driving=false
var work=false
var planted={}
var loaded={}
var won=false
var face=Vector2i.RIGHT
var note=""
var font=ThemeDB.fallback_font

func _ready():
	reset()
func reset():
	cell=START; seed=false; key=false; driving=false; work=false; won=false
	face=Vector2i.RIGHT; planted.clear(); loaded.clear()
	note="Pick up Alba's starter tray in the west garden."
	queue_redraw()
func near(p:Vector2i) -> bool:
	return absi(cell.x-p.x)+absi(cell.y-p.y)<=1
func clear_tile(p:Vector2i) -> bool:
	if p.x<0 or p.x>=W or p.y<0 or p.y>=H: return false
	if p.x==6: return p.y==2 or (key and p.y>=5 and p.y<=7)
	return true
func work_field(d:Vector2i):
	if not work or d.y!=0 or cell.x<9 or cell.x>15 or cell.y not in [5,8]: return
	var harvest=planted.size()==14
	var band=Vector2i(cell.x,cell.y)
	if not harvest:
		planted[band]=true
		note="Three rows seeded in one pass. %d / 14 swaths." % planted.size()
		if planted.size()==14: note="All beds seeded. Return along both bands to harvest."
	else:
		loaded[band]=true
		note="Three rows gathered into the trailer. %d / 14 swaths." % loaded.size()
		if loaded.size()==14:
			work=false
			note="Trailer full. Drive back through the wide gate to Dispatch."
func move(d:Vector2i):
	var next=cell+d
	if not clear_tile(next):
		note="The hedge is solid. Use a marked gap."
		return
	if driving:
		var side=Vector2i(-d.y,d.x)
		if not clear_tile(next+side) or not clear_tile(next-side):
			note="The three-tile rig won't fit here. Use the wide gate."
			return
	cell=next; face=d
	if driving: work_field(d)
func act():
	if driving and near(SHED):
		if loaded.size()==14:
			won=true; note="Both loads delivered. Alba and you saved the market order."
		else: note="Dispatch: return when all 14 swaths are harvested."
	elif driving: note="Use Space to toggle the implement. Drive along either gold guide."
	elif not key and near(GARDEN) and not seed:
		seed=true; note="Starter tray collected. Bring it to Alba by the hedge."
	elif not key and near(NEIGHBOR):
		if seed:
			key=true; seed=false; note="Alba opens the wide gate and lends you the farm rig."
		else: note="Alba: Could you bring the starter tray from the garden?"
	elif key and near(SHED):
		cell=SHED; driving=true; face=Vector2i.RIGHT
		note="Drive east through the wide gate. Space lowers the implement."
	else: note="Move beside a marked spot to use E."
func _unhandled_key_input(e):
	if not e.pressed: return
	if e.echo and e.physical_keycode in [KEY_E, KEY_SPACE, KEY_R]: return
	match e.physical_keycode:
		KEY_R: reset()
		_:
			if won: return
			match e.physical_keycode:
				KEY_A, KEY_LEFT: move(Vector2i.LEFT)
				KEY_D, KEY_RIGHT: move(Vector2i.RIGHT)
				KEY_W, KEY_UP: move(Vector2i.UP)
				KEY_S, KEY_DOWN: move(Vector2i.DOWN)
				KEY_E: act()
				KEY_SPACE:
					if driving:
						work=not work
						note="Implement down. Work by driving along the gold arrows." if work else "Implement raised."
					else: note="Space controls the tractor implement after you borrow it."
	queue_redraw()
func label(s:String,x:float,y:float,size:int=18,tint:Color=LIGHT):
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)
func at(p:Vector2i) -> Vector2:
	return ORIGIN+Vector2(p)*T
func box(x:float,y:float,w:float,h:float,c:Color):
	draw_rect(Rect2(x,y,w,h),c)
func marker(p:Vector2i,letter:String,color:Color):
	var v=at(p)+Vector2(18,18)
	draw_circle(v,14,INK)
	draw_arc(v,13,0,TAU,24,color,2,true)
	label(letter,v.x-5,v.y+6,17,color)
func _draw():
	box(0,0,1000,660,Color("#122323"))
	box(24,24,952,3,YELLOW)
	label("TRACTOR  /  NEIGHBORHOOD  NO. 01",24,52,15,MINT)
	label("Borrowed Acres",24,94,39)
	label("WEST GARDEN",24,114,13,MINT)
	label("COOPERATIVE FIELD",351,114,13,MINT)
	for y in range(H):
		for x in range(W):
			var p=Vector2i(x,y)
			var v=at(p)
			var c=Color("#355246") if (x+y)%2==0 else Color("#385648")
			if x<6 and y in [2,3,6]: c=Color("#6b6047") if (x+y)%2==0 else Color("#72674c")
			if x==6:
				c=Color("#907b52") if clear_tile(p) else Color("#244139")
			if x>=9 and x<=15 and y>=4 and y<=9:
				var center_y=5 if y<=6 else 8
				var band=Vector2i(x,center_y)
				c=Color("#946c49") if not planted.has(band) else (Color("#48604a") if loaded.has(band) else Color("#8a9a45"))
			box(v.x,v.y,T-1,T-1,c)
			if x==6 and not clear_tile(p):
				draw_circle(v+Vector2(13,16),11,Color("#4c7954"))
				draw_circle(v+Vector2(24,22),9,Color("#365e40"))
			if x>=9 and x<=15 and y in [5,8]:
				draw_line(v+Vector2(10,18),v+Vector2(25,18),YELLOW,2,true)
				draw_line(v+Vector2(21,14),v+Vector2(25,18),YELLOW,2,true)
	marker(GARDEN,"G",MINT)
	marker(NEIGHBOR,"A",HERO)
	marker(SHED,"D",YELLOW)
	var v=at(cell)+Vector2(18,18)
	if driving:
		var side=Vector2(face.y,face.x)
		draw_line(v-side*42,v+side*42,YELLOW if work else MINT,8,true)
		for h in [-1,1]:
			draw_circle(v+side*h*13,7,INK)
		box(v.x-12,v.y-10,24,20,Color("#e9ad4e"))
		box(v.x-6+face.x*6,v.y-6+face.y*6,12,12,Color("#527c75"))
	else:
		draw_circle(v,10,INK)
		draw_circle(v,7,HERO)
		draw_circle(v+Vector2(0,-4),5,Color("#fff4ca"))
	box(694,124,282,432,Color("#1d3735"))
	label("CO-OP  /  JOB CARD",713,156,15,MINT)
	box(713,171,243,1,Color("#507062"))
	label("01  Help Alba",713,201,21,HERO if not key else MINT)
	label("G  Garden tray  →  A  Alba",713,228,16)
	label("02  Borrow the rig",713,266,21,HERO if key and not driving else MINT)
	label("D  Dispatch and tractor shed",713,293,16)
	label("03  Work both bands",713,331,21,HERO if driving else MINT)
	label("Seeded: %02d / 14" % planted.size(),713,360,17)
	label("Loaded:  %02d / 14" % loaded.size(),713,387,17)
	label("04  Bring the trailer back",713,425,20,HERO if loaded.size()==14 else LIGHT)
	label("Return west to D and press E.",713,452,16)
	box(713,470,243,1,Color("#507062"))
	label("ARROWS / WASD  Move",713,498,15)
	label("E  Use    SPACE  Implement",713,520,15)
	label("R  Restart",713,542,15)
	box(24,571,952,59,Color("#293e33"))
	label(note,42,607,19,HERO)
	if won:
		box(244,239,512,146,INK)
		box(244,239,512,4,YELLOW)
		label("MARKET ORDER FILLED",276,283,29,HERO)
		label("Two bands harvested. One borrowed tractor returned.",276,321,17)
		label("Press R to play again.",276,352,16,MINT)

