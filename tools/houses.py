"""Blender 5.2 | standalone architecture library, using the shared mesh helpers."""
from pathlib import Path
exec(Path(__file__).with_name('build.py').read_text().split('# Wind-shaped')[0])
dest=out.parent/'architecture'
dest.mkdir(exist_ok=True)
slate='293346'; glass='15283a'; sage='749381'; butter='ffe8ba'
def B(x,y,z,w,d,h,c,rot=(0,0,0)):
 box((x,y,z),(w,d,h),c,rot)
def shade(c,f):
 return ''.join('%02x'%min(255,int(int(c[i:i+2],16)*f)) for i in (0,2,4))
def sash(x,z):
 B(x,-.115,z,1.54,.09,1.81,glass)
 for side in [-1,1]:
  B(x+side*.78,-.192,z,.118,.21,2.01,white)
  B(x,-.18,z+side*.93,1.74,.24,.12,white)
  B(x+side*1.04,-.125,z,.36,.115,1.88,slate)
  for j in range(14):B(x+side*1.04,-.198,z-.81+j*.123,.31,.058,.087,'465469',(.35,0,0))
  for j in range(4):
   B(x+side*(.506+j*.058),-.21,z,.064,.09,1.72,['774537','a86c51'][j%2])
 B(x,-.287,z,.059,.084,1.77,white)
 for off in [-.38,.27]:B(x,-.284,z+off,1.47,.07,.053,white)
 B(x,-.206,z-1,1.89,.4,.118,white)
 B(x,-.17,z+1.037,1.91,.28,.101,white)
 B(x,-.195,z+1.115,2,.32,.062,white)
def shell(name,c,variant,store=False):
 dx=2.42 if store else 0
 for a,b in [(-4.5,dx-.96),(dx+.96,4.5)]:B((a+b)/2,.121,1.39,b-a,.238,2.78,c)
 B(0,.121,4.544,9,.238,3.55,c)
 B(0,7.91,3.18,9,.18,6.36,c)
 B(0,4,3.06,9,8,.17,timber)
 B(0,4,6.25,9,8,.12,slate)
 for i in range(37):
  z=i*.17+.085
  spans=[(-4.5,dx-.96),(dx+.96,4.5)] if z<2.78 else [(-4.5,4.5)]
  for a,b in spans:B((a+b)/2,-.019,z,b-a,.064,.177,shade(c,[.965,.993,1,1.024][i%4]),(.15,0,0))
 for s in [-1,1]:
  B(s*4.42,4,3.15,.16,8,6.31,c)
  for i in range(37):B(s*4.52,4,.085+i*.17,.066,8,.171,shade(c,1 if i%2 else .96),(0,s*.16,0))
  for y in [0,7.91]: B(s*4.455,y,3.18,.21,.26,6.36,white)
  sash(s*2.48,4.62)
  if not store:sash(s*2.58,1.66)
  for y in [2.15,5.88]:
   for z in [1.56,4.66]:
    B(s*4.57,y,z,.12,1.46,1.92,white)
    B(s*4.64,y,z,.04,1.28,1.74,glass)
    B(s*4.675,y,z,.05,.064,1.77,white)
    B(s*4.68,y,z,.05,1.42,.066,white)
  B(dx+s*.97,-.08,1.39,.15,.32,2.78,white)
 B(dx,-.08,2.78,2.14,.34,.13,white)
 B(dx,-.054,2.899,2.32,.32,.092,white)
 B(0,-.086,6.19,9.17,.21,.18,white)
 if store:
  B(-1.42,-.16,1.55,5.35,.18,2.43,'ffdb8c')
  for s in [-1,1]:B(-1.42,-.22,1.55+s*1.22,5.57,.43,.15,'824532')
  for j in range(4):B(-4.08+1.77*j,-.466,1.54,.114,.19,2.45,timber)
  for j in range(3):
   B(-1.42,-.42,.534+j*.63,5.31,.4,.076,'713e29')
   for k in range(21):
    x=-3.92+k*.25;z=.57+j*.63;h=rand(.24,.49)
    tone=random.choice(['b4462b','517b74','e6a13d','74442d','6385ad'])
    if k%4==0:
     lathe(x,-.39,[(z,.097),(z+h*.8,.097),(z+h,.048)],tone,8)
     lathe(x,-.39,[(z+h,.057),(z+h+.04,.057)],brass,8)
    else:B(x,-.4,z+h/2,.207,.2,h,tone)
    B(x,-.509,z+.13,.15,.019,.098,butter)
    B(x,-.522,z+.136,.103,.01,.027,tone)
  B(0,-1.955,4.04,6.91,.19,1.24,white)
  B(0,-2.066,4.04,6.72,.078,1.095,'7d241d')
  for s in [-1,1]:
   B(s*2.89,-.96,3.6,.13,2.12,.11,ink)
   for z in [3.62,4.45]:orb((s*3.22,-2.11,z),(.047,.024,.047),brass)
  for j in range(4):
   B(0,-.17,6.23+j*.138,9.24+j*.12,.44+j*.12,.137,white if j%2==0 else c)
  B(0,4,6.78,9.87,9.21,.15,slate)
  B(0,-.4,6.96,9.68,.25,.34,c)
  B(0,-.4,7.15,9.83,.35,.085,white)
 else:
  pitch=[.57,.43,.51][variant]
  peak=6.18+4.59*math.tan(pitch)
  for j in range(18):
   B(0,4,6.24+(peak-6.24)*(j+.5)/18,9*(1-j/18),8,(peak-6.24)/18+.01,shade(c,.91 if j%2 else 1))
  for s in [-1,1]:
   length=4.91/cos(pitch)
   B(s*2.455,4,peak-2.455*math.tan(pitch),length,9.26,.19,slate,(0,s*pitch,0))
   for j in range(21):
    u=(j+.5)*length/21
    B(s*u*cos(pitch),4,peak-u*sin(pitch)+.121,length/21+.02,9.28,.066,['293146','393e4c','323747'][j%3],(0,s*(pitch+.088),0))
   B(s*2.455,-.68,peak-2.455*math.tan(pitch),length,.19,.24,white,(0,s*pitch,0))
   B(s*2.455,-.78,peak-2.455*math.tan(pitch)+.124,length,.095,.057,white,(0,s*pitch,0))
   B(s*4.84,4,peak-4.86*math.tan(pitch),.18,9.44,.24,white)
   for j in range(13):B(s*(.12+j*.354),-.342,peak-(.12+j*.354)*math.tan(pitch)-.21,.106,.62,.176,white,(0,s*pitch,0))
   B(s*4.21,-.203,3.07,.1,.11,6.14,'9ea7a1')
   for j in range(3):B(s*4.21,-.203,.61+j*2.35,.17,.155,.061,ink)
  B(0,-.105,6.99,1.05,.18,.89,white)
  for i in range(6):B(0,-.213,6.69+i*.12,.844,.091,.085,slate,(.2,0,0))
  for i in range(13):
   B(2.63,5.32,6.65+.178*i,.84,.94,.172,['913f2b','a45743','834331'][i%3])
  B(2.63,5.32,8.94,1.04,1.12,.19,'483b39')
  for s in [-1,1]:
   for x in [1.48,4.03]:
    B(s*x,-1.44,1.48,.165,.184,2.96,white)
    for z,w,h in [(.34,.324,.68),(.71,.38,.105),(.81,.263,.107),(2.76,.26,.12),(2.89,.34,.15)]:
     B(s*x,-1.44,z,w,w,h,white)
    B(s*(x-.214),-1.44,2.615,.098,.136,.73,white,(0,-s*.746,0))
   for j in range(10):
    B(s*(1.61+.247*j),-1.44,.56,.065,.072,.86,white)
   for z in [.218,.983]: B(s*2.766,-1.44,z,2.56,.14,.108,white)
  B(0,-.9,3.01,9.18,2.19,.19,white)
  for i in range(10):
   B(0,-.113-i*.211,3.47-i*.038,9.26,.255,.078,slate if i%2 else '3c4352',(.25,0,0))
  B(0,-2.025,3.055,9.33,.173,.151,white)
  for j in range(14): B(0,-.06-j*.133,.047,8.96,.13,.085,'996549' if j%2 else 'aa7656')
  for i in range(3):B(0,-2.26+i*.182,.015+i*.015,2.67,.19,.038+i*.03,'c9ac8d')
 finish(name,.008)
shell('Mariner','41618a',0)
shell('Saltbox','bd7254',1)
shell('Juniper','56786c',2)
shell('Mercantile','80ad9d',0,True)
for name,col in [('Cardinal','a62b24'),('SeaGlass','18568c'),('Basil','296258')]:
 B(.945,0,1.348,1.89,.134,2.696,col)
 for side in [-1,1]:
  B(.945,side*.08,2.121,1.415,.05,.73,'ffdb8c')
  for i in range(4):B(.235+.471*i,side*.127,2.124,.063,.067,.828,col)
  for z in [1.75,2.11,2.49]:B(.945,side*.124,z,1.454,.06,.064,col)
  for x in [.556,1.33]:
   for z in [.5,1.276]:
    B(x,side*.082,z,.651,.05,.686,shade(col,.75))
    B(x,side*.117,z,.56,.048,.586,col)
  B(1.673,side*.125,1.16,.109,.067,.34,brass)
  orb((1.673,side*.19,1.2),(.083,.078,.083),brass)
 finish(name,.012)

def room(shop):
 for s in [-1,1]:
  B(s*4.29,4,1.45,.05,7.8,2.91,'8ea498' if shop else 'e1b990')
  for z in [.12,1.1,2.87]: B(s*4.214,4,z,.124,7.68,.118,white)
 B(0,7.774,1.5,8.55,.079,3,'658779' if shop else 'b37557')
 B(0,4,2.964,8.6,7.74,.052,'f1d7ae')
 for y in [2.35,5.56]:
  for x in [-2,2]:
   rod((x,y,2.95),(x,y,2.68),.028,ink)
   lathe(x,y,[(2.48,.31),(2.534,.32),(2.697,.059)],'ac6331')
   orb((x,y,2.487),(.166,.166,.113),'ffdb8c')
 if shop:
  for j in range(16):
   for k in range(15):B((j-7.5)*.541,.372+k*.511,.021,.538,.508,.039,'98674d' if (j+k)%2 else butter)
  for x,y,w in [(-1.27,3.8,3.86),(-1.18,7.25,5.64)]:
   for z in [.18,.63,1.08,1.53]:
    B(x,y,z,w,.735,.087,'945430')
    for j in range(int(w/.245)):
     xx=x-w*.5+.14+j*.245
     color=random.choice(['467988','ae442d','e5b748','82955c','c16d42'])
     lathe(xx,y-.17,[(z+.04,.103),(z+.32,.103),(z+.346,.09)],color,10)
     lathe(xx,y-.17,[(z+.13,.105),(z+.24,.105)],butter,10)
     B(xx,y+.151,z+.236,.203,.24,.37,color)
   for side in [-1,1]:B(x+side*w*.5,y,.99,.089,.72,1.98,'77432b')
  B(3.58,5.22,.49,1.16,3.8,.98,'965631')
  B(3.58,5.22,1.02,1.34,3.95,.104,butter)
  B(3.56,4.08,1.26,.67,.74,.4,ink)
  for i in range(4):
   for j in range(4):B(3.38+i*.108,3.88+j*.106,1.476,.073,.07,.049,white)
  for j in range(3):orb((3.52,5.34+j*.599,1.29),(.24,.24,.23),['da5c29','e8b938','89a258'][j])
 else:
  for i in range(32): B(0,.125+i*.244,.021,8.65,.24,.041,['ad704a','985b35','a3653a'][i%3])
  for i,c in enumerate(['803b32',butter,'984236','c38455','285664']):B(0,4.46,.05+i*.003,5.67-i*.19,3.87-i*.19,.013,c)
  for i in range(8): B(-2.31+i*.66,4.42,.069,.38,.38,.009,'e5ba82',(0,0,.785))
  B(-2.88,4.45,.38,1.48,3.66,.635,'1f4d53')
  B(-3.47,4.45,.78,.34,3.66,1.18,'396864')
  for j in range(3):
   B(-2.72,3.36+j*1.08,.76,1.1,1.03,.242,'529080')
   B(-3.21,3.36+j*1.08,1.095,.259,1.03,.783,'477e70',(0,-.19,0))
  for y in [2.74,6.15]: B(-2.88,y,.827,1.51,.26,.54,'477e70')
  B(2.91,4.56,.39,1.76,3.18,.78,'75442f')
  B(2.91,4.56,.87,1.95,3.26,.19,'b37543')
  B(2.91,4.56,1.55,1.38,1.72,1.053,'5d3323')
  B(2.21,4.56,1.55,.098,1.631,.96,'231d23')
  B(2.147,4.435,1.55,.056,1.279,.836,'444954')
  B(2.108,4.435,1.55,.058,1.194,.746,'233a49')
  for i in range(2):
   rod((2.096,5.206,1.85-i*.218),(2.171,5.206,1.85-i*.218),.081,brass,16)
  for j in range(7):B(2.142,5.22,1.168+j*.054,.036,.168,.02,'80654a')
  for j in range(4):B(2.797,5.836,1+j*.061,.741,.52,.055,['983734',butter,'345456','964534'][j])
  for s in [-1,1]:rod((2.83,4.56,2.08),(2.83,4.56+s*.39,2.56),.014,ink)
  B(-.35,7.53,1.62,3.14,.173,1.864,brass)
  B(-.35,7.408,1.62,2.94,.088,1.694,'244261')
  B(-.35,7.343,1.253,2.906,.053,.833,'31738b')
  orb((.392,7.276,1.98),(.279,.046,.279),butter)
  for k in range(4):B(-.91,7.238,1.27+k*.19,.22,.08,.191,white if k%2 else red)
  B(-.91,7.234,2.02,.276,.09,.284,'ffdb8c')
 # Recessed wall panels and cove trim
 for s in [-1,1]:
  for wy in [2.15,5.88]:
   B(s*4.19,wy,1.96,.12,1.29,1.58,white)
   B(s*4.117,wy,1.96,.053,1.175,1.46,'2e465a')
   B(s*4.067,wy,1.96,.076,.054,1.47,butter)
   B(s*4.057,wy,1.96,.076,1.18,.054,butter)
   B(s*4.018,wy,1.16,.392,1.51,.073,white)
   for i in range(6):B(s*4.05,wy,2.633-i*.059,.044,1.278,.052,'ac804d',(.0,.25,0))
 for y in [.8,2.47,4.14,5.81,7.18]:
  for s in [-1,1]:
   for z in [.32,.9]: B(s*4.21,y,z,.043,1.27,.042,butter)
   for h in [-.64,.64]:B(s*4.21,y+h,.6,.05,.054,.61,butter)
 for s in [-1,1]:
  for z in [.16,1.065,2.835]:B(0,7.69,z,8.5,.1,.087,white)
  for j in range(6):
   yy=1.2+j*1.11
   B(s*4.235,yy,1.96,.04,.046,1.71,white if shop else 'bd8d62')
 if shop:
  # Store clock, cartons and counter bell
  rod((2.48,7.65,1.98),(2.48,7.55,1.98),.566,timber,32)
  rod((2.48,7.54,1.98),(2.48,7.5,1.98),.496,butter,32)
  for j in range(12):
   a=j*pi/6
   B(2.48+.413*sin(a),7.46,1.98+.413*cos(a),.034,.027,.074,ink,(0,a,0))
  rod((2.48,7.43,1.98),(2.205,7.43,1.926),.027,ink)
  rod((2.48,7.43,1.98),(2.27,7.43,2.32),.019,ink)
  lathe(3.32,4.87,[(1.08,.154),(1.14,.154),(1.24,.098),(1.272,.024)],brass)
  for j in range(5):B(-2.9+j*.45,6.95,2.16,.41,.421,.36,['b95441','d29053'][j%2])
 else:
  # Brass reading lamp and built-in bookcases
  lathe(-3.27,6.87,[(.052,.311),(.135,.288),(.211,.04),(1.89,.04)],brass)
  lathe(-3.27,6.87,[(1.71,.471),(2.199,.271)],'ffdb8c')
  for x in [-2.32,2.48]:
   B(x,7.49,1.42,1.42,.33,2.64,'573326')
   for j in range(4):
    z=.24+j*.587
    B(x,7.31,z,1.445,.501,.084,'95623a')
    for k in range(9):
     h=rand(.318,.532)
     B(x-.6+k*.147,7.255,z+h/2+.04,.135,.312,h,random.choice(['a54024','3e675a','b58541','345572']))
     B(x-.6+k*.147,7.093,z+.15,.12,.015,.028,brass)
 finish('Grocer' if shop else 'Parlor',.012 if shop else .034)
room(True)
room(False)
for i,obj in enumerate(kit):
 bpy.ops.object.select_all(action='DESELECT')
 obj.select_set(True);bpy.context.view_layer.objects.active=obj
 bpy.ops.export_scene.gltf(filepath=str(dest/(obj.name+'.glb')),export_format='GLB',use_selection=True,export_apply=True,export_animations=False)
 obj.location=((i%4)*13,(i//4)*14,0)
 obj.asset_mark()
for screen in bpy.data.screens:
 for area in screen.areas:
  if area.type=='VIEW_3D':
   area.spaces.active.shading.color_type='MATERIAL'
   area.spaces.active.overlay.show_overlays=False
   area.spaces.active.region_3d.view_location=(18,10,3)
   area.spaces.active.region_3d.view_distance=52
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'OldTown.blend'))

